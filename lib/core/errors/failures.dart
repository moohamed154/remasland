import 'package:equatable/equatable.dart';

/// Typed failure hierarchy shared across Data, Domain, and Presentation.
///
/// Domain & Data return [AppFailure] values instead of throwing raw exceptions.
/// Presentation translates them using `AppFailureL10n`.
sealed class AppFailure extends Equatable {
  const AppFailure({this.message});

  /// Optional backend-provided message (never relied upon exclusively for l10n).
  final String? message;

  @override
  List<Object?> get props => <Object?>[message];
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({super.message});
}

final class TimeoutFailure extends AppFailure {
  const TimeoutFailure({super.message});
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({super.message});
}

final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure({super.message});
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure({super.message});
}

final class RateLimitFailure extends AppFailure {
  const RateLimitFailure({super.message, this.retryAfterSeconds});

  final int? retryAfterSeconds;

  @override
  List<Object?> get props => <Object?>[message, retryAfterSeconds];
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure({
    super.message,
    this.fieldErrors = const <String, String>{},
  });

  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => <Object?>[message, fieldErrors];
}

final class ServerFailure extends AppFailure {
  const ServerFailure({super.message, this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => <Object?>[message, statusCode];
}

final class CacheFailure extends AppFailure {
  const CacheFailure({super.message});
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure({super.message});
}
