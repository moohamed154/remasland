import 'package:dio/dio.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/features/auth/data/datasources/auth_remote_ds.dart';
import 'package:remas_land/features/auth/domain/entities/auth_session.dart';
import 'package:remas_land/features/auth/domain/repositories/auth_repository.dart';

/// Concrete [AuthRepository] wrapping datasource calls in `safeApiCall`.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  CancelToken? _asToken(Object? token) => token is CancelToken ? token : null;

  @override
  Future<Result<AuthSession>> login({
    required String identifier,
    required String password,
    required bool rememberMe,
    Object? cancelToken,
  }) {
    return safeApiCall<AuthSession>(() async {
      final model = await _remoteDataSource.login(
        identifier: identifier,
        password: password,
        rememberMe: rememberMe,
        cancelToken: _asToken(cancelToken),
      );
      return model.toEntity();
    });
  }

  @override
  Future<Result<AuthSession>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? birthDate,
    String? nationality,
    String? gender,
    Object? cancelToken,
  }) {
    return safeApiCall<AuthSession>(() async {
      final model = await _remoteDataSource.register(
        name: name,
        email: email,
        phone: phone,
        birthDate: birthDate,
        nationality: nationality,
        gender: gender,
        password: password,
        cancelToken: _asToken(cancelToken),
      );
      return model.toEntity();
    });
  }

  @override
  Future<Result<String>> requestPasswordReset({
    required String identifier,
    Object? cancelToken,
  }) {
    return safeApiCall<String>(
      () => _remoteDataSource.requestPasswordReset(
        identifier: identifier,
        cancelToken: _asToken(cancelToken),
      ),
    );
  }

  @override
  Future<Result<void>> resetPassword({
    required String identifier,
    required String code,
    required String newPassword,
    Object? cancelToken,
  }) {
    return safeApiCall<void>(
      () => _remoteDataSource.resetPassword(
        identifier: identifier,
        code: code,
        newPassword: newPassword,
        cancelToken: _asToken(cancelToken),
      ),
    );
  }
}
