import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/storage/secure_storage.dart';

/// Phase 1 Auth interceptor:
/// 1. Attaches Bearer token from [SecureStorage].
/// 2. On HTTP 401 (outside login/register/refresh), immediately wipes tokens and
///    triggers [SessionCubit.onSessionExpired] so GoRouter redirects to Login.
///
/// Upgraded in `[Phase 2]` to a `QueuedInterceptor` with single-flight token refresh.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._secureStorage, this._sessionCubit);

  final SecureStorage _secureStorage;
  final SessionCubit _sessionCubit;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;
    final isExcluded = ApiEndpoints.authExcludedPaths.any(path.endsWith);

    if (statusCode == 401 && !isExcluded) {
      await _sessionCubit.onSessionExpired();
    }

    handler.next(err);
  }
}
