import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/features/checkout/data/models/checkout_models.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';

abstract interface class CheckoutRemoteDataSource {
  Future<CheckoutSummary> loadCheckoutSummary({
    CancelToken? cancelToken,
    bool forceRefresh = false,
  });

  Future<CouponDiscount> validateCoupon({
    required String code,
    required int subtotal,
    CancelToken? cancelToken,
  });

  Future<CheckoutOrder> placeOrder({
    required PaymentMethod paymentMethod,
    required String addressLabel,
    required String addressLine,
    required String recipientName,
    required String recipientPhone,
    String? couponCode,
    CancelToken? cancelToken,
  });

  Future<CheckoutOrder> fetchOrderById(
    String orderId, {
    CancelToken? cancelToken,
  });
}

class CheckoutRemoteDataSourceImpl implements CheckoutRemoteDataSource {
  const CheckoutRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<CheckoutSummary> loadCheckoutSummary({
    CancelToken? cancelToken,
    bool forceRefresh = false,
  }) async {
    final results = await Future.wait<Response<Map<String, dynamic>>>(
      <Future<Response<Map<String, dynamic>>>>[
        _apiClient.get<Map<String, dynamic>>(
          ApiEndpoints.cart,
          cancelToken: cancelToken,
          forceRefresh: forceRefresh,
        ),
        _apiClient.get<Map<String, dynamic>>(
          ApiEndpoints.userProfile,
          cancelToken: cancelToken,
          forceRefresh: forceRefresh,
        ),
      ],
    );

    final rawCart =
        results[0].data?['data'] as List<dynamic>? ?? const <dynamic>[];
    final items = rawCart
        .whereType<Map<String, dynamic>>()
        .map(CheckoutModels.itemFromJson)
        .toList(growable: false);

    final profile =
        results[1].data?['data'] as Map<String, dynamic>? ??
        const <String, dynamic>{};

    return CheckoutSummary(
      items: items,
      addressLabel: (profile['address_label'] ?? 'Home').toString(),
      addressLine:
          (profile['address_line'] ??
                  '5th Settlement, Al Narges, Villa 14, New Cairo')
              .toString(),
      recipientName: (profile['name'] ?? 'Mohamed Ahmed').toString(),
      recipientPhone: (profile['phone'] ?? '01012345678').toString(),
    );
  }

  @override
  Future<CouponDiscount> validateCoupon({
    required String code,
    required int subtotal,
    CancelToken? cancelToken,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.validateCoupon,
      data: <String, dynamic>{'code': code, 'subtotal': subtotal},
      cancelToken: cancelToken,
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    return CheckoutModels.couponFromJson(data);
  }

  @override
  Future<CheckoutOrder> placeOrder({
    required PaymentMethod paymentMethod,
    required String addressLabel,
    required String addressLine,
    required String recipientName,
    required String recipientPhone,
    String? couponCode,
    CancelToken? cancelToken,
  }) async {
    final methodString = switch (paymentMethod) {
      PaymentMethod.card => 'card',
      PaymentMethod.wallet => 'wallet',
      PaymentMethod.cod => 'cod',
    };
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.orders,
      data: <String, dynamic>{
        'payment_method': methodString,
        'address_label': addressLabel,
        'address_line': addressLine,
        'recipient_name': recipientName,
        'recipient_phone': recipientPhone,
        if (couponCode != null && couponCode.isNotEmpty)
          'coupon_code': couponCode,
      },
      cancelToken: cancelToken,
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    return CheckoutModels.orderFromJson(data);
  }

  @override
  Future<CheckoutOrder> fetchOrderById(
    String orderId, {
    CancelToken? cancelToken,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.orderById(orderId),
      cancelToken: cancelToken,
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    return CheckoutModels.orderFromJson(data);
  }
}
