import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/errors/failure_l10n.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/breakpoints.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';

/// Unified transient SnackBar feedback helper for consistent error/success/info banners.
abstract final class AppFeedback {
  static void showFailure(BuildContext context, AppFailure failure) {
    showError(context, failure.toLocalizedMessage(context.l10n));
  }

  static void showError(BuildContext context, String message) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    _show(
      context,
      message: message,
      icon: Icons.error_outline_rounded,
      backgroundColor: colorScheme.error,
      foregroundColor: appColors.onBanner,
    );
  }

  static void showSuccess(BuildContext context, String message) {
    final appColors = context.appColors;
    _show(
      context,
      message: message,
      icon: Icons.check_circle_outline_rounded,
      backgroundColor: appColors.success,
      foregroundColor: appColors.onBanner,
    );
  }

  static void showInfo(BuildContext context, String message) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    _show(
      context,
      message: message,
      icon: Icons.info_outline_rounded,
      backgroundColor: colorScheme.primary,
      foregroundColor: appColors.onBanner,
    );
  }

  static void _show(
    BuildContext context, {
    required String message,
    required IconData icon,
    required Color backgroundColor,
    required Color foregroundColor,
  }) {
    final isMobile = AppBreakpoints.isMobile(MediaQuery.sizeOf(context).width);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            isMobile ? AppSpacing.bottomNavBubbleClearance : AppSpacing.lg,
          ),
          backgroundColor: backgroundColor,
          duration: const Duration(seconds: 3),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
          content: Row(
            children: <Widget>[
              Icon(icon, size: 19, color: foregroundColor),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: foregroundColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
