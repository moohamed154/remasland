import 'package:equatable/equatable.dart';

enum PaymentMethod { card, wallet, cod }

enum OrderStage { placed, preparing, onTheWay, delivered }

/// Lightweight item representation inside Checkout & Order Confirmation.
class CheckoutItem extends Equatable {
  const CheckoutItem({
    required this.id,
    required this.productKey,
    required this.unitPrice,
    required this.quantity,
    this.imageAsset,
  });

  final String id;
  final String productKey;
  final int unitPrice;
  final int quantity;
  final String? imageAsset;

  int get lineTotal => unitPrice * quantity;

  @override
  List<Object?> get props => <Object?>[
    id,
    productKey,
    unitPrice,
    quantity,
    imageAsset,
  ];
}

class CouponDiscount extends Equatable {
  const CouponDiscount({
    required this.code,
    required this.discountAmount,
    required this.percent,
  });

  final String code;
  final int discountAmount;
  final int percent;

  @override
  List<Object?> get props => <Object?>[code, discountAmount, percent];
}

class CheckoutSummary extends Equatable {
  const CheckoutSummary({
    required this.items,
    required this.addressLabel,
    required this.addressLine,
    required this.recipientName,
    required this.recipientPhone,
  });

  final List<CheckoutItem> items;
  final String addressLabel;
  final String addressLine;
  final String recipientName;
  final String recipientPhone;

  int get subtotal => items.fold<int>(0, (sum, item) => sum + item.lineTotal);

  int get totalUnits => items.fold<int>(0, (sum, item) => sum + item.quantity);

  @override
  List<Object?> get props => <Object?>[
    items,
    addressLabel,
    addressLine,
    recipientName,
    recipientPhone,
  ];
}

class CheckoutOrder extends Equatable {
  const CheckoutOrder({
    required this.id,
    required this.paymentMethod,
    required this.paymentLabel,
    required this.isPaid,
    required this.addressLabel,
    required this.addressLine,
    required this.recipientName,
    required this.recipientPhone,
    required this.subtotal,
    required this.discountAmount,
    required this.deliveryFee,
    required this.total,
    required this.stage,
    required this.estimatedDelivery,
    required this.items,
    this.couponCode,
    this.createdAt,
  });

  final String id;
  final PaymentMethod paymentMethod;
  final String paymentLabel;
  final bool isPaid;
  final String addressLabel;
  final String addressLine;
  final String recipientName;
  final String recipientPhone;
  final String? couponCode;
  final int subtotal;
  final int discountAmount;
  final int deliveryFee;
  final int total;
  final OrderStage stage;
  final String estimatedDelivery;
  final List<CheckoutItem> items;
  final String? createdAt;

  @override
  List<Object?> get props => <Object?>[
    id,
    paymentMethod,
    paymentLabel,
    isPaid,
    addressLabel,
    addressLine,
    recipientName,
    recipientPhone,
    couponCode,
    subtotal,
    discountAmount,
    deliveryFee,
    total,
    stage,
    estimatedDelivery,
    items,
    createdAt,
  ];
}
