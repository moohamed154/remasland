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

  Future<AuthSessionModel> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? birthDate,
    String? nationality,
    String? gender,
    CancelToken? cancelToken,
  });

  Future<String> requestPasswordReset({
    required String identifier,
    CancelToken? cancelToken,
  });

  Future<void> resetPassword({
    required String identifier,
    required String code,
    required String newPassword,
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

  @override
  Future<AuthSessionModel> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? birthDate,
    String? nationality,
    String? gender,
    CancelToken? cancelToken,
  }) async {
    final cleanPhone = phone?.trim();
    final cleanBirthDate = birthDate?.trim();
    final cleanNationality = nationality?.trim();
    final cleanGender = gender?.trim();
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.register,
      data: <String, dynamic>{
        'name': name,
        'email': email,
        if (cleanPhone != null && cleanPhone.isNotEmpty) 'phone': cleanPhone,
        if (cleanBirthDate != null && cleanBirthDate.isNotEmpty)
          'birth_date': cleanBirthDate,
        if (cleanNationality != null && cleanNationality.isNotEmpty)
          'nationality': cleanNationality,
        if (cleanGender != null && cleanGender.isNotEmpty)
          'gender': cleanGender,
        'password': password,
      },
      cancelToken: cancelToken,
    );
    return AuthSessionModel.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  @override
  Future<String> requestPasswordReset({
    required String identifier,
    CancelToken? cancelToken,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.forgotPassword,
      data: <String, dynamic>{'identifier': identifier},
      cancelToken: cancelToken,
    );
    final data = response.data?['data'] as Map<String, dynamic>?;
    return (data?['demo_code'] ?? '').toString();
  }

  @override
  Future<void> resetPassword({
    required String identifier,
    required String code,
    required String newPassword,
    CancelToken? cancelToken,
  }) async {
    await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.resetPassword,
      data: <String, dynamic>{
        'identifier': identifier,
        'code': code,
        'new_password': newPassword,
      },
      cancelToken: cancelToken,
    );
  }
}
