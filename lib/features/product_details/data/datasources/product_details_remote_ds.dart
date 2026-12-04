import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/features/product_details/domain/entities/product_detail.dart';

abstract interface class ProductDetailsRemoteDataSource {
  Future<ProductDetail> fetchProduct(
    String productId, {
    CancelToken? cancelToken,
    bool forceRefresh = false,
  });

  Future<int> addToCart(ProductDetail product, {required int quantity});

  Future<bool> toggleWishlist(ProductDetail product);
}

class ProductDetailsRemoteDataSourceImpl
    implements ProductDetailsRemoteDataSource {
  const ProductDetailsRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<ProductDetail> fetchProduct(
    String productId, {
    CancelToken? cancelToken,
    bool forceRefresh = false,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.productDetails(productId),
      cancelToken: cancelToken,
      forceRefresh: forceRefresh,
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    return _fromJson(data);
  }

  @override
  Future<int> addToCart(ProductDetail product, {required int quantity}) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.cartItems,
      data: <String, dynamic>{
        'id': product.id,
        'product_key': product.productKey,
        'section_key': product.sectionKey,
        'unit_price': product.price,
        'quantity': quantity,
        'badge_type': product.badgeType == 'discount'
            ? 'fresh'
            : product.badgeType,
        'image_key': product.imageKey,
      },
    );
    final meta = response.data?['meta'] as Map<String, dynamic>?;
    return (meta?['total_units'] as num?)?.toInt() ?? quantity;
  }

  @override
  Future<bool> toggleWishlist(ProductDetail product) async {
    final categoryFilter = switch (product.categoryKey) {
      'artisanCheese' || 'cheese' => 'cheese',
      'valueBoxes' || 'savings' => 'offers',
      _ => product.discountAmount != null ? 'offers' : 'milkAndCream',
    };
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
    return (data?['is_wishlisted'] as bool?) ?? !product.isWishlisted;
  }

  ProductDetail _fromJson(Map<String, dynamic> json) {
    final imageKey = (json['image_key'] ?? 'catFreshMilk').toString();
    final relatedRaw = json['related'] as List<dynamic>? ?? const <dynamic>[];
    final related = relatedRaw
        .whereType<Map<String, dynamic>>()
        .map((r) {
          final relKey = (r['image_key'] ?? 'catFreshMilk').toString();
          return RelatedProduct(
            id: (r['id'] ?? '').toString(),
            nameEn: (r['name_en'] ?? '').toString(),
            nameAr: (r['name_ar'] ?? '').toString(),
            subtitleEn: (r['subtitle_en'] ?? '').toString(),
            subtitleAr: (r['subtitle_ar'] ?? '').toString(),
            price: (r['price'] as num?)?.toInt() ?? 0,
            oldPrice: (r['old_price'] as num?)?.toInt(),
            rating: (r['rating'] as num?)?.toDouble() ?? 4.8,
            imageAsset: AppAssets.resolveKey(relKey) ?? AppAssets.catFreshMilk,
          );
        })
        .toList(growable: false);

    return ProductDetail(
      id: (json['id'] ?? '').toString(),
      categoryKey: (json['category_key'] ?? 'freshMilk').toString(),
      productKey: (json['product_key'] ?? 'fullCreamMilk').toString(),
      sectionKey: (json['section_key'] ?? 'milk').toString(),
      nameEn: (json['name_en'] ?? '').toString(),
      nameAr: (json['name_ar'] ?? '').toString(),
      subtitleEn: (json['subtitle_en'] ?? '').toString(),
      subtitleAr: (json['subtitle_ar'] ?? '').toString(),
      descriptionEn: (json['description_en'] ?? '').toString(),
      descriptionAr: (json['description_ar'] ?? '').toString(),
      price: (json['price'] as num?)?.toInt() ?? 0,
      oldPrice: (json['old_price'] as num?)?.toInt(),
      discountAmount: (json['discount_amount'] as num?)?.toInt(),
      badgeType: (json['badge_type'] ?? 'fresh').toString(),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 100,
      imageKey: imageKey,
      imageAsset: AppAssets.resolveKey(imageKey) ?? AppAssets.catFreshMilk,
      isWishlisted: json['is_wishlisted'] as bool? ?? false,
      inCartQuantity: (json['in_cart_quantity'] as num?)?.toInt() ?? 0,
      related: related,
    );
  }
}
