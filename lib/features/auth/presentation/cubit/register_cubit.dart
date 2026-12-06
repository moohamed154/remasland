import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/features/auth/domain/repositories/auth_repository.dart';
import 'package:remas_land/features/auth/presentation/cubit/register_state.dart';

/// Handles Sign Up state, duplicate submission lock, and session onboarding.
class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit({required this._authRepository, required this._sessionCubit})
    : super(const RegisterState());

  final AuthRepository _authRepository;
  final SessionCubit _sessionCubit;
  CancelToken? _cancelToken;

  void toggleAcceptedTerms() {
    emit(state.copyWith(acceptedTerms: !state.acceptedTerms));
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? birthDate,
    String? nationality,
    String? gender,
  }) async {
    if (state.isLoading) return;

    _cancelToken = CancelToken();
    emit(state.copyWith(status: RegisterStatus.loading, clearFailure: true));

    final result = await _authRepository.register(
      name: name.trim(),
      email: email.trim(),
      phone: phone?.trim(),
      birthDate: birthDate?.trim(),
      nationality: nationality?.trim(),
      gender: gender?.trim(),
      password: password,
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
          emit(
            state.copyWith(status: RegisterStatus.success, clearFailure: true),
          );
        }
      },
      failure: (failure) async {
        emit(state.copyWith(status: RegisterStatus.failure, failure: failure));
      },
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('RegisterCubit disposed');
    return super.close();
  }
}
