import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/auth/domain/entities/auth_session.dart';

/// Domain contract for authentication operations. Pure Dart — zero UI/Dio imports.
abstract interface class AuthRepository {
  Future<Result<AuthSession>> login({
    required String identifier,
    required String password,
    required bool rememberMe,
    Object? cancelToken,
  });
}
