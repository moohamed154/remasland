import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/theme/tokens/app_durations.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/remas_land_logo.dart';

/// Branded Splash Screen matching Figma `1:3115` (EN Light) & `1:3067` (AR Dark).
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.splashDuration = const Duration(milliseconds: 2200),
    this.taglineDelay = const Duration(milliseconds: 450),
  });

  final Duration splashDuration;
  final Duration taglineDelay;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showTagline = false;
  Timer? _taglineTimer;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _taglineTimer = Timer(widget.taglineDelay, () {
      if (mounted) setState(() => _showTagline = true);
    });
    _navigationTimer = Timer(widget.splashDuration, _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;
    final isAuthenticated = context.read<SessionCubit>().state.isAuthenticated;
    context.go(isAuthenticated ? AppRoutes.home : AppRoutes.login);
  }

  @override
  void dispose() {
    _taglineTimer?.cancel();
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final isDark = context.isDarkMode;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            children: <Widget>[
              const SizedBox(height: 40),
              // Radiant Brand Orb (192x192)
              ExcludeSemantics(
                child: RepaintBoundary(
                  child: Container(
                    width: 192,
                    height: 192,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          appColors.splashCircleTop,
                          context.theme.scaffoldBackgroundColor,
                        ],
                      ),
                      border: Border.all(
                        color: appColors.splashCircleBorder,
                        width: 4,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: appColors.splashGlow,
                          blurRadius: 36,
                          spreadRadius: 8,
                        ),
                        BoxShadow(
                          color: appColors.buttonShadow,
                          blurRadius: 24,
                          spreadRadius: -8,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const RemasLandLogo(height: 84),
                  ),
                ),
              ),
              const SizedBox(height: 60),
              // Brand Heading + Registered Mark
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.appName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 44,
                        height: 1.05,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.2,
                        color: colorScheme.onSurface,
                        shadows: isDark
                            ? <Shadow>[
                                Shadow(
                                  color: appColors.splashGlow,
                                  blurRadius: 18,
                                ),
                              ]
                            : null,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 2,
                        top: 4,
                      ),
                      child: Text(
                        '®',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Timed Tagline + Curved Accent Underline
              AnimatedOpacity(
                opacity: _showTagline ? 1 : 0,
                duration: AppDurations.slow,
                curve: AppDurations.defaultCurve,
                child: AnimatedSlide(
                  offset: _showTagline ? Offset.zero : const Offset(0, 0.25),
                  duration: AppDurations.slow,
                  curve: AppDurations.defaultCurve,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        l10n.splashTagline,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.45,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ExcludeSemantics(
                        child: SvgPicture.asset(
                          isDark
                              ? AppAssets.splashUnderlineDark
                              : AppAssets.splashUnderlineLight,
                          width: 96,
                          height: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              // Bottom Loading Indicator
              RepaintBoundary(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    backgroundColor: appColors.spinnerTrack,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      appColors.spinnerActive,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.commonLoading,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.65,
                  color: appColors.textSecondary,
                ),
              ),
              const SizedBox(height: 56),
            ],
          ),
        ),
      ),
    );
  }
}
