import 'package:dio/dio.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/features/checkout/data/datasources/checkout_remote_ds.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';
import 'package:remas_land/features/checkout/domain/repositories/checkout_repository.dart';

class CheckoutRepositoryImpl implements CheckoutRepository {
  const CheckoutRepositoryImpl(this._remoteDataSource);

  final CheckoutRemoteDataSource _remoteDataSource;

  CancelToken? _asToken(Object? token) => token is CancelToken ? token : null;

  @override
  Future<Result<CheckoutSummary>> loadCheckoutSummary({
    Object? cancelToken,
    bool forceRefresh = false,
  }) {
    return safeApiCall(
      () => _remoteDataSource.loadCheckoutSummary(
        cancelToken: _asToken(cancelToken),
        forceRefresh: forceRefresh,
      ),
    );
  }

  @override
  Future<Result<CouponDiscount>> validateCoupon({
    required String code,
    required int subtotal,
    Object? cancelToken,
  }) {
    return safeApiCall(
      () => _remoteDataSource.validateCoupon(
        code: code,
        subtotal: subtotal,
        cancelToken: _asToken(cancelToken),
      ),
    );
  }

  @override
  Future<Result<CheckoutOrder>> placeOrder({
    required PaymentMethod paymentMethod,
    required String addressLabel,
    required String addressLine,
    required String recipientName,
    required String recipientPhone,
    String? couponCode,
    Object? cancelToken,
  }) {
    return safeApiCall(
      () => _remoteDataSource.placeOrder(
        paymentMethod: paymentMethod,
        addressLabel: addressLabel,
        addressLine: addressLine,
        recipientName: recipientName,
        recipientPhone: recipientPhone,
        couponCode: couponCode,
        cancelToken: _asToken(cancelToken),
      ),
    );
  }

  @override
  Future<Result<CheckoutOrder>> fetchOrderById(
    String orderId, {
    Object? cancelToken,
  }) {
    return safeApiCall(
      () => _remoteDataSource.fetchOrderById(
        orderId,
        cancelToken: _asToken(cancelToken),
      ),
    );
  }
}
