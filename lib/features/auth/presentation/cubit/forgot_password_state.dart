import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';

enum ForgotPasswordStep { requestCode, verifyAndReset, completed }

enum ForgotPasswordStatus { initial, loading, ready, failure }

class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.step = ForgotPasswordStep.requestCode,
    this.status = ForgotPasswordStatus.initial,
    this.identifier = '',
    this.demoCode,
    this.failure,
  });

  final ForgotPasswordStep step;
  final ForgotPasswordStatus status;
  final String identifier;
  final String? demoCode;
  final AppFailure? failure;

  bool get isLoading => status == ForgotPasswordStatus.loading;

  ForgotPasswordState copyWith({
    ForgotPasswordStep? step,
    ForgotPasswordStatus? status,
    String? identifier,
    String? demoCode,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return ForgotPasswordState(
      step: step ?? this.step,
      status: status ?? this.status,
      identifier: identifier ?? this.identifier,
      demoCode: demoCode ?? this.demoCode,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    step,
    status,
    identifier,
    demoCode,
    failure,
  ];
}
