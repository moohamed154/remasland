import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/features/cart/domain/entities/cart_item.dart';
import 'package:remas_land/features/cart/domain/repositories/cart_repository.dart';
import 'package:remas_land/features/cart/presentation/cubit/cart_state.dart';

/// Manages Cart items, quantities, clearing, and keeps [CartBadgeCubit] synced.
class CartCubit extends Cubit<CartState> {
  CartCubit({required this._repository, required this._cartBadgeCubit})
    : super(const CartState());

  final CartRepository _repository;
  final CartBadgeCubit _cartBadgeCubit;
  CancelToken? _cancelToken;

  Future<void> loadCart() async {
    if (state.status == CartStatus.loading) return;

    _cancelToken = CancelToken();
    emit(state.copyWith(status: CartStatus.loading, clearFailure: true));

    final result = await _repository.fetchCartItems(cancelToken: _cancelToken);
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
    final updated = state.items
        .map(
          (item) => item.id == itemId
              ? item.copyWith(quantity: item.quantity + 1)
              : item,
        )
        .toList(growable: false);
    emit(state.copyWith(items: updated));
  }

  void decrementQuantity(String itemId) {
    final updated = <CartItem>[];
    for (final item in state.items) {
      if (item.id == itemId) {
        if (item.quantity > 1) {
          updated.add(item.copyWith(quantity: item.quantity - 1));
        }
      } else {
        updated.add(item);
      }
    }
    _cartBadgeCubit.setCount(updated.length);
    emit(state.copyWith(items: List<CartItem>.unmodifiable(updated)));
  }

  void removeItem(String itemId) {
    final updated = state.items
        .where((item) => item.id != itemId)
        .toList(growable: false);
    _cartBadgeCubit.setCount(updated.length);
    emit(state.copyWith(items: updated));
  }

  void clearCart() {
    _cartBadgeCubit.setCount(0);
    emit(state.copyWith(items: const <CartItem>[]));
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('CartCubit disposed');
    return super.close();
  }
}
