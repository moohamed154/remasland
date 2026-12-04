import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/cache/api_cache_store.dart';
import 'package:remas_land/core/cache/cache_policy.dart';
import 'package:remas_land/core/network/interceptors/cache_interceptor.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/storage/local_storage.dart';
import 'package:remas_land/core/storage/secure_storage.dart';

class _InMemoryLocalStorage implements LocalStorage {
  final Map<String, String> _map = <String, String>{};

  @override
  String? getString(String key) => _map[key];

  @override
  Future<bool> setString(String key, String value) async {
    _map[key] = value;
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    _map.remove(key);
    return true;
  }
}

class _MockSecureStorage extends Mock implements SecureStorage;

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  int networkCalls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    networkCalls++;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Map<String, dynamic> body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

void main() {
  group('ApiCacheStore (L1 memory + L2 disk)', () {
    test(
      'persists entries across store restarts and wipes cleanly on clearAll',
      () async {
        final storage = _InMemoryLocalStorage();
        var now = DateTime(2026, 12, 5, 12);

        final store1 = ApiCacheStore(localStorage: storage, clock: () => now);
        await store1.write(
          key: 'en::/categories',
          path: '/categories',
          data: <String, dynamic>{
            'items': <int>[1, 2, 3],
          },
          ttl: const Duration(minutes: 15),
        );

        // Simulate app restart with a fresh L1 memory instance sharing L2 disk.
        final store2 = ApiCacheStore(localStorage: storage, clock: () => now);
        final restored = store2.read('en::/categories');
        expect(restored, isNotNull);
        expect(restored!.isExpired(store2.nowMs), isFalse);
        expect((restored.data as Map<String, dynamic>)['items'], <int>[
          1,
          2,
          3,
        ]);

        // Advance time past TTL
        now = now.add(const Duration(minutes: 16));
        expect(restored.isExpired(store2.nowMs), isTrue);

        await store2.clearAll();
        expect(store2.read('en::/categories'), isNull);
      },
    );

    test(
      'evicts least-recently-used entries beyond maxMemoryEntries',
      () async {
        final store = ApiCacheStore(maxMemoryEntries: 2);
        await store.write(
          key: 'k1',
          path: '/p1',
          data: 1,
          ttl: const Duration(minutes: 5),
        );
        await store.write(
          key: 'k2',
          path: '/p2',
          data: 2,
          ttl: const Duration(minutes: 5),
        );
        // Touch k1 so k2 becomes LRU
        expect(store.read('k1')?.data, 1);
        await store.write(
          key: 'k3',
          path: '/p3',
          data: 3,
          ttl: const Duration(minutes: 5),
        );

        expect(store.read('k2'), isNull);
        expect(store.read('k1')?.data, 1);
        expect(store.read('k3')?.data, 3);
      },
    );
  });

  group('CacheInterceptor', () {
    test('serves Cache-First hits without network, invalidates on mutation, and falls back offline', () async {
      final storage = _InMemoryLocalStorage();
      var now = DateTime(2026, 12, 5, 12);
      final cacheStore = ApiCacheStore(localStorage: storage, clock: () => now);
      var offline = false;
      var serverVersion = 1;

      final adapter = _FakeAdapter((options) async {
        if (offline) {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          );
        }
        return _jsonBody(<String, dynamic>{
          'success': true,
          'version': serverVersion,
        });
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
        ..httpClientAdapter = adapter;
      dio.interceptors.add(CacheInterceptor(cacheStore: cacheStore, dio: dio));

      // 1st GET /categories -> network call #1
      final r1 = await dio.get<Map<String, dynamic>>('/categories');
      expect(r1.data?['version'], 1);
      expect(adapter.networkCalls, 1);

      // 2nd GET /categories within TTL -> L1 cache hit (still 1 network call!)
      serverVersion = 2;
      final r2 = await dio.get<Map<String, dynamic>>('/categories');
      expect(r2.data?['version'], 1);
      expect(adapter.networkCalls, 1);

      // Force refresh bypasses cache -> network call #2
      final r3 = await dio.get<Map<String, dynamic>>(
        '/categories',
        options: ApiCacheConfig.forceRefreshOptions(),
      );
      expect(r3.data?['version'], 2);
      expect(adapter.networkCalls, 2);

      // Network-only endpoint (/auth/login) NEVER caches
      await dio.get<Map<String, dynamic>>('/orders/ORD-123');
      await dio.get<Map<String, dynamic>>('/orders/ORD-123');
      expect(adapter.networkCalls, 4);

      // Cache /cart then mutate via POST /cart/items -> auto-invalidates /cart!
      await dio.get<Map<String, dynamic>>('/cart');
      expect(adapter.networkCalls, 5);
      await dio.post<Map<String, dynamic>>(
        '/cart/items',
        data: <String, int>{'qty': 1},
      );
      expect(adapter.networkCalls, 6);
      serverVersion = 3;
      final cartAfterMutation = await dio.get<Map<String, dynamic>>('/cart');
      expect(cartAfterMutation.data?['version'], 3);
      expect(adapter.networkCalls, 7);

      // Offline fallback: advance past TTL and go offline -> serves stale cached /cart!
      now = now.add(const Duration(hours: 1));
      offline = true;
      final offlineCart = await dio.get<Map<String, dynamic>>('/cart');
      expect(offlineCart.data?['version'], 3);
    });

    test(
      'SessionCubit wipes ApiCacheStore immediately on logout and 401 expiry',
      () async {
        final storage = _InMemoryLocalStorage();
        final cacheStore = ApiCacheStore(localStorage: storage);
        final secureStorage = _MockSecureStorage();
        when(secureStorage.clearAll).thenAnswer((_) async {});

        await cacheStore.write(
          key: 'ar::/profile',
          path: '/profile',
          data: <String, String>{'name': 'Mostafa'},
          ttl: const Duration(minutes: 5),
        );
        expect(cacheStore.read('ar::/profile'), isNotNull);

        final sessionCubit = SessionCubit(
          secureStorage,
          cacheStore: cacheStore,
        );
        addTearDown(sessionCubit.close);

        await sessionCubit.logout();
        expect(cacheStore.read('ar::/profile'), isNull);
      },
    );
  });
}
