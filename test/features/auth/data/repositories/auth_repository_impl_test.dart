import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/auth/data/datasources/auth_remote_ds.dart';
import 'package:remas_land/features/auth/data/models/auth_session_model.dart';
import 'package:remas_land/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:remas_land/features/auth/domain/entities/auth_session.dart';

class _MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource;

void main() {
  late _MockAuthRemoteDataSource remoteDataSource;
  late AuthRepositoryImpl repository;

  setUp(() {
    remoteDataSource = _MockAuthRemoteDataSource();
    repository = AuthRepositoryImpl(remoteDataSource);
  });

  group('AuthRepositoryImpl', () {
    test('returns Success<AuthSession> when datasource succeeds', () async {
      when(
        () => remoteDataSource.login(
          identifier: any(named: 'identifier'),
          password: any(named: 'password'),
          rememberMe: any(named: 'rememberMe'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => const AuthSessionModel(
          accessToken: 'abc',
          refreshToken: 'def',
          userId: '1',
        ),
      );

      final result = await repository.login(
        identifier: 'a@b.com',
        password: 'secret',
        rememberMe: true,
      );

      expect(result, isA<Success<AuthSession>>());
      expect((result as Success<AuthSession>).data.accessToken, 'abc');
    });

    test('maps DioException(401) to UnauthorizedFailure', () async {
      final requestOptions = RequestOptions(path: '/auth/login');
      when(
        () => remoteDataSource.login(
          identifier: any(named: 'identifier'),
          password: any(named: 'password'),
          rememberMe: any(named: 'rememberMe'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: requestOptions,
            statusCode: 401,
          ),
        ),
      );

      final result = await repository.login(
        identifier: 'a@b.com',
        password: 'wrong',
        rememberMe: false,
      );

      expect(result, isA<FailureResult<AuthSession>>());
      expect(
        (result as FailureResult<AuthSession>).failure,
        isA<UnauthorizedFailure>(),
      );
    });
  });
}
