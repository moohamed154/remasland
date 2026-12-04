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

  /// Lightweight placeholders used ONLY while loading inside `AppSkeletonizer`.
  static const List<CheckoutItem> placeholders = <CheckoutItem>[
    CheckoutItem(
      id: 'placeholder_1',
      productKey: 'fullCreamMilk',
      unitPrice: 42,
      quantity: 2,
      imageAsset: 'assets/images/cat_fresh_milk.png',
    ),
    CheckoutItem(
      id: 'placeholder_2',
      productKey: 'naturalFeta',
      unitPrice: 68,
      quantity: 1,
      imageAsset: 'assets/images/prod_feta_cheese.png',
    ),
  ];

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

  /// Lightweight placeholder used ONLY while loading inside `AppSkeletonizer`.
  static const CheckoutOrder placeholder = CheckoutOrder(
    id: 'RL-84920',
    paymentMethod: PaymentMethod.card,
    paymentLabel: 'Mastercard •• 4242',
    isPaid: true,
    addressLabel: 'Home',
    addressLine: '5th Settlement, Al Narges, Villa 14, New Cairo',
    recipientName: 'Mohamed Ahmed',
    recipientPhone: '01012345678',
    subtotal: 392,
    discountAmount: 35,
    deliveryFee: 0,
    total: 357,
    stage: OrderStage.preparing,
    estimatedDelivery: '45-60 min',
    items: CheckoutItem.placeholders,
  );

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
