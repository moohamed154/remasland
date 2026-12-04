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
        cancelToken: cancelToken is CancelToken ? cancelToken : null,
      );
      return model.toEntity();
    });
  }
}
