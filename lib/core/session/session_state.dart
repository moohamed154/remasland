import 'package:equatable/equatable.dart';

enum SessionStatus { unknown, authenticated, unauthenticated, expired }

/// Shared authentication/session state readable across features via `core/session/`.
class SessionState extends Equatable {
  const SessionState({this.status = SessionStatus.unknown, this.userId});

  const SessionState.unknown() : this(status: SessionStatus.unknown);

  const SessionState.authenticated({String? userId})
    : this(status: SessionStatus.authenticated, userId: userId);

  const SessionState.unauthenticated()
    : this(status: SessionStatus.unauthenticated);

  const SessionState.expired() : this(status: SessionStatus.expired);

  final SessionStatus status;
  final String? userId;

  bool get isAuthenticated => status == SessionStatus.authenticated;

  @override
  List<Object?> get props => <Object?>[status, userId];
}
