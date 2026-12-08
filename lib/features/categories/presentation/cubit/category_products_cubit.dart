import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/utils/app_debouncer.dart';
import 'package:remas_land/features/categories/domain/entities/category_product.dart';
import 'package:remas_land/features/categories/domain/repositories/categories_repository.dart';

enum CategoryProductsStatus { initial, loading, success, failure }

class CategoryProductsState extends Equatable {
  const CategoryProductsState({
    this.status = CategoryProductsStatus.initial,
    this.products = const <CategoryProduct>[],
    this.searchQuery = '',
    this.isSearching = false,
    this.failure,
  });

  final CategoryProductsStatus status;
  final List<CategoryProduct> products;
  final String searchQuery;
  final bool isSearching;
  final AppFailure? failure;

  CategoryProductsState copyWith({
    CategoryProductsStatus? status,
    List<CategoryProduct>? products,
    String? searchQuery,
    bool? isSearching,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return CategoryProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearching: isSearching ?? this.isSearching,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    products,
    searchQuery,
    isSearching,
    failure,
  ];
}

class CategoryProductsCubit extends Cubit<CategoryProductsState> {
  CategoryProductsCubit({
    required this._repository,
    required this._cartBadgeCubit,
    required this._catalogSyncCubit,
    Duration searchDebounce = const Duration(milliseconds: 400),
  }) : _searchDebouncer = AppDebouncer(delay: searchDebounce),
       super(const CategoryProductsState());

  static final RegExp _multiSpace = RegExp(r'\s+');

  final CategoriesRepository _repository;
  final CartBadgeCubit _cartBadgeCubit;
  final CatalogSyncCubit _catalogSyncCubit;
  final AppDebouncer _searchDebouncer;

  CancelToken? _cancelToken;
  int _requestSeq = 0;
  String _activeCategoryKey = 'all';
  String? _lastFetchedSignature;

  String _normalizeQuery(String raw) => raw.trim().replaceAll(_multiSpace, ' ');

  String _signatureFor(String categoryKey, String query) =>
      '$categoryKey|$query';

  Future<void> loadProducts(
    String categoryKey, {
    bool forceRefresh = false,
  }) async {
    _searchDebouncer.cancel();
    final isSameCategory = _activeCategoryKey == categoryKey;
    _activeCategoryKey = categoryKey;
    final activeQuery = isSameCategory ? state.searchQuery : '';
    if (!isSameCategory && state.searchQuery.isNotEmpty) {
      emit(state.copyWith(searchQuery: ''));
    }
    await _fetchProducts(
      categoryKey: categoryKey,
      query: activeQuery,
      isSearch: false,
      forceRefresh: forceRefresh,
    );
  }

  void updateSearchQuery(String query) {
    final normalized = _normalizeQuery(query);
    if (normalized == state.searchQuery) return;
    emit(state.copyWith(searchQuery: normalized));

    _searchDebouncer.run(() {
      if (isClosed) return;
      final sig = _signatureFor(_activeCategoryKey, normalized);
      if (sig == _lastFetchedSignature &&
          state.status == CategoryProductsStatus.success) {
        return;
      }
      unawaited(
        _fetchProducts(
          categoryKey: _activeCategoryKey,
          query: normalized,
          isSearch: true,
        ),
      );
    });
  }

  void submitSearch(String query) {
    final normalized = _normalizeQuery(query);
    _searchDebouncer.cancel();
    if (normalized != state.searchQuery) {
      emit(state.copyWith(searchQuery: normalized));
    }
    final sig = _signatureFor(_activeCategoryKey, normalized);
    if (sig == _lastFetchedSignature &&
        state.status == CategoryProductsStatus.success &&
        !state.isSearching) {
      return;
    }
    unawaited(
      _fetchProducts(
        categoryKey: _activeCategoryKey,
        query: normalized,
        isSearch: true,
      ),
    );
  }

  void clearSearch() {
    _searchDebouncer.cancel();
    if (state.searchQuery.isEmpty) return;
    emit(state.copyWith(searchQuery: ''));
    final sig = _signatureFor(_activeCategoryKey, '');
    if (sig == _lastFetchedSignature &&
        state.status == CategoryProductsStatus.success &&
        !state.isSearching) {
      return;
    }
    unawaited(
      _fetchProducts(
        categoryKey: _activeCategoryKey,
        query: '',
        isSearch: true,
      ),
    );
  }

  Future<void> _fetchProducts({
    required String categoryKey,
    required String query,
    required bool isSearch,
    bool forceRefresh = false,
  }) async {
    final seq = ++_requestSeq;
    _cancelToken?.cancel('Superseded by newer category products request');
    final token = CancelToken();
    _cancelToken = token;

    if (isSearch && state.status == CategoryProductsStatus.success) {
      emit(state.copyWith(isSearching: true, clearFailure: true));
    } else {
      emit(
        state.copyWith(
          status: CategoryProductsStatus.loading,
          isSearching: isSearch,
          clearFailure: true,
        ),
      );
    }

    final result = await _repository.fetchProductsByCategory(
      categoryKey,
      query: query.isEmpty ? null : query,
      cancelToken: token,
      forceRefresh: forceRefresh,
    );
    if (isClosed || seq != _requestSeq) return;

    result.when(
      success: (items) {
        _lastFetchedSignature = _signatureFor(categoryKey, query);
        emit(
          state.copyWith(
            status: CategoryProductsStatus.success,
            products: items,
            isSearching: false,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            status: CategoryProductsStatus.failure,
            isSearching: false,
            failure: failure,
          ),
        );
      },
    );
  }

  void _setProductCartQuantity(String productId, int quantity) {
    emit(
      state.copyWith(
        products: state.products
            .map(
              (p) =>
                  p.id == productId ? p.copyWith(inCartQuantity: quantity) : p,
            )
            .toList(growable: false),
        clearFailure: true,
      ),
    );
  }

  Future<bool> addToCart(CategoryProduct product) async {
    final previousQty = product.inCartQuantity;
    final nextQty = previousQty + 1;
    _setProductCartQuantity(product.id, nextQty);

    final result = await _repository.addProductToCart(product);
    if (isClosed) return false;

    final ok = result.when<bool>(
      success: (totalUnits) {
        _cartBadgeCubit.setCount(totalUnits);
        _catalogSyncCubit.notifyCartChanged();
        return true;
      },
      failure: (failure) {
        _setProductCartQuantity(product.id, previousQty);
        emit(state.copyWith(failure: failure));
        return false;
      },
    );
    return ok;
  }

  Future<bool> incrementCartQuantity(CategoryProduct product) async {
    if (product.inCartQuantity <= 0) {
      return await addToCart(product);
    }
    final previousQty = product.inCartQuantity;
    final nextQty = previousQty + 1;
    _setProductCartQuantity(product.id, nextQty);

    final result = await _repository.updateCartProductQuantity(
      productId: product.id,
      quantity: nextQty,
    );
    if (isClosed) return false;

    return result.when<bool>(
      success: (totalUnits) {
        _cartBadgeCubit.setCount(totalUnits);
        _catalogSyncCubit.notifyCartChanged();
        return true;
      },
      failure: (failure) {
        _setProductCartQuantity(product.id, previousQty);
        emit(state.copyWith(failure: failure));
        return false;
      },
    );
  }

  Future<bool> decrementCartQuantity(CategoryProduct product) async {
    final previousQty = product.inCartQuantity;
    if (previousQty <= 0) return false;
    final nextQty = previousQty - 1;
    _setProductCartQuantity(product.id, nextQty);

    final result = await _repository.updateCartProductQuantity(
      productId: product.id,
      quantity: nextQty,
    );
    if (isClosed) return false;

    return result.when<bool>(
      success: (totalUnits) {
        _cartBadgeCubit.setCount(totalUnits);
        _catalogSyncCubit.notifyCartChanged();
        return true;
      },
      failure: (failure) {
        _setProductCartQuantity(product.id, previousQty);
        emit(state.copyWith(failure: failure));
        return false;
      },
    );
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
    _searchDebouncer.dispose();
    _cancelToken?.cancel('CategoryProductsCubit disposed');
    return super.close();
  }
}
