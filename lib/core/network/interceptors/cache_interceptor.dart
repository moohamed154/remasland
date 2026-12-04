import 'dart:async';

import 'package:dio/dio.dart';
import 'package:remas_land/core/cache/api_cache_store.dart';
import 'package:remas_land/core/cache/cache_policy.dart';

/// Dio interceptor enforcing per-endpoint [CachePolicy] rules, automatic
/// write-invalidation, silent Stale-While-Revalidate background refresh,
/// and offline cache fallback.
class CacheInterceptor extends Interceptor {
  CacheInterceptor({
    required this._cacheStore,
    required this._dio,
    this._revalidateCooldown = const Duration(seconds: 25),
  });

  final ApiCacheStore _cacheStore;
  final Dio _dio;
  final Duration _revalidateCooldown;
  final Set<String> _revalidatingKeys = <String>{};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.method.toUpperCase() != 'GET') {
      handler.next(options);
      return;
    }

    final rule = ApiCacheConfig.resolve(options.path);
    if (rule.policy == CachePolicy.networkOnly) {
      handler.next(options);
      return;
    }

    final forceRefresh =
        options.extra[ApiCacheConfig.forceRefreshKey] as bool? ?? false;
    final isBackgroundRevalidate =
        options.extra[ApiCacheConfig.backgroundRevalidateKey] as bool? ?? false;
    if (forceRefresh || isBackgroundRevalidate) {
      handler.next(options);
      return;
    }

    final cacheKey = _cacheKeyFor(options);
    final entry = _cacheStore.read(cacheKey);
    if (entry == null) {
      handler.next(options);
      return;
    }

    final nowMs = _cacheStore.nowMs;
    final isExpired = entry.isExpired(nowMs);

    if (rule.policy == CachePolicy.cacheFirst && !isExpired) {
      handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          statusCode: 200,
          data: entry.data,
        ),
      );
      return;
    }

    if (rule.policy == CachePolicy.staleWhileRevalidate && !isExpired) {
      if (entry.ageMs(nowMs) >= _revalidateCooldown.inMilliseconds) {
        _scheduleBackgroundRevalidation(options, cacheKey);
      }
      handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          statusCode: 200,
          data: entry.data,
        ),
      );
      return;
    }

    // Expired entry: proceed to network (will still serve stale entry in onError if offline).
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final options = response.requestOptions;
    final method = options.method.toUpperCase();
    final statusCode = response.statusCode ?? 0;

    if (statusCode >= 200 && statusCode < 300) {
      if (method == 'GET') {
        final rule = ApiCacheConfig.resolve(options.path);
        if (rule.policy != CachePolicy.networkOnly && response.data != null) {
          final cacheKey = _cacheKeyFor(options);
          await _cacheStore.write(
            key: cacheKey,
            path: _normalizedPath(options.path),
            data: response.data,
            ttl: rule.ttl,
          );
        }
      } else {
        final prefixes = ApiCacheConfig.invalidationPrefixesFor(options.path);
        if (prefixes.contains('*')) {
          await _cacheStore.clearAll();
        } else {
          for (final prefix in prefixes) {
            await _cacheStore.invalidateByPrefix(prefix);
          }
        }
      }
    }

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    final isBackgroundRevalidate =
        options.extra[ApiCacheConfig.backgroundRevalidateKey] as bool? ?? false;

    if (!isBackgroundRevalidate &&
        options.method.toUpperCase() == 'GET' &&
        _isOfflineOrTimeout(err)) {
      final rule = ApiCacheConfig.resolve(options.path);
      if (rule.policy != CachePolicy.networkOnly) {
        final cached = _cacheStore.read(_cacheKeyFor(options));
        if (cached != null) {
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: cached.data,
            ),
          );
          return;
        }
      }
    }

    handler.next(err);
  }

  void _scheduleBackgroundRevalidation(
    RequestOptions original,
    String cacheKey,
  ) {
    if (_revalidatingKeys.contains(cacheKey)) return;
    _revalidatingKeys.add(cacheKey);

    unawaited(
      _dio
          .get<dynamic>(
            original.path,
            queryParameters: original.queryParameters,
            options: Options(
              headers: Map<String, dynamic>.from(original.headers),
              extra: <String, dynamic>{
                ...original.extra,
                ApiCacheConfig.backgroundRevalidateKey: true,
              },
            ),
          )
          .catchError(
            (_) => Response<dynamic>(requestOptions: original, statusCode: 0),
          )
          .whenComplete(() => _revalidatingKeys.remove(cacheKey)),
    );
  }

  bool _isOfflineOrTimeout(DioException err) {
    return err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout;
  }

  String _cacheKeyFor(RequestOptions options) {
    final locale = (options.headers['Accept-Language'] ?? 'en').toString();
    final path = _normalizedPath(options.path);
    final query = options.queryParameters.isEmpty
        ? ''
        : '?${Uri(queryParameters: options.queryParameters.map((k, v) => MapEntry(k, '$v'))).query}';
    return '$locale::$path$query';
  }

  String _normalizedPath(String path) {
    final withoutQuery = path.split('?').first.trim();
    return withoutQuery.startsWith('/') ? withoutQuery : '/$withoutQuery';
  }
}
