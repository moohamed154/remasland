import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/features/wishlist/domain/entities/wishlist_item.dart';
import 'package:remas_land/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:remas_land/features/wishlist/presentation/cubit/wishlist_state.dart';

/// Manages Wishlist items, filters, and syncs mutations with the live API.
class WishlistCubit extends Cubit<WishlistState> {
  WishlistCubit({
    required this._repository,
    required this._cartBadgeCubit,
    this._catalogSyncCubit,
  }) : super(const WishlistState());

  final WishlistRepository _repository;
  final CartBadgeCubit _cartBadgeCubit;
  final CatalogSyncCubit? _catalogSyncCubit;
  CancelToken? _cancelToken;

  Future<void> loadWishlist({bool forceRefresh = false}) async {
    _cancelToken?.cancel('Reloading wishlist');
    _cancelToken = CancelToken();
    if (forceRefresh || state.items.isEmpty) {
      emit(state.copyWith(status: WishlistStatus.loading, clearFailure: true));
    }

    final result = await _repository.fetchWishlist(
      cancelToken: _cancelToken,
      forceRefresh: forceRefresh,
    );
    if (isClosed) return;

    result.when(
      success: (items) => emit(
        state.copyWith(
          status: WishlistStatus.success,
          items: items,
          clearFailure: true,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(status: WishlistStatus.failure, failure: failure),
      ),
    );
  }

  void setFilter(WishlistFilter filter) {
    if (filter == state.activeFilter) return;
    emit(state.copyWith(activeFilter: filter));
  }

  void removeItem(String itemId) {
    final updated = state.items
        .where((item) => item.id != itemId)
        .toList(growable: false);
    emit(state.copyWith(items: updated));
    unawaited(
      _repository.removeItem(itemId).then((_) {
        _catalogSyncCubit?.notifyWishlistChanged();
      }),
    );
  }

  Future<bool> addSingleToCart(WishlistItem item) async {
    final result = await _repository.addItemToCart(item);
    if (isClosed) return false;

    final ok = result.when<bool>(
      success: (totalUnits) {
        _cartBadgeCubit.setCount(totalUnits);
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

  int moveAllToCart() {
    final count = state.items.length;
    if (count == 0) return 0;
    _cartBadgeCubit.increment(count);
    emit(state.copyWith(items: const <WishlistItem>[]));
    unawaited(
      _repository.moveAllToCart().then((_) {
        _catalogSyncCubit?.notifyAllChanged();
      }),
    );
    return count;
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('WishlistCubit disposed');
    return super.close();
  }
}
