import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Maps typed [AppFailure] instances to localized UI messages.
extension AppFailureL10n on AppFailure {
  String toLocalizedMessage(AppLocalizations l10n) {
    return switch (this) {
      NetworkFailure() => l10n.errorNetwork,
      TimeoutFailure() => l10n.errorTimeout,
      UnauthorizedFailure(:final message) =>
        (message != null && message.isNotEmpty)
            ? message
            : l10n.errorUnauthorized,
      ForbiddenFailure() => l10n.errorForbidden,
      NotFoundFailure() => l10n.errorNotFound,
      RateLimitFailure() => l10n.errorRateLimit,
      ValidationFailure(:final message) =>
        (message != null && message.isNotEmpty)
            ? message
            : l10n.errorValidation,
      ServerFailure() => l10n.errorServer,
      CacheFailure() => l10n.errorUnknown,
      UnknownFailure() => l10n.errorUnknown,
    };
  }
}
