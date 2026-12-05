import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/utils/app_debouncer.dart';
import 'package:remas_land/features/home/domain/entities/home_product.dart';
import 'package:remas_land/features/home/domain/repositories/home_repository.dart';
import 'package:remas_land/features/home/presentation/cubit/home_state.dart';

/// Manages Home screen featured products, debounced server-side search with
/// in-flight request cancellation, hero carousel, and live Cart/Wishlist sync.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this._repository, {
    this._cartBadgeCubit,
    this._catalogSyncCubit,
    Duration searchDebounce = const Duration(milliseconds: 400),
  }) : _searchDebouncer = AppDebouncer(delay: searchDebounce),
       super(const HomeState());

  static final RegExp _multiSpace = RegExp(r'\s+');

  final HomeRepository _repository;
  final CartBadgeCubit? _cartBadgeCubit;
  final CatalogSyncCubit? _catalogSyncCubit;
  final AppDebouncer _searchDebouncer;

  CancelToken? _cancelToken;
  int _requestSeq = 0;
  String? _lastFetchedQuery;

  String _normalizeQuery(String raw) => raw.trim().replaceAll(_multiSpace, ' ');

  Future<void> loadHome({bool forceRefresh = false}) async {
    _searchDebouncer.cancel();
    await _fetchProducts(
      query: state.searchQuery,
      isSearch: false,
      forceRefresh: forceRefresh,
    );
  }

  void setSearchQuery(String query) {
    final normalized = _normalizeQuery(query);
    if (normalized == state.searchQuery) return;
    emit(state.copyWith(searchQuery: normalized));

    _searchDebouncer.run(() {
      if (isClosed) return;
      if (normalized == _lastFetchedQuery &&
          state.status == HomeStatus.success) {
        return;
      }
      unawaited(_fetchProducts(query: normalized, isSearch: true));
    });
  }

  void submitSearch(String query) {
    final normalized = _normalizeQuery(query);
    _searchDebouncer.cancel();
    if (normalized != state.searchQuery) {
      emit(state.copyWith(searchQuery: normalized));
    }
    if (normalized == _lastFetchedQuery &&
        state.status == HomeStatus.success &&
        !state.isSearching) {
      return;
    }
    unawaited(_fetchProducts(query: normalized, isSearch: true));
  }

  void clearSearch() {
    _searchDebouncer.cancel();
    if (state.searchQuery.isEmpty) return;
    emit(state.copyWith(searchQuery: ''));
    if (_lastFetchedQuery == '' &&
        state.status == HomeStatus.success &&
        !state.isSearching) {
      return;
    }
    unawaited(_fetchProducts(query: '', isSearch: true));
  }

  Future<void> _fetchProducts({
    required String query,
    required bool isSearch,
    bool forceRefresh = false,
  }) async {
    final seq = ++_requestSeq;
    _cancelToken?.cancel('Superseded by newer home request');
    final token = CancelToken();
    _cancelToken = token;

    if (isSearch && state.status == HomeStatus.success) {
      emit(state.copyWith(isSearching: true, clearFailure: true));
    } else {
      emit(
        state.copyWith(
          status: HomeStatus.loading,
          isSearching: isSearch,
          clearFailure: true,
        ),
      );
    }

    final result = await _repository.fetchFeaturedProducts(
      query: query.isEmpty ? null : query,
      cancelToken: token,
      forceRefresh: forceRefresh,
    );

    if (isClosed || seq != _requestSeq) return;

    result.when(
      success: (products) {
        _lastFetchedQuery = query;
        emit(
          state.copyWith(
            status: HomeStatus.success,
            products: products,
            isSearching: false,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          status: HomeStatus.failure,
          isSearching: false,
          failure: failure,
        ),
      ),
    );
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
    _searchDebouncer.dispose();
    _cancelToken?.cancel('HomeCubit disposed');
    return super.close();
  }
}
