import 'package:remas_land/features/auth/domain/entities/auth_session.dart';

/// Data-layer DTO mapping backend login JSON payloads to [AuthSession].
class AuthSessionModel {
  const AuthSessionModel({
    required this.accessToken,
    this.refreshToken,
    this.userId,
    this.userName,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final user = data['user'] is Map<String, dynamic>
        ? data['user'] as Map<String, dynamic>
        : null;

    return AuthSessionModel(
      accessToken: (data['access_token'] ?? data['token'] ?? '') as String,
      refreshToken: data['refresh_token'] as String?,
      userId: user?['id']?.toString(),
      userName: user?['name'] as String?,
    );
  }

  final String accessToken;
  final String? refreshToken;
  final String? userId;
  final String? userName;

  AuthSession toEntity() => AuthSession(
    accessToken: accessToken,
    refreshToken: refreshToken,
    userId: userId,
    userName: userName,
  );
}
