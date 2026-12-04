import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/features/auth/domain/repositories/auth_repository.dart';
import 'package:remas_land/features/auth/presentation/cubit/forgot_password_state.dart';

/// Handles 2-step Forgot Password flow: request OTP code -> reset password.
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._authRepository)
    : super(const ForgotPasswordState());

  final AuthRepository _authRepository;
  CancelToken? _cancelToken;

  Future<void> requestCode(String identifier) async {
    if (state.isLoading) return;
    final cleanIdentifier = identifier.trim();

    _cancelToken = CancelToken();
    emit(
      state.copyWith(
        status: ForgotPasswordStatus.loading,
        identifier: cleanIdentifier,
        clearFailure: true,
      ),
    );

    final result = await _authRepository.requestPasswordReset(
      identifier: cleanIdentifier,
      cancelToken: _cancelToken,
    );
    if (isClosed) return;

    result.when(
      success: (demoCode) {
        emit(
          state.copyWith(
            step: ForgotPasswordStep.verifyAndReset,
            status: ForgotPasswordStatus.ready,
            identifier: cleanIdentifier,
            demoCode: demoCode,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            status: ForgotPasswordStatus.failure,
            failure: failure,
          ),
        );
      },
    );
  }

  Future<void> resetPassword({
    required String code,
    required String newPassword,
  }) async {
    if (state.isLoading) return;

    _cancelToken = CancelToken();
    emit(
      state.copyWith(status: ForgotPasswordStatus.loading, clearFailure: true),
    );

    final result = await _authRepository.resetPassword(
      identifier: state.identifier,
      code: code.trim(),
      newPassword: newPassword,
      cancelToken: _cancelToken,
    );
    if (isClosed) return;

    result.when(
      success: (_) {
        emit(
          state.copyWith(
            step: ForgotPasswordStep.completed,
            status: ForgotPasswordStatus.ready,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            status: ForgotPasswordStatus.failure,
            failure: failure,
          ),
        );
      },
    );
  }

  void backToRequestStep() {
    emit(
      state.copyWith(
        step: ForgotPasswordStep.requestCode,
        status: ForgotPasswordStatus.initial,
        clearFailure: true,
      ),
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('ForgotPasswordCubit disposed');
    return super.close();
  }
}
