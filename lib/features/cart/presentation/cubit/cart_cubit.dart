import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/features/cart/domain/entities/cart_item.dart';
import 'package:remas_land/features/cart/domain/repositories/cart_repository.dart';
import 'package:remas_land/features/cart/presentation/cubit/cart_state.dart';

/// Manages Cart items with optimistic updates backed by the live Cart API.
class CartCubit extends Cubit<CartState> {
  CartCubit({required this._repository, required this._cartBadgeCubit})
    : super(const CartState());

  final CartRepository _repository;
  final CartBadgeCubit _cartBadgeCubit;
  CancelToken? _cancelToken;

  Future<void> loadCart({bool forceRefresh = false}) async {
    if (!forceRefresh && state.status == CartStatus.loading) return;

    _cancelToken?.cancel('Reloading cart');
    _cancelToken = CancelToken();
    emit(state.copyWith(status: CartStatus.loading, clearFailure: true));

    final result = await _repository.fetchCartItems(
      cancelToken: _cancelToken,
      forceRefresh: forceRefresh,
    );
    if (isClosed) return;

    result.when(
      success: (items) {
        _cartBadgeCubit.setCount(items.length);
        emit(
          state.copyWith(
            status: CartStatus.success,
            items: items,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) =>
          emit(state.copyWith(status: CartStatus.failure, failure: failure)),
    );
  }

  void incrementQuantity(String itemId) {
    int? nextQty;
    final updated = state.items
        .map((item) {
          if (item.id == itemId) {
            nextQty = item.quantity + 1;
            return item.copyWith(quantity: nextQty);
          }
          return item;
        })
        .toList(growable: false);

    emit(state.copyWith(items: updated));
    if (nextQty != null) {
      unawaited(_repository.updateQuantity(itemId: itemId, quantity: nextQty!));
    }
  }

  void decrementQuantity(String itemId) {
    int? nextQty;
    final updated = <CartItem>[];
    for (final item in state.items) {
      if (item.id == itemId) {
        nextQty = item.quantity - 1;
        if (nextQty > 0) {
          updated.add(item.copyWith(quantity: nextQty));
        }
      } else {
        updated.add(item);
      }
    }
    _cartBadgeCubit.setCount(updated.length);
    emit(state.copyWith(items: List<CartItem>.unmodifiable(updated)));

    if (nextQty != null) {
      unawaited(_repository.updateQuantity(itemId: itemId, quantity: nextQty));
    }
  }

  void removeItem(String itemId) {
    final updated = state.items
        .where((item) => item.id != itemId)
        .toList(growable: false);
    _cartBadgeCubit.setCount(updated.length);
    emit(state.copyWith(items: updated));
    unawaited(_repository.removeItem(itemId));
  }

  void clearCart() {
    _cartBadgeCubit.setCount(0);
    emit(state.copyWith(items: const <CartItem>[]));
    unawaited(_repository.clearCart());
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('CartCubit disposed');
    return super.close();
  }
}
