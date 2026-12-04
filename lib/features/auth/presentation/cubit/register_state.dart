import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';

enum RegisterStatus { initial, loading, success, failure }

class RegisterState extends Equatable {
  const RegisterState({
    this.status = RegisterStatus.initial,
    this.acceptedTerms = true,
    this.failure,
  });

  final RegisterStatus status;
  final bool acceptedTerms;
  final AppFailure? failure;

  bool get isLoading => status == RegisterStatus.loading;

  RegisterState copyWith({
    RegisterStatus? status,
    bool? acceptedTerms,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return RegisterState(
      status: status ?? this.status,
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, acceptedTerms, failure];
}
