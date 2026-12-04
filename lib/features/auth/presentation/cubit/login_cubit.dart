import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/features/auth/domain/repositories/auth_repository.dart';
import 'package:remas_land/features/auth/presentation/cubit/login_state.dart';

/// Handles Login screen state, duplicate submission locking, and request cancellation.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit({
    required AuthRepository authRepository,
    required SessionCubit sessionCubit,
  }) : _authRepository = authRepository,
       _sessionCubit = sessionCubit,
       super(const LoginState());

  final AuthRepository _authRepository;
  final SessionCubit _sessionCubit;
  CancelToken? _cancelToken;

  void toggleRememberMe() {
    emit(state.copyWith(rememberMe: !state.rememberMe));
  }

  Future<void> login({
    required String identifier,
    required String password,
  }) async {
    // Drop concurrent submissions while a login request is already active.
    if (state.isLoading) return;

    _cancelToken = CancelToken();
    emit(state.copyWith(status: LoginStatus.loading, clearFailure: true));

    final result = await _authRepository.login(
      identifier: identifier.trim(),
      password: password,
      rememberMe: state.rememberMe,
      cancelToken: _cancelToken,
    );

    if (isClosed) return;

    await result.when(
      success: (session) async {
        await _sessionCubit.onAuthenticated(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
          userId: session.userId,
        );
        if (!isClosed) {
          emit(state.copyWith(status: LoginStatus.success, clearFailure: true));
        }
      },
      failure: (failure) async {
        emit(state.copyWith(status: LoginStatus.failure, failure: failure));
      },
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('LoginCubit disposed');
    return super.close();
  }
}
