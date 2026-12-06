import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';
import 'package:remas_land/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:remas_land/features/checkout/presentation/cubit/payment_state.dart';

class PaymentCubit extends Cubit<PaymentState> {
  PaymentCubit({
    required this._repository,
    required this._cartBadgeCubit,
    this._catalogSyncCubit,
  }) : super(const PaymentState());

  final CheckoutRepository _repository;
  final CartBadgeCubit _cartBadgeCubit;
  final CatalogSyncCubit? _catalogSyncCubit;
  CancelToken? _cancelToken;

  Future<void> loadCheckout({bool forceRefresh = false}) async {
    _cancelToken?.cancel('Reloading checkout');
    _cancelToken = CancelToken();
    emit(state.copyWith(status: PaymentStatus.loading, clearFailure: true));

    final result = await _repository.loadCheckoutSummary(
      cancelToken: _cancelToken,
      forceRefresh: forceRefresh,
    );
    if (isClosed) return;

    result.when(
      success: (summary) {
        emit(
          state.copyWith(
            status: PaymentStatus.ready,
            items: summary.items,
            addressLabel: summary.addressLabel,
            addressLine: summary.addressLine,
            recipientName: summary.recipientName,
            recipientPhone: summary.recipientPhone,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(state.copyWith(status: PaymentStatus.failure, failure: failure));
      },
    );
  }

  void selectPaymentMethod(PaymentMethod method) {
    emit(state.copyWith(paymentMethod: method));
  }

  void updateAddress({required String label, required String line}) {
    emit(
      state.copyWith(
        addressLabel: label.trim().isEmpty ? state.addressLabel : label.trim(),
        addressLine: line.trim().isEmpty ? state.addressLine : line.trim(),
      ),
    );
  }

  Future<void> applyCoupon(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty || state.isValidatingCoupon) return;

    emit(state.copyWith(isValidatingCoupon: true, clearCouponFailure: true));

    final result = await _repository.validateCoupon(
      code: trimmed,
      subtotal: state.subtotal,
      cancelToken: _cancelToken,
    );
    if (isClosed) return;

    result.when(
      success: (coupon) {
        emit(
          state.copyWith(
            isValidatingCoupon: false,
            appliedCoupon: coupon,
            clearCouponFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            isValidatingCoupon: false,
            clearCoupon: true,
            couponFailure: failure,
          ),
        );
      },
    );
  }

  Future<void> submitOrder() async {
    if (state.isSubmitting || state.items.isEmpty) return;

    emit(state.copyWith(status: PaymentStatus.submitting, clearFailure: true));

    final result = await _repository.placeOrder(
      paymentMethod: state.paymentMethod,
      addressLabel: state.addressLabel,
      addressLine: state.addressLine,
      recipientName: state.recipientName,
      recipientPhone: state.recipientPhone,
      couponCode: state.appliedCoupon?.code,
      cancelToken: _cancelToken,
    );
    if (isClosed) return;

    result.when(
      success: (order) {
        _cartBadgeCubit.setCount(0);
        _catalogSyncCubit?.notifyAllChanged();
        emit(
          state.copyWith(
            status: PaymentStatus.success,
            placedOrder: order,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(state.copyWith(status: PaymentStatus.ready, failure: failure));
      },
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('PaymentCubit disposed');
    return super.close();
  }
}
