/// Centralized API endpoint paths. Never scatter raw URL strings in features.
abstract final class ApiEndpoints {
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String profile = '/auth/me';

  /// Endpoints excluded from automatic 401 session-expiration interception.
  static const Set<String> authExcludedPaths = <String>{
    login,
    register,
    refreshToken,
  };
}
