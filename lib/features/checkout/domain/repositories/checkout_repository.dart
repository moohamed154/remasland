import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';

/// Pure Dart domain contract for Checkout & Order Confirmation operations.
abstract interface class CheckoutRepository {
  Future<Result<CheckoutSummary>> loadCheckoutSummary({
    Object? cancelToken,
    bool forceRefresh = false,
  });

  Future<Result<CouponDiscount>> validateCoupon({
    required String code,
    required int subtotal,
    Object? cancelToken,
  });

  Future<Result<CheckoutOrder>> placeOrder({
    required PaymentMethod paymentMethod,
    required String addressLabel,
    required String addressLine,
    required String recipientName,
    required String recipientPhone,
    String? couponCode,
    Object? cancelToken,
  });

  Future<Result<CheckoutOrder>> fetchOrderById(
    String orderId, {
    Object? cancelToken,
  });
}
