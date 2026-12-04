import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/features/product_details/domain/entities/product_detail.dart';

enum ProductDetailsStatus { initial, loading, success, failure }

class ProductDetailsState extends Equatable {
  const ProductDetailsState({
    this.status = ProductDetailsStatus.initial,
    this.product,
    this.quantity = 1,
    this.isAddingToCart = false,
    this.failure,
  });

  final ProductDetailsStatus status;
  final ProductDetail? product;
  final int quantity;
  final bool isAddingToCart;
  final AppFailure? failure;

  int get lineTotal => (product?.price ?? 0) * quantity;

  ProductDetailsState copyWith({
    ProductDetailsStatus? status,
    ProductDetail? product,
    int? quantity,
    bool? isAddingToCart,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return ProductDetailsState(
      status: status ?? this.status,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      isAddingToCart: isAddingToCart ?? this.isAddingToCart,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    product,
    quantity,
    isAddingToCart,
    failure,
  ];
}
