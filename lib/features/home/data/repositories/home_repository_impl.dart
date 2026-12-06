import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/features/home/domain/entities/home_product.dart';
import 'package:remas_land/features/home/domain/repositories/home_repository.dart';

/// Concrete [HomeRepository] fetching featured dairy products from the live API.
class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<List<HomeProduct>>> fetchFeaturedProducts({
    String? query,
    Object? cancelToken,
    bool forceRefresh = false,
  }) {
    return safeApiCall<List<HomeProduct>>(() async {
      final trimmed = query?.trim();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.homeFeatured,
        queryParameters: trimmed != null && trimmed.isNotEmpty
            ? <String, dynamic>{'q': trimmed}
            : null,
        cancelToken: cancelToken is CancelToken ? cancelToken : null,
        forceRefresh: forceRefresh,
      );
      final rawList = (response.data?['data'] as List<dynamic>?) ?? <dynamic>[];
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(_fromJson)
          .toList(growable: false);
    });
  }

  @override
  Future<Result<int>> addProductToCart(HomeProduct product) {
    return safeApiCall<int>(() async {
      final (cartProductKey, sectionKey) = switch (product.key) {
        HomeProductKey.fullCreamMilk => ('fullCreamMilk', 'milk'),
        HomeProductKey.premiumFeta => ('naturalFeta', 'cheese'),
        HomeProductKey.farmButter => ('baladiButter', 'butter'),
        HomeProductKey.baladiCream => ('baladiCream', 'butter'),
      };
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.cartItems,
        data: <String, dynamic>{
          'id': product.id,
          'product_key': cartProductKey,
          'section_key': sectionKey,
          'unit_price': product.price,
          'quantity': 1,
          'badge_type': product.badgeType.name,
          'image_key': product.imageKey ?? 'catFreshMilk',
        },
      );
      final meta = response.data?['meta'] as Map<String, dynamic>?;
      return (meta?['total_units'] as num?)?.toInt() ?? 1;
    });
  }

  @override
  Future<Result<bool>> toggleProductWishlist(HomeProduct product) {
    return safeApiCall<bool>(() async {
      final (wishProductKey, categoryFilter) = switch (product.key) {
        HomeProductKey.fullCreamMilk => ('pasteurizedMilk', 'milkAndCream'),
        HomeProductKey.premiumFeta => ('baramiliCheese', 'cheese'),
        HomeProductKey.farmButter => ('baladiGhee', 'cheese'),
        HomeProductKey.baladiCream => ('baladiCream', 'milkAndCream'),
      };
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.wishlistToggle,
        data: <String, dynamic>{
          'id': product.id,
          'product_key': wishProductKey,
          'category_filter': categoryFilter,
          'price': product.price,
          'discount_amount': product.discountAmount,
          'rating': 4.9,
          'review_count': 120,
          'stock_tag': 'inStock',
          'overlay_badge': product.discountAmount != null
              ? 'discount'
              : 'freshToday',
          'image_key': product.imageKey ?? 'catFreshMilk',
        },
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      return (data?['is_wishlisted'] as bool?) ?? false;
    });
  }

  HomeProduct _fromJson(Map<String, dynamic> json) {
    final keyStr = (json['key'] ?? '') as String;
    final badgeStr = (json['badge_type'] ?? 'fresh') as String;
    final imageKey = json['image_key'] as String?;

    return HomeProduct(
      id: (json['id'] ?? '').toString(),
      key: HomeProductKey.values.firstWhere(
        (e) => e.name == keyStr,
        orElse: () => HomeProductKey.fullCreamMilk,
      ),
      price: (json['price'] as num?)?.toInt() ?? 0,
      badgeType: ProductBadgeType.values.firstWhere(
        (e) => e.name == badgeStr,
        orElse: () => ProductBadgeType.fresh,
      ),
      discountAmount: (json['discount_amount'] as num?)?.toInt(),
      emoji: (json['emoji'] ?? '🥛') as String,
      imageKey: imageKey,
      imageAsset: AppAssets.resolveKey(imageKey),
      isWishlisted: (json['is_wishlisted'] as bool?) ?? false,
    );
  }
}
