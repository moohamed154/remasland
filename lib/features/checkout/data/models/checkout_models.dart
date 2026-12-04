import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';

abstract final class CheckoutModels {
  static CheckoutItem itemFromJson(Map<String, dynamic> json) {
    return CheckoutItem(
      id: (json['id'] ?? '').toString(),
      productKey: (json['product_key'] ?? 'fullCreamMilk').toString(),
      unitPrice: (json['unit_price'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      imageAsset: AppAssets.resolveKey(json['image_key'] as String?),
    );
  }

  static CouponDiscount couponFromJson(Map<String, dynamic> json) {
    return CouponDiscount(
      code: (json['code'] ?? '').toString(),
      discountAmount: (json['discount_amount'] as num?)?.toInt() ?? 0,
      percent: (json['percent'] as num?)?.toInt() ?? 0,
    );
  }

  static CheckoutOrder orderFromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const <dynamic>[];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(itemFromJson)
        .toList(growable: false);

    return CheckoutOrder(
      id: (json['id'] ?? '').toString(),
      paymentMethod: _parsePaymentMethod(json['payment_method'] as String?),
      paymentLabel: (json['payment_label'] ?? 'Mastercard •• 4242').toString(),
      isPaid: (json['payment_status'] ?? 'paid').toString() == 'paid',
      addressLabel: (json['address_label'] ?? 'Home').toString(),
      addressLine: (json['address_line'] ?? '').toString(),
      recipientName: (json['recipient_name'] ?? '').toString(),
      recipientPhone: (json['recipient_phone'] ?? '').toString(),
      couponCode: json['coupon_code'] as String?,
      subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toInt() ?? 0,
      deliveryFee: (json['delivery_fee'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      stage: _parseStage(json['status'] as String?),
      estimatedDelivery: (json['estimated_delivery'] ?? '45-60 min').toString(),
      items: items,
      createdAt: json['created_at'] as String?,
    );
  }

  static PaymentMethod _parsePaymentMethod(String? raw) {
    return switch (raw) {
      'wallet' => PaymentMethod.wallet,
      'cod' => PaymentMethod.cod,
      _ => PaymentMethod.card,
    };
  }

  static OrderStage _parseStage(String? raw) {
    return switch (raw) {
      'placed' => OrderStage.placed,
      'on_the_way' => OrderStage.onTheWay,
      'delivered' => OrderStage.delivered,
      _ => OrderStage.preparing,
    };
  }
}
