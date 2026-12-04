import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/features/product_details/domain/repositories/product_details_repository.dart';
import 'package:remas_land/features/product_details/presentation/cubit/product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit({
    required this._repository,
    this._cartBadgeCubit,
    this._catalogSyncCubit,
  }) : super(const ProductDetailsState());

  final ProductDetailsRepository _repository;
  final CartBadgeCubit? _cartBadgeCubit;
  final CatalogSyncCubit? _catalogSyncCubit;
  CancelToken? _cancelToken;

  Future<void> loadProduct(
    String productId, {
    bool forceRefresh = false,
  }) async {
    _cancelToken?.cancel('Reloading product details');
    _cancelToken = CancelToken();

    emit(
      state.copyWith(
        status: ProductDetailsStatus.loading,
        quantity: 1,
        clearFailure: true,
      ),
    );

    final result = await _repository.fetchProduct(
      productId,
      cancelToken: _cancelToken,
      forceRefresh: forceRefresh,
    );
    if (isClosed) return;

    result.when(
      success: (product) {
        emit(
          state.copyWith(
            status: ProductDetailsStatus.success,
            product: product,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            status: ProductDetailsStatus.failure,
            failure: failure,
          ),
        );
      },
    );
  }

  void incrementQuantity() {
    if (state.quantity >= 20) return;
    emit(state.copyWith(quantity: state.quantity + 1));
  }

  void decrementQuantity() {
    if (state.quantity <= 1) return;
    emit(state.copyWith(quantity: state.quantity - 1));
  }

  Future<bool> addToCart() async {
    final product = state.product;
    if (product == null || state.isAddingToCart) return false;

    emit(state.copyWith(isAddingToCart: true, clearFailure: true));

    final addedQty = state.quantity;
    final result = await _repository.addToCart(product, quantity: addedQty);
    if (isClosed) return false;

    return result.when<bool>(
      success: (totalUnits) {
        _cartBadgeCubit?.setCount(totalUnits);
        _catalogSyncCubit?.notifyCartChanged();
        emit(
          state.copyWith(
            isAddingToCart: false,
            product: product.copyWith(
              inCartQuantity: product.inCartQuantity + addedQty,
            ),
            clearFailure: true,
          ),
        );
        return true;
      },
      failure: (failure) {
        emit(state.copyWith(isAddingToCart: false, failure: failure));
        return false;
      },
    );
  }

  Future<bool?> toggleWishlist() async {
    final product = state.product;
    if (product == null) return null;

    final optimistic = !product.isWishlisted;
    emit(state.copyWith(product: product.copyWith(isWishlisted: optimistic)));

    final result = await _repository.toggleWishlist(product);
    if (isClosed) return null;

    return result.when<bool?>(
      success: (wishlisted) {
        _catalogSyncCubit?.notifyWishlistChanged();
        emit(
          state.copyWith(
            product: product.copyWith(isWishlisted: wishlisted),
            clearFailure: true,
          ),
        );
        return wishlisted;
      },
      failure: (failure) {
        emit(
          state.copyWith(
            product: product.copyWith(isWishlisted: !optimistic),
            failure: failure,
          ),
        );
        return null;
      },
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('ProductDetailsCubit disposed');
    return super.close();
  }
}
