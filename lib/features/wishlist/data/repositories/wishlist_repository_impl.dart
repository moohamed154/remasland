import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/features/wishlist/domain/entities/wishlist_item.dart';
import 'package:remas_land/features/wishlist/domain/repositories/wishlist_repository.dart';

/// Concrete [WishlistRepository] synced with the live Express + Turso Wishlist API.
class WishlistRepositoryImpl implements WishlistRepository {
  const WishlistRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<List<WishlistItem>>> fetchWishlist({
    Object? cancelToken,
    bool forceRefresh = false,
  }) {
    return safeApiCall<List<WishlistItem>>(() async {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.wishlist,
        cancelToken: cancelToken is CancelToken ? cancelToken : null,
        forceRefresh: forceRefresh,
      );
      return _parseList(response.data);
    });
  }

  @override
  Future<Result<List<WishlistItem>>> removeItem(String itemId) {
    return safeApiCall<List<WishlistItem>>(() async {
      final response = await _apiClient.delete<Map<String, dynamic>>(
        ApiEndpoints.wishlistItem(itemId),
      );
      return _parseList(response.data);
    });
  }

  @override
  Future<Result<int>> addItemToCart(WishlistItem item) {
    return safeApiCall<int>(() async {
      final section = item.category == WishlistFilter.cheese
          ? 'cheese'
          : 'milk';
      final imageKey = switch (item.key) {
        WishlistProductKey.baramiliCheese => 'prodBaramiliCheese',
        WishlistProductKey.pasteurizedMilk => 'prodPasteurizedMilk',
        WishlistProductKey.baladiGhee => 'prodBaladiGhee',
        WishlistProductKey.naturalYogurt => 'prodNaturalYogurt',
        WishlistProductKey.baladiCream => 'prodBaladiCream',
      };
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.cartItems,
        data: <String, dynamic>{
          'id': 'from_${item.id}',
          'product_key': item.key.name,
          'section_key': section,
          'unit_price': item.price,
          'quantity': 1,
          'badge_type': item.discountAmount != null ? 'discount' : 'fresh',
          'image_key': imageKey,
        },
      );
      final meta = response.data?['meta'] as Map<String, dynamic>?;
      return (meta?['total_units'] as num?)?.toInt() ?? 1;
    });
  }

  @override
  Future<Result<int>> moveAllToCart() {
    return safeApiCall<int>(() async {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.wishlistMoveAllToCart,
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      return (data?['moved_count'] as num?)?.toInt() ?? 0;
    });
  }

  List<WishlistItem> _parseList(Map<String, dynamic>? body) {
    final rawList = (body?['data'] as List<dynamic>?) ?? <dynamic>[];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(_fromJson)
        .toList(growable: false);
  }

  WishlistItem _fromJson(Map<String, dynamic> json) {
    final productKey = (json['product_key'] ?? '') as String;
    final categoryKey = (json['category_filter'] ?? 'all') as String;
    final stockKey = (json['stock_tag'] ?? 'inStock') as String;
    final overlayKey = (json['overlay_badge'] ?? 'none') as String;

    final resolvedKey = switch (productKey) {
      'baramiliCheese' ||
      'naturalFeta' ||
      'premiumFeta' => WishlistProductKey.baramiliCheese,
      'pasteurizedMilk' ||
      'fullCreamMilk' => WishlistProductKey.pasteurizedMilk,
      'baladiGhee' ||
      'baladiButter' ||
      'farmButter' => WishlistProductKey.baladiGhee,
      'naturalYogurt' => WishlistProductKey.naturalYogurt,
      'baladiCream' => WishlistProductKey.baladiCream,
      _ => WishlistProductKey.pasteurizedMilk,
    };

    return WishlistItem(
      id: (json['id'] ?? '').toString(),
      key: resolvedKey,
      category: WishlistFilter.values.firstWhere(
        (e) => e.name == categoryKey,
        orElse: () => WishlistFilter.milkAndCream,
      ),
      price: (json['price'] as num?)?.toInt() ?? 0,
      oldPrice: (json['old_price'] as num?)?.toInt(),
      discountAmount: (json['discount_amount'] as num?)?.toInt(),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      stockTag: WishlistStockTag.values.firstWhere(
        (e) => e.name == stockKey,
        orElse: () => WishlistStockTag.inStock,
      ),
      overlayBadge: WishlistOverlayBadge.values.firstWhere(
        (e) => e.name == overlayKey,
        orElse: () => WishlistOverlayBadge.none,
      ),
      imageAsset:
          AppAssets.resolveKey(json['image_key'] as String?) ??
          AppAssets.prodBaramiliCheese,
      nameEn: json['name_en'] as String?,
      nameAr: json['name_ar'] as String?,
      subtitleEn: json['subtitle_en'] as String?,
      subtitleAr: json['subtitle_ar'] as String?,
    );
  }
}
