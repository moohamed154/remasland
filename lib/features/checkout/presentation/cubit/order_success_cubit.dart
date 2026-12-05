import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';
import 'package:remas_land/features/checkout/domain/repositories/checkout_repository.dart';

enum OrderSuccessStatus { initial, loading, success, failure }

class OrderSuccessState extends Equatable {
  const OrderSuccessState({
    this.status = OrderSuccessStatus.initial,
    this.order,
    this.failure,
  });

  final OrderSuccessStatus status;
  final CheckoutOrder? order;
  final AppFailure? failure;

  @override
  List<Object?> get props => <Object?>[status, order, failure];
}

class OrderSuccessCubit extends Cubit<OrderSuccessState> {
  OrderSuccessCubit(this._repository, {CheckoutOrder? initialOrder})
    : super(
        initialOrder != null
            ? OrderSuccessState(
                status: OrderSuccessStatus.success,
                order: initialOrder,
              )
            : const OrderSuccessState(),
      );

  final CheckoutRepository _repository;
  CancelToken? _cancelToken;

  Future<void> loadOrder(String orderId, {bool isRefresh = false}) async {
    _cancelToken?.cancel('Reloading order');
    _cancelToken = CancelToken();
    emit(
      OrderSuccessState(
        status: OrderSuccessStatus.loading,
        order: isRefresh ? state.order : null,
      ),
    );

    final result = await _repository.fetchOrderById(
      orderId,
      cancelToken: _cancelToken,
    );
    if (isClosed) return;

    result.when(
      success: (order) {
        emit(
          OrderSuccessState(status: OrderSuccessStatus.success, order: order),
        );
      },
      failure: (failure) {
        emit(
          OrderSuccessState(
            status: OrderSuccessStatus.failure,
            failure: failure,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('OrderSuccessCubit disposed');
    return super.close();
  }
}
