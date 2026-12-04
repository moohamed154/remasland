import 'package:equatable/equatable.dart';

/// Pure Dart domain entity representing an authenticated Remas Land session.
class AuthSession extends Equatable {
  const AuthSession({
    required this.accessToken,
    this.refreshToken,
    this.userId,
    this.userName,
  });

  final String accessToken;
  final String? refreshToken;
  final String? userId;
  final String? userName;

  @override
  List<Object?> get props => <Object?>[
    accessToken,
    refreshToken,
    userId,
    userName,
  ];
}
