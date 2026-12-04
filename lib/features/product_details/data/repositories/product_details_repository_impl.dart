import 'package:dio/dio.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/features/product_details/data/datasources/product_details_remote_ds.dart';
import 'package:remas_land/features/product_details/domain/entities/product_detail.dart';
import 'package:remas_land/features/product_details/domain/repositories/product_details_repository.dart';

class ProductDetailsRepositoryImpl implements ProductDetailsRepository {
  const ProductDetailsRepositoryImpl(this._remoteDataSource);

  final ProductDetailsRemoteDataSource _remoteDataSource;

  CancelToken? _asToken(Object? token) => token is CancelToken ? token : null;

  @override
  Future<Result<ProductDetail>> fetchProduct(
    String productId, {
    Object? cancelToken,
    bool forceRefresh = false,
  }) {
    return safeApiCall(
      () => _remoteDataSource.fetchProduct(
        productId,
        cancelToken: _asToken(cancelToken),
        forceRefresh: forceRefresh,
      ),
    );
  }

  @override
  Future<Result<int>> addToCart(
    ProductDetail product, {
    required int quantity,
  }) {
    return safeApiCall(
      () => _remoteDataSource.addToCart(product, quantity: quantity),
    );
  }

  @override
  Future<Result<bool>> toggleWishlist(ProductDetail product) {
    return safeApiCall(() => _remoteDataSource.toggleWishlist(product));
  }
}
