import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/features/home/domain/entities/home_product.dart';
import 'package:remas_land/features/home/domain/repositories/home_repository.dart';
import 'package:remas_land/features/home/presentation/cubit/home_state.dart';

/// Manages Home screen featured products, search filter, hero carousel,
/// and live Add-to-Cart / Wishlist toggling.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository, {this._cartBadgeCubit, this._catalogSyncCubit})
    : super(const HomeState());

  final HomeRepository _repository;
  final CartBadgeCubit? _cartBadgeCubit;
  final CatalogSyncCubit? _catalogSyncCubit;
  CancelToken? _cancelToken;

  Future<void> loadHome() async {
    if (state.status == HomeStatus.loading) return;

    _cancelToken = CancelToken();
    emit(state.copyWith(status: HomeStatus.loading, clearFailure: true));

    final result = await _repository.fetchFeaturedProducts(
      cancelToken: _cancelToken,
    );

    if (isClosed) return;

    result.when(
      success: (products) => emit(
        state.copyWith(
          status: HomeStatus.success,
          products: products,
          clearFailure: true,
        ),
      ),
      failure: (failure) =>
          emit(state.copyWith(status: HomeStatus.failure, failure: failure)),
    );
  }

  void setSearchQuery(String query) {
    final normalized = query.trim();
    if (normalized == state.searchQuery) return;
    emit(state.copyWith(searchQuery: normalized));
  }

  void setBannerIndex(int index) {
    if (index == state.activeBannerIndex) return;
    emit(state.copyWith(activeBannerIndex: index));
  }

  Future<bool> addToCart(HomeProduct product) async {
    final result = await _repository.addProductToCart(product);
    if (isClosed) return false;

    final ok = result.when<bool>(
      success: (totalUnits) {
        _cartBadgeCubit?.setCount(totalUnits);
        _catalogSyncCubit?.notifyCartChanged();
        return true;
      },
      failure: (failure) {
        emit(state.copyWith(failure: failure));
        return false;
      },
    );
    return ok;
  }

  Future<bool?> toggleWishlist(HomeProduct product) async {
    final optimistic = !product.isWishlisted;
    emit(
      state.copyWith(
        products: state.products
            .map(
              (p) =>
                  p.id == product.id ? p.copyWith(isWishlisted: optimistic) : p,
            )
            .toList(growable: false),
        clearFailure: true,
      ),
    );

    final result = await _repository.toggleProductWishlist(product);
    if (isClosed) return null;

    final isNowWished = result.when<bool?>(
      success: (isWishlisted) {
        emit(
          state.copyWith(
            products: state.products
                .map(
                  (p) => p.id == product.id
                      ? p.copyWith(isWishlisted: isWishlisted)
                      : p,
                )
                .toList(growable: false),
          ),
        );
        _catalogSyncCubit?.notifyWishlistChanged();
        return isWishlisted;
      },
      failure: (failure) {
        emit(
          state.copyWith(
            products: state.products
                .map(
                  (p) => p.id == product.id
                      ? p.copyWith(isWishlisted: product.isWishlisted)
                      : p,
                )
                .toList(growable: false),
            failure: failure,
          ),
        );
        return null;
      },
    );
    return isNowWished;
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('HomeCubit disposed');
    return super.close();
  }
}
