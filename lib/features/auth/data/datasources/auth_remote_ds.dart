import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/features/auth/data/models/auth_session_model.dart';

/// Remote datasource delegating auth HTTP calls to the unified [ApiClient].
abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> login({
    required String identifier,
    required String password,
    required bool rememberMe,
    CancelToken? cancelToken,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AuthSessionModel> login({
    required String identifier,
    required String password,
    required bool rememberMe,
    CancelToken? cancelToken,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: <String, dynamic>{
        'identifier': identifier,
        'password': password,
        'remember_me': rememberMe,
      },
      cancelToken: cancelToken,
    );
    return AuthSessionModel.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }
}
