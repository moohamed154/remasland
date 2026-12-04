import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/product_details/domain/entities/product_detail.dart';

/// Pure Dart domain contract for the Product Details feature.
abstract interface class ProductDetailsRepository {
  Future<Result<ProductDetail>> fetchProduct(
    String productId, {
    Object? cancelToken,
    bool forceRefresh = false,
  });

  /// Adds [quantity] units of [product] to the cart and returns updated total cart units.
  Future<Result<int>> addToCart(ProductDetail product, {required int quantity});

  /// Toggles wishlist membership and returns the updated `isWishlisted` flag.
  Future<Result<bool>> toggleWishlist(ProductDetail product);
}
