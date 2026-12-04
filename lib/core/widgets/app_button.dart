import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';

enum AppButtonVariant { primary, outlined }

/// Unified branded button with `>= 48dp` touch target, loading lock,
/// Figma gradient + shadow, and 500ms tap throttling.
class AppButton extends StatefulWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.trailingIcon,
    this.trailing,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.throttleDuration = const Duration(milliseconds: 500),
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final Widget? trailing;
  final bool isLoading;
  final AppButtonVariant variant;
  final Duration throttleDuration;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  DateTime? _lastTapTime;

  void _handleTap() {
    if (widget.isLoading || widget.onPressed == null) return;
    final now = DateTime.now();
    if (_lastTapTime != null &&
        now.difference(_lastTapTime!) < widget.throttleDuration) {
      return;
    }
    _lastTapTime = now;
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    if (widget.variant == AppButtonVariant.outlined) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: OutlinedButton(
          onPressed: isEnabled ? _handleTap : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: colorScheme.primary,
            side: BorderSide(color: appColors.cardBorder, width: 1.2),
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.lgBorder,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
          ),
          child: _buildContent(colorScheme.primary),
        ),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.lgBorder,
          gradient: isEnabled
              ? LinearGradient(
                  colors: <Color>[
                    appColors.gradientStart,
                    appColors.gradientEnd,
                  ],
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                )
              : null,
          color: isEnabled ? null : appColors.inputFill,
          boxShadow: isEnabled
              ? <BoxShadow>[
                  BoxShadow(
                    color: appColors.buttonShadow,
                    blurRadius: 15,
                    spreadRadius: -3,
                    offset: const Offset(0, 10),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isEnabled ? _handleTap : null,
            borderRadius: AppRadius.lgBorder,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Center(
                child: _buildContent(
                  isEnabled ? colorScheme.onSecondary : appColors.textMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(Color foregroundColor) {
    if (widget.isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Flexible(
          child: Text(
            widget.label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (widget.trailing != null) ...<Widget>[
          const SizedBox(width: AppSpacing.sm),
          widget.trailing!,
        ] else if (widget.trailingIcon != null) ...<Widget>[
          const SizedBox(width: AppSpacing.sm),
          Icon(widget.trailingIcon, color: foregroundColor, size: 18),
        ],
      ],
    );
  }
}
