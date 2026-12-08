import 'package:dio/dio.dart';

/// Cache strategy applied per endpoint in [ApiCacheConfig].
enum CachePolicy {
  /// Serve fresh cached response immediately until TTL expires.
  cacheFirst,

  /// Serve cached response immediately and refresh silently in the background.
  staleWhileRevalidate,

  /// Always hit the network; never read or write cache (auth, OTP, checkout).
  networkOnly,
}

/// Immutable cache rule associating a [CachePolicy] with its [ttl].
class CacheRule {
  const CacheRule({required this.policy, this.ttl = Duration.zero});

  const CacheRule.networkOnly()
    : policy = CachePolicy.networkOnly,
      ttl = Duration.zero;

  final CachePolicy policy;
  final Duration ttl;
}

/// Centralized per-endpoint cache policies and write-invalidation rules.
abstract final class ApiCacheConfig {
  static const String forceRefreshKey = 'cache_force_refresh';
  static const String backgroundRevalidateKey = 'cache_bg_revalidate';

  /// Pass to `ApiClient.get(..., options: ApiCacheConfig.forceRefreshOptions())`
  /// on pull-to-refresh to bypass cached entries and refresh from the server.
  static Options forceRefreshOptions() =>
      Options(extra: const <String, Object>{forceRefreshKey: true});

  /// Resolves the caching policy for a given API request [path].
  static CacheRule resolve(String path) {
    final normalized = _normalizePath(path);

    // Strictly Network-Only: auth, OTP, coupon validation, live order tracking.
    if (normalized.startsWith('/auth/') ||
        normalized == '/orders/validate-coupon' ||
        (normalized.startsWith('/orders/') && normalized != '/orders')) {
      return const CacheRule.networkOnly();
    }

    // Cache-First with TTL: semi-static catalog browsing.
    if (normalized == '/categories') {
      return const CacheRule(
        policy: CachePolicy.cacheFirst,
        ttl: Duration(minutes: 15),
      );
    }
    if (normalized.startsWith('/categories/') &&
        normalized.endsWith('/products')) {
      return const CacheRule(
        policy: CachePolicy.cacheFirst,
        ttl: Duration(minutes: 5),
      );
    }
    if (normalized.startsWith('/products/')) {
      return const CacheRule(
        policy: CachePolicy.cacheFirst,
        ttl: Duration(minutes: 5),
      );
    }

    // Stale-While-Revalidate: dynamic feeds and user-scoped lists.
    if (normalized == '/home/featured') {
      return const CacheRule(
        policy: CachePolicy.staleWhileRevalidate,
        ttl: Duration(minutes: 3),
      );
    }
    if (normalized == '/cart' ||
        normalized == '/wishlist' ||
        normalized == '/orders' ||
        normalized == '/notifications') {
      return const CacheRule(
        policy: CachePolicy.staleWhileRevalidate,
        ttl: Duration(minutes: 2),
      );
    }
    if (normalized == '/profile') {
      return const CacheRule(
        policy: CachePolicy.staleWhileRevalidate,
        ttl: Duration(minutes: 5),
      );
    }

    // Safe by default: never cache unknown endpoints accidentally.
    return const CacheRule.networkOnly();
  }

  /// Returns cache path prefixes to invalidate after a successful mutation
  /// (`POST`, `PATCH`, `PUT`, `DELETE`) on [mutationPath].
  ///
  /// Returning `['*']` signals a full user cache wipe (e.g., auth lifecycle).
  static List<String> invalidationPrefixesFor(String mutationPath) {
    final normalized = _normalizePath(mutationPath);

    if (normalized.startsWith('/auth/')) {
      return const <String>['*'];
    }
    if (normalized.startsWith('/cart')) {
      return const <String>['/cart', '/products/'];
    }
    if (normalized.startsWith('/wishlist')) {
      return const <String>[
        '/wishlist',
        '/home/featured',
        '/categories/',
        '/products/',
        '/profile',
        '/cart',
      ];
    }
    if (normalized.startsWith('/orders')) {
      return const <String>[
        '/orders',
        '/cart',
        '/profile',
        '/products/',
        '/notifications',
      ];
    }
    if (normalized.startsWith('/notifications')) {
      return const <String>['/notifications'];
    }
    if (normalized.startsWith('/profile')) {
      return const <String>['/profile'];
    }
    return const <String>[];
  }

  static String _normalizePath(String path) {
    final withoutQuery = path.split('?').first.trim();
    if (withoutQuery.startsWith('/')) return withoutQuery;
    return '/$withoutQuery';
  }
}
