import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/home/domain/entities/home_product.dart';

/// Pure Dart domain contract for Home screen catalog data.
abstract interface class HomeRepository {
  Future<Result<List<HomeProduct>>> fetchFeaturedProducts({
    String? query,
    Object? cancelToken,
    bool forceRefresh = false,
  });

  Future<Result<int>> addProductToCart(HomeProduct product);

  Future<Result<bool>> toggleProductWishlist(HomeProduct product);
}
