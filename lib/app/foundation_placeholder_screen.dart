import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/localization/cubit/locale_cubit.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/theme/cubit/theme_cubit.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_button.dart';
import 'package:remas_land/core/widgets/remas_land_logo.dart';

/// Temporary Phase 1 foundation screen to verify Theme (Light/Dark) and
/// Localization (EN/AR + RTL) before real feature designs are plugged in.
class FoundationPlaceholderScreen extends StatelessWidget {
  const FoundationPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final platformBrightness = MediaQuery.platformBrightnessOf(context);

    return Scaffold(
      appBar: AppBar(title: const RemasLandLogo(height: 44)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: ResponsiveCenter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: AppSpacing.xxl),
                Icon(
                  Icons.verified_outlined,
                  size: 64,
                  color: context.colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.foundationReadyTitle,
                  textAlign: TextAlign.center,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: context.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.foundationReadySubtitle,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                AppButton(
                  label: l10n.toggleTheme,
                  trailingIcon: context.isDarkMode
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  onPressed: () {
                    unawaited(
                      context.read<ThemeCubit>().toggleLightDark(
                        platformBrightness,
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.toggleLanguage,
                  variant: AppButtonVariant.outlined,
                  trailingIcon: Icons.translate_outlined,
                  onPressed: () {
                    unawaited(context.read<LocaleCubit>().toggleLocale());
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
