import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/features/categories/domain/entities/category_product.dart';
import 'package:remas_land/features/categories/domain/repositories/categories_repository.dart';

enum CategoryProductsStatus { initial, loading, success, failure }

class CategoryProductsState extends Equatable {
  const CategoryProductsState({
    this.status = CategoryProductsStatus.initial,
    this.products = const <CategoryProduct>[],
    this.searchQuery = '',
    this.failure,
  });

  final CategoryProductsStatus status;
  final List<CategoryProduct> products;
  final String searchQuery;
  final AppFailure? failure;

  CategoryProductsState copyWith({
    CategoryProductsStatus? status,
    List<CategoryProduct>? products,
    String? searchQuery,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return CategoryProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      searchQuery: searchQuery ?? this.searchQuery,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, products, searchQuery, failure];
}

class CategoryProductsCubit extends Cubit<CategoryProductsState> {
  CategoryProductsCubit({
    required this._repository,
    required this._cartBadgeCubit,
    required this._catalogSyncCubit,
  }) : super(const CategoryProductsState());

  final CategoriesRepository _repository;
  final CartBadgeCubit _cartBadgeCubit;
  final CatalogSyncCubit _catalogSyncCubit;
  CancelToken? _cancelToken;

  Future<void> loadProducts(String categoryKey) async {
    _cancelToken?.cancel('Reloading category products');
    _cancelToken = CancelToken();
    emit(
      state.copyWith(
        status: CategoryProductsStatus.loading,
        clearFailure: true,
      ),
    );

    final result = await _repository.fetchProductsByCategory(
      categoryKey,
      cancelToken: _cancelToken,
    );
    if (isClosed) return;

    result.when(
      success: (items) {
        emit(
          state.copyWith(
            status: CategoryProductsStatus.success,
            products: items,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            status: CategoryProductsStatus.failure,
            failure: failure,
          ),
        );
      },
    );
  }

  void updateSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query.trim()));
  }

  Future<bool> addToCart(CategoryProduct product) async {
    final result = await _repository.addProductToCart(product);
    if (isClosed) return false;

    final ok = result.when<bool>(
      success: (totalUnits) {
        _cartBadgeCubit.setCount(totalUnits);
        _catalogSyncCubit.notifyCartChanged();
        return true;
      },
      failure: (failure) {
        emit(state.copyWith(failure: failure));
        return false;
      },
    );
    return ok;
  }

  Future<bool?> toggleWishlist(CategoryProduct product) async {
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

    final finalState = result.when<bool?>(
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
        _catalogSyncCubit.notifyWishlistChanged();
        return isWishlisted;
      },
      failure: (failure) {
        // Revert optimistic update on failure.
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
    return finalState;
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('CategoryProductsCubit disposed');
    return super.close();
  }
}
