import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/features/auth/domain/entities/auth_session.dart';
import 'package:remas_land/features/auth/domain/repositories/auth_repository.dart';
import 'package:remas_land/features/auth/presentation/cubit/login_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/login_state.dart';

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

  group('LoginCubit', () {
    blocTest<LoginCubit, LoginState>(
      'toggles rememberMe flag',
      build: () => LoginCubit(
        authRepository: authRepository,
        sessionCubit: sessionCubit,
      ),
      act: (cubit) => cubit
        ..toggleRememberMe()
        ..toggleRememberMe(),
      expect: () => const <LoginState>[
        LoginState(rememberMe: true),
        LoginState(),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'emits [loading, success] and updates SessionCubit on valid login',
      build: () {
        when(
          () => authRepository.login(
            identifier: any(named: 'identifier'),
            password: any(named: 'password'),
            rememberMe: any(named: 'rememberMe'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const Success<AuthSession>(
            AuthSession(
              accessToken: 'jwt_token',
              refreshToken: 'refresh_token',
              userId: '42',
            ),
          ),
        );
        return LoginCubit(
          authRepository: authRepository,
          sessionCubit: sessionCubit,
        );
      },
      act: (cubit) => cubit.login(
        identifier: 'user@remasland.com',
        password: 'password123',
      ),
      expect: () => const <LoginState>[
        LoginState(status: LoginStatus.loading),
        LoginState(status: LoginStatus.success),
      ],
      verify: (_) {
        verify(
          () => sessionCubit.onAuthenticated(
            accessToken: 'jwt_token',
            refreshToken: 'refresh_token',
            userId: '42',
          ),
        ).called(1);
      },
    );

    blocTest<LoginCubit, LoginState>(
      'emits [loading, failure] on UnauthorizedFailure',
      build: () {
        when(
          () => authRepository.login(
            identifier: any(named: 'identifier'),
            password: any(named: 'password'),
            rememberMe: any(named: 'rememberMe'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const FailureResult<AuthSession>(
            UnauthorizedFailure(message: 'Invalid credentials'),
          ),
        );
        return LoginCubit(
          authRepository: authRepository,
          sessionCubit: sessionCubit,
        );
      },
      act: (cubit) =>
          cubit.login(identifier: 'user@remasland.com', password: 'wrong'),
      expect: () => const <LoginState>[
        LoginState(status: LoginStatus.loading),
        LoginState(
          status: LoginStatus.failure,
          failure: UnauthorizedFailure(message: 'Invalid credentials'),
        ),
      ],
    );
  });
}
