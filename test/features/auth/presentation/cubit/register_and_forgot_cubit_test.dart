import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/features/auth/domain/entities/auth_session.dart';
import 'package:remas_land/features/auth/domain/repositories/auth_repository.dart';
import 'package:remas_land/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:remas_land/features/auth/presentation/cubit/register_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/register_state.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSessionCubit extends Mock implements SessionCubit;

void main() {
  late _MockAuthRepository authRepository;
  late _MockSessionCubit sessionCubit;

  setUp(() {
    authRepository = _MockAuthRepository();
    sessionCubit = _MockSessionCubit();
    when(
      () => sessionCubit.onAuthenticated(
        accessToken: any(named: 'accessToken'),
        refreshToken: any(named: 'refreshToken'),
        userId: any(named: 'userId'),
      ),
    ).thenAnswer((_) async {});
  });

  group('RegisterCubit', () {
    blocTest<RegisterCubit, RegisterState>(
      'toggles acceptedTerms flag',
      build: () => RegisterCubit(
        authRepository: authRepository,
        sessionCubit: sessionCubit,
      ),
      act: (cubit) => cubit
        ..toggleAcceptedTerms()
        ..toggleAcceptedTerms(),
      expect: () => const <RegisterState>[
        RegisterState(acceptedTerms: false),
        RegisterState(),
      ],
    );

    blocTest<RegisterCubit, RegisterState>(
      'emits [loading, success] and authenticates SessionCubit on valid signup',
      build: () {
        when(
          () => authRepository.register(
            name: any(named: 'name'),
            email: any(named: 'email'),
            phone: any(named: 'phone'),
            birthDate: any(named: 'birthDate'),
            nationality: any(named: 'nationality'),
            gender: any(named: 'gender'),
            password: any(named: 'password'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const Success<AuthSession>(
            AuthSession(
              accessToken: 'new_jwt_token',
              refreshToken: 'new_refresh_token',
              userId: '77',
            ),
          ),
        );
        return RegisterCubit(
          authRepository: authRepository,
          sessionCubit: sessionCubit,
        );
      },
      act: (cubit) => cubit.register(
        name: 'Ahmed Hassan',
        email: 'ahmed@remasland.com',
        phone: '01099887766',
        birthDate: '1999-05-10',
        nationality: 'Egyptian',
        gender: 'male',
        password: 'password123',
      ),
      expect: () => const <RegisterState>[
        RegisterState(status: RegisterStatus.loading),
        RegisterState(status: RegisterStatus.success),
      ],
      verify: (_) {
        verify(
          () => sessionCubit.onAuthenticated(
            accessToken: 'new_jwt_token',
            refreshToken: 'new_refresh_token',
            userId: '77',
          ),
        ).called(1);
      },
    );

    blocTest<RegisterCubit, RegisterState>(
      'emits [loading, failure] when registration fails',
      build: () {
        when(
          () => authRepository.register(
            name: any(named: 'name'),
            email: any(named: 'email'),
            phone: any(named: 'phone'),
            password: any(named: 'password'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const FailureResult<AuthSession>(
            ValidationFailure(message: 'Email already registered'),
          ),
        );
        return RegisterCubit(
          authRepository: authRepository,
          sessionCubit: sessionCubit,
        );
      },
      act: (cubit) => cubit.register(
        name: 'Ahmed',
        email: 'demo@remasland.com',
        password: 'password123',
      ),
      expect: () => const <RegisterState>[
        RegisterState(status: RegisterStatus.loading),
        RegisterState(
          status: RegisterStatus.failure,
          failure: ValidationFailure(message: 'Email already registered'),
        ),
      ],
    );
  });

  group('ForgotPasswordCubit', () {
    blocTest<ForgotPasswordCubit, ForgotPasswordState>(
      'runs 2-step requestCode -> resetPassword -> completed flow',
      build: () {
        when(
          () => authRepository.requestPasswordReset(
            identifier: any(named: 'identifier'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((_) async => const Success<String>('482910'));
        when(
          () => authRepository.resetPassword(
            identifier: any(named: 'identifier'),
            code: any(named: 'code'),
            newPassword: any(named: 'newPassword'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((_) async => const Success<void>(null));
        return ForgotPasswordCubit(authRepository);
      },
      act: (cubit) async {
        await cubit.requestCode('demo@remasland.com');
        await cubit.resetPassword(code: '482910', newPassword: 'newPassword99');
      },
      expect: () => const <ForgotPasswordState>[
        ForgotPasswordState(
          status: ForgotPasswordStatus.loading,
          identifier: 'demo@remasland.com',
        ),
        ForgotPasswordState(
          step: ForgotPasswordStep.verifyAndReset,
          status: ForgotPasswordStatus.ready,
          identifier: 'demo@remasland.com',
          demoCode: '482910',
        ),
        ForgotPasswordState(
          step: ForgotPasswordStep.verifyAndReset,
          status: ForgotPasswordStatus.loading,
          identifier: 'demo@remasland.com',
          demoCode: '482910',
        ),
        ForgotPasswordState(
          step: ForgotPasswordStep.completed,
          status: ForgotPasswordStatus.ready,
          identifier: 'demo@remasland.com',
          demoCode: '482910',
        ),
      ],
    );

    blocTest<ForgotPasswordCubit, ForgotPasswordState>(
      'emits failure when requestCode fails',
      build: () {
        when(
          () => authRepository.requestPasswordReset(
            identifier: any(named: 'identifier'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const FailureResult<String>(
            NotFoundFailure(message: 'No account found'),
          ),
        );
        return ForgotPasswordCubit(authRepository);
      },
      act: (cubit) => cubit.requestCode('missing@remasland.com'),
      expect: () => const <ForgotPasswordState>[
        ForgotPasswordState(
          status: ForgotPasswordStatus.loading,
          identifier: 'missing@remasland.com',
        ),
        ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          identifier: 'missing@remasland.com',
          failure: NotFoundFailure(message: 'No account found'),
        ),
      ],
    );
  });
}
