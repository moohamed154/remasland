import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/categories/domain/entities/category_product.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';

/// Pure Dart domain contract for Categories & Category Products catalog actions.
abstract interface class CategoriesRepository {
  Future<Result<List<DairyCategory>>> fetchCategories({
    String? query,
    String? type,
    String? sort,
    Object? cancelToken,
    bool forceRefresh = false,
  });

  Future<Result<List<CategoryProduct>>> fetchProductsByCategory(
    String categoryKey, {
    String? query,
    Object? cancelToken,
    bool forceRefresh = false,
  });

  Future<Result<int>> addProductToCart(CategoryProduct product);

  Future<Result<int>> updateCartProductQuantity({
    required String productId,
    required int quantity,
  });

  Future<Result<bool>> toggleProductWishlist(CategoryProduct product);
}
