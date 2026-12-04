import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/errors/failure_l10n.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Unified, theme-aware error state widget used across EVERY feature screen.
///
/// Maps each [AppFailure] subtype to a consistent icon, title, localized message,
/// and accessible `Retry` CTA without duplicating error UI across screens.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    this.failure,
    this.onRetry,
    this.compact = false,
    super.key,
  });

  final AppFailure? failure;
  final VoidCallback? onRetry;
  final bool compact;

  (IconData, String) _resolveVisual(AppLocalizations l10n) {
    return switch (failure) {
      NetworkFailure() => (Icons.wifi_off_rounded, l10n.errorTitleNetwork),
      TimeoutFailure() => (Icons.timer_off_outlined, l10n.errorTitleTimeout),
      UnauthorizedFailure() => (
        Icons.lock_outline_rounded,
        l10n.errorTitleUnauthorized,
      ),
      ServerFailure() => (Icons.cloud_off_rounded, l10n.errorTitleServer),
      NotFoundFailure() => (Icons.search_off_rounded, l10n.errorTitleNotFound),
      RateLimitFailure() => (
        Icons.hourglass_empty_rounded,
        l10n.errorTitleRateLimit,
      ),
      _ => (Icons.error_outline_rounded, l10n.errorTitleGeneral),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final (icon, title) = _resolveVisual(l10n);
    final message = failure?.toLocalizedMessage(l10n) ?? l10n.errorUnknown;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Container(
            padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xl),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: AppRadius.lgBorder,
              border: Border.all(color: appColors.cardBorder),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: compact ? 52 : 64,
                  height: compact ? 52 : 64,
                  decoration: BoxDecoration(
                    color: appColors.offerPillBg.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    icon,
                    size: compact ? 26 : 32,
                    color: colorScheme.error,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: compact ? 15.5 : 17,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs + 2),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: appColors.textSecondary,
                  ),
                ),
                if (onRetry != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(l10n.commonRetry),
                      style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: appColors.onBanner,
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.mdBorder,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
