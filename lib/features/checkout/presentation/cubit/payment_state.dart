import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';

enum PaymentStatus { initial, loading, ready, submitting, success, failure }

class PaymentState extends Equatable {
  const PaymentState({
    this.status = PaymentStatus.initial,
    this.items = const <CheckoutItem>[],
    this.addressLabel = 'Home',
    this.addressLine = '',
    this.recipientName = '',
    this.recipientPhone = '',
    this.paymentMethod = PaymentMethod.card,
    this.appliedCoupon,
    this.isValidatingCoupon = false,
    this.couponFailure,
    this.placedOrder,
    this.failure,
  });

  static const int freeShippingThreshold = 250;
  static const int standardDeliveryFee = 25;

  final PaymentStatus status;
  final List<CheckoutItem> items;
  final String addressLabel;
  final String addressLine;
  final String recipientName;
  final String recipientPhone;
  final PaymentMethod paymentMethod;
  final CouponDiscount? appliedCoupon;
  final bool isValidatingCoupon;
  final AppFailure? couponFailure;
  final CheckoutOrder? placedOrder;
  final AppFailure? failure;

  int get subtotal => items.fold<int>(0, (sum, item) => sum + item.lineTotal);

  int get totalUnits => items.fold<int>(0, (sum, item) => sum + item.quantity);

  int get deliveryFee => subtotal >= freeShippingThreshold || subtotal == 0
      ? 0
      : standardDeliveryFee;

  int get discountAmount => appliedCoupon?.discountAmount ?? 0;

  int get grandTotal {
    final raw = subtotal + deliveryFee - discountAmount;
    return raw < 0 ? 0 : raw;
  }

  bool get isFreeDelivery => deliveryFee == 0 && subtotal > 0;
  bool get isSubmitting => status == PaymentStatus.submitting;

  PaymentState copyWith({
    PaymentStatus? status,
    List<CheckoutItem>? items,
    String? addressLabel,
    String? addressLine,
    String? recipientName,
    String? recipientPhone,
    PaymentMethod? paymentMethod,
    CouponDiscount? appliedCoupon,
    bool clearCoupon = false,
    bool? isValidatingCoupon,
    AppFailure? couponFailure,
    bool clearCouponFailure = false,
    CheckoutOrder? placedOrder,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return PaymentState(
      status: status ?? this.status,
      items: items ?? this.items,
      addressLabel: addressLabel ?? this.addressLabel,
      addressLine: addressLine ?? this.addressLine,
      recipientName: recipientName ?? this.recipientName,
      recipientPhone: recipientPhone ?? this.recipientPhone,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      appliedCoupon: clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
      isValidatingCoupon: isValidatingCoupon ?? this.isValidatingCoupon,
      couponFailure: clearCouponFailure
          ? null
          : (couponFailure ?? this.couponFailure),
      placedOrder: placedOrder ?? this.placedOrder,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    items,
    addressLabel,
    addressLine,
    recipientName,
    recipientPhone,
    paymentMethod,
    appliedCoupon,
    isValidatingCoupon,
    couponFailure,
    placedOrder,
    failure,
  ];
}
