import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/features/categories/domain/entities/category_product.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';
import 'package:remas_land/features/categories/domain/repositories/categories_repository.dart';

/// Concrete [CategoriesRepository] fetching dairy categories & products from the live API.
class CategoriesRepositoryImpl implements CategoriesRepository {
  const CategoriesRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<List<DairyCategory>>> fetchCategories({
    String? query,
    String? type,
    String? sort,
    Object? cancelToken,
    bool forceRefresh = false,
  }) {
    return safeApiCall<List<DairyCategory>>(() async {
      final trimmed = query?.trim();
      final queryParams = <String, dynamic>{
        if (trimmed != null && trimmed.isNotEmpty) 'q': trimmed,
        if (type != null && type.isNotEmpty && type != 'all') 'type': type,
        if (sort != null && sort.isNotEmpty && sort != 'featured') 'sort': sort,
      };
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.categories,
        queryParameters: queryParams.isEmpty ? null : queryParams,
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
  Future<Result<List<CategoryProduct>>> fetchProductsByCategory(
    String categoryKey, {
    String? query,
    Object? cancelToken,
    bool forceRefresh = false,
  }) {
    return safeApiCall<List<CategoryProduct>>(() async {
      final trimmed = query?.trim();
      final token = cancelToken is CancelToken ? cancelToken : null;
      final productsFuture = _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.categoryProducts(categoryKey),
        queryParameters: trimmed != null && trimmed.isNotEmpty
            ? <String, dynamic>{'q': trimmed}
            : null,
        cancelToken: token,
        forceRefresh: forceRefresh,
      );
      final cartQtyFuture = _fetchCartQuantities(cancelToken: token);

      final response = await productsFuture;
      final cartQtyById = await cartQtyFuture;
      final rawList = (response.data?['data'] as List<dynamic>?) ?? <dynamic>[];
      return rawList
          .whereType<Map<String, dynamic>>()
          .map((json) => _productFromJson(json, cartQtyById: cartQtyById))
          .toList(growable: false);
    });
  }

  Future<Map<String, int>> _fetchCartQuantities({
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.cart,
        cancelToken: cancelToken,
      );
      final rawItems =
          (response.data?['data'] as List<dynamic>?) ?? <dynamic>[];
      final map = <String, int>{};
      for (final item in rawItems.whereType<Map<String, dynamic>>()) {
        final id = (item['id'] ?? '').toString();
        final qty = (item['quantity'] as num?)?.toInt() ?? 0;
        if (id.isNotEmpty && qty > 0) {
          map[id] = qty;
        }
      }
      return map;
    } on Object {
      return const <String, int>{};
    }
  }

  int _extractTotalUnits(Map<String, dynamic>? body) {
    final meta = body?['meta'] as Map<String, dynamic>?;
    final metaUnits = (meta?['total_units'] as num?)?.toInt();
    if (metaUnits != null) return metaUnits;
    final rawItems = (body?['data'] as List<dynamic>?) ?? <dynamic>[];
    var total = 0;
    for (final item in rawItems.whereType<Map<String, dynamic>>()) {
      total += (item['quantity'] as num?)?.toInt() ?? 0;
    }
    return total;
  }

  @override
  Future<Result<int>> addProductToCart(CategoryProduct product) {
    return safeApiCall<int>(() async {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.cartItems,
        data: <String, dynamic>{
          'id': product.id,
          'product_key': product.productKey,
          'section_key': product.sectionKey,
          'unit_price': product.price,
          'quantity': 1,
          'badge_type': product.badgeType,
          'image_key': product.imageKey,
        },
      );
      final meta = response.data?['meta'] as Map<String, dynamic>?;
      return (meta?['total_units'] as num?)?.toInt() ?? 1;
    });
  }

  @override
  Future<Result<int>> updateCartProductQuantity({
    required String productId,
    required int quantity,
  }) {
    return safeApiCall<int>(() async {
      final response = quantity <= 0
          ? await _apiClient.delete<Map<String, dynamic>>(
              ApiEndpoints.cartItem(productId),
            )
          : await _apiClient.patch<Map<String, dynamic>>(
              ApiEndpoints.cartItem(productId),
              data: <String, dynamic>{'quantity': quantity},
            );
      return _extractTotalUnits(response.data);
    });
  }

  @override
  Future<Result<bool>> toggleProductWishlist(CategoryProduct product) {
    return safeApiCall<bool>(() async {
      final categoryFilter = product.sectionKey == 'cheese'
          ? 'cheese'
          : 'milkAndCream';
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.wishlistToggle,
        data: <String, dynamic>{
          'id': product.id,
          'product_key': product.productKey,
          'category_filter': categoryFilter,
          'price': product.price,
          'old_price': product.oldPrice,
          'discount_amount': product.discountAmount,
          'rating': product.rating,
          'review_count': product.reviewCount,
          'stock_tag': 'inStock',
          'overlay_badge': product.discountAmount != null
              ? 'discount'
              : 'freshToday',
          'image_key': product.imageKey,
        },
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      return (data?['is_wishlisted'] as bool?) ?? false;
    });
  }

  DairyCategory _fromJson(Map<String, dynamic> json) {
    final keyStr = (json['key'] ?? '') as String;
    final key = DairyCategoryKey.values.firstWhere(
      (e) => e.name == keyStr,
      orElse: () => DairyCategoryKey.freshMilk,
    );
    final fallbackImage = switch (key) {
      DairyCategoryKey.freshMilk => AppAssets.catFreshMilk,
      DairyCategoryKey.artisanCheese => AppAssets.prodFetaCheese,
      DairyCategoryKey.yogurtRayeb => AppAssets.catYogurt,
      DairyCategoryKey.creamButter => AppAssets.catButterGhee,
      DairyCategoryKey.juicesCocktails => AppAssets.catJuices,
      DairyCategoryKey.valueBoxes => AppAssets.catHeroDairy,
    };
    return DairyCategory(
      id: (json['id'] ?? '').toString(),
      key: key,
      itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
      iconAsset:
          AppAssets.resolveKey(json['icon_key'] as String?) ??
          AppAssets.icCatMilkDrop,
      imageAsset:
          AppAssets.resolveKey(json['image_key'] as String?) ?? fallbackImage,
      isBundleOffer: (json['is_bundle_offer'] as bool?) ?? false,
    );
  }

  CategoryProduct _productFromJson(
    Map<String, dynamic> json, {
    Map<String, int> cartQtyById = const <String, int>{},
  }) {
    final id = (json['id'] ?? '').toString();
    final imageKey = (json['image_key'] ?? 'catFreshMilk').toString();
    final jsonQty = (json['in_cart_quantity'] as num?)?.toInt() ?? 0;
    final mergedQty = cartQtyById[id] ?? jsonQty;
    return CategoryProduct(
      id: id,
      categoryKey: (json['category_key'] ?? 'freshMilk').toString(),
      productKey: (json['product_key'] ?? 'fullCreamMilk').toString(),
      sectionKey: (json['section_key'] ?? 'milk').toString(),
      nameEn: (json['name_en'] ?? '').toString(),
      nameAr: (json['name_ar'] ?? '').toString(),
      subtitleEn: (json['subtitle_en'] ?? '').toString(),
      subtitleAr: (json['subtitle_ar'] ?? '').toString(),
      price: (json['price'] as num?)?.toInt() ?? 0,
      oldPrice: (json['old_price'] as num?)?.toInt(),
      discountAmount: (json['discount_amount'] as num?)?.toInt(),
      badgeType: (json['badge_type'] ?? 'fresh').toString(),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 90,
      imageKey: imageKey,
      imageAsset: AppAssets.resolveKey(imageKey) ?? AppAssets.catFreshMilk,
      isWishlisted: (json['is_wishlisted'] as bool?) ?? false,
      inCartQuantity: mergedQty,
    );
  }
}
