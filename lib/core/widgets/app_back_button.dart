import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';

/// Unified, sleek rounded-squircle Back button used across all pushed screens.
///
/// Renders an accessible 48×48dp hit target around a crisp 40×40dp bordered
/// squircle with an RTL-aware `Icons.arrow_back_ios_new_rounded` chevron.
/// Set [elevated] to `true` when floating over imagery (e.g. product hero).
class AppBackButton extends StatelessWidget {
  const AppBackButton({
    required this.onPressed,
    this.elevated = false,
    super.key,
  });

  final VoidCallback onPressed;
  final bool elevated;

  void _handleTap() {
    unawaited(HapticFeedback.selectionClick());
    onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final tooltip = MaterialLocalizations.of(context).backButtonTooltip;
    final bgColor = elevated
        ? colorScheme.surface.withValues(alpha: 0.92)
        : appColors.tileSurface;

    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: AppRadius.mdBorder,
                border: Border.all(color: appColors.cardBorder),
                boxShadow: elevated
                    ? <BoxShadow>[
                        BoxShadow(
                          color: appColors.buttonShadow,
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: AppRadius.mdBorder,
                child: InkWell(
                  onTap: _handleTap,
                  borderRadius: AppRadius.mdBorder,
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
