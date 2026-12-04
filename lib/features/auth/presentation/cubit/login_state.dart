import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';

enum LoginStatus { initial, loading, success, failure }

/// Immutable [Equatable] state for the Login flow.
class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.rememberMe = false,
    this.failure,
  });

  final LoginStatus status;
  final bool rememberMe;
  final AppFailure? failure;

  bool get isLoading => status == LoginStatus.loading;

  LoginState copyWith({
    LoginStatus? status,
    bool? rememberMe,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return LoginState(
      status: status ?? this.status,
      rememberMe: rememberMe ?? this.rememberMe,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, rememberMe, failure];
}
