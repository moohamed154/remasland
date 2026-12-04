import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/features/cart/domain/entities/cart_item.dart';

enum CartStatus { initial, loading, success, failure }

/// Immutable [Equatable] state for the Cart screen.
class CartState extends Equatable {
  const CartState({
    this.status = CartStatus.initial,
    this.items = const <CartItem>[],
    this.freeShippingThreshold = 477,
    this.failure,
  });

  final CartStatus status;
  final List<CartItem> items;
  final int freeShippingThreshold;
  final AppFailure? failure;

  int get subtotal => items.fold<int>(0, (sum, item) => sum + item.lineTotal);

  int get remainingForFreeShipping {
    final diff = freeShippingThreshold - subtotal;
    return diff > 0 ? diff : 0;
  }

  double get freeShippingProgress {
    if (freeShippingThreshold <= 0) return 1;
    return (subtotal / freeShippingThreshold).clamp(0.0, 1.0);
  }

  bool get hasFreeShipping => remainingForFreeShipping == 0 && items.isNotEmpty;

  CartState copyWith({
    CartStatus? status,
    List<CartItem>? items,
    int? freeShippingThreshold,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return CartState(
      status: status ?? this.status,
      items: items ?? this.items,
      freeShippingThreshold:
          freeShippingThreshold ?? this.freeShippingThreshold,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    items,
    freeShippingThreshold,
    failure,
  ];
}
