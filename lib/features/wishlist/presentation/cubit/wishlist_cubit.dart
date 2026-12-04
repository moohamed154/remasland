import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/features/wishlist/domain/entities/wishlist_item.dart';
import 'package:remas_land/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:remas_land/features/wishlist/presentation/cubit/wishlist_state.dart';

/// Manages Wishlist items, filters, and syncs mutations with the live API.
class WishlistCubit extends Cubit<WishlistState> {
  WishlistCubit({required this._repository, required this._cartBadgeCubit})
    : super(const WishlistState());

  final WishlistRepository _repository;
  final CartBadgeCubit _cartBadgeCubit;
  CancelToken? _cancelToken;

  Future<void> loadWishlist() async {
    if (state.status == WishlistStatus.loading) return;

    _cancelToken = CancelToken();
    emit(state.copyWith(status: WishlistStatus.loading, clearFailure: true));

    final result = await _repository.fetchWishlist(cancelToken: _cancelToken);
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
    unawaited(_repository.removeItem(itemId));
  }

  void addSingleToCart() {
    _cartBadgeCubit.increment();
  }

  int moveAllToCart() {
    final count = state.items.length;
    if (count == 0) return 0;
    _cartBadgeCubit.increment(count);
    emit(state.copyWith(items: const <WishlistItem>[]));
    unawaited(_repository.moveAllToCart());
    return count;
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('WishlistCubit disposed');
    return super.close();
  }
}
