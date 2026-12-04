import 'dart:async';
import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/remas_land_logo.dart';

/// Clean, choreographed Branded Splash Screen:
/// 1. Official Remas Land logo scales & fades into center stage
/// 2. Signature tagline ("متتنسيش" / "Unforgettable") glides up & settles
/// 3. Curved accent underline draws itself directionally (RTL/LTR)
/// 4. Slim progress bar fills smoothly before routing to Home or Login
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.splashDuration = const Duration(milliseconds: 3400),
    this.taglineDelay = const Duration(milliseconds: 650),
  });

  final Duration splashDuration;
  final Duration taglineDelay;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoLift;
  late final Animation<double> _taglineFade;
  late final Animation<double> _taglineSlide;
  late final Animation<double> _taglineSpacing;
  late final Animation<double> _underlineDraw;
  late final Animation<double> _footerFade;
  late final Animation<double> _progressFill;

  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    final animDuration = Duration(
      milliseconds: (widget.splashDuration.inMilliseconds * 0.85)
          .clamp(120, 2800)
          .round(),
    );

    _controller = AnimationController(vsync: this, duration: animDuration);

    // Stage 1 (0% -> 38%): Logo scale + fade + gentle lift
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.32, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.78, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.42, curve: Curves.easeOutBack),
      ),
    );
    _logoLift = Tween<double>(begin: 18, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.38, curve: Curves.easeOutCubic),
      ),
    );

    // Stage 2 (30% -> 62%): Tagline reveal + slide + letter-spacing settle
    _taglineFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.30, 0.58, curve: Curves.easeOut),
    );
    _taglineSlide = Tween<double>(begin: 22, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.30, 0.62, curve: Curves.easeOutCubic),
      ),
    );
    _taglineSpacing = Tween<double>(begin: 2.2, end: 0.45).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.30, 0.64, curve: Curves.easeOutCubic),
      ),
    );

    // Stage 3 (52% -> 84%): Directional curved underline draw-in
    _underlineDraw = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.52, 0.84, curve: Curves.easeInOutCubic),
    );

    // Stage 4 (45% -> 100%): Footer fade + sleek linear progress bar fill
    _footerFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 0.70, curve: Curves.easeOut),
    );
    _progressFill = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.10, 1, curve: Curves.easeInOutSine),
    );

    _controller.forward();
    _navigationTimer = Timer(widget.splashDuration, _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;
    final isAuthenticated = context.read<SessionCubit>().state.isAuthenticated;
    context.go(isAuthenticated ? AppRoutes.home : AppRoutes.login);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final isDark = context.isDarkMode;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: Stack(
        children: <Widget>[
          // Subtle top brand wave tying Splash seamlessly into Auth screens
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            height: 176,
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: Opacity(
                  opacity: isDark ? 0.55 : 0.85,
                  child: SvgPicture.asset(
                    isDark ? AppAssets.loginWaveDark : AppAssets.loginWaveLight,
                    fit: BoxFit.cover,
                    matchTextDirection: true,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: ResponsiveCenter(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final logoOpacity = reduceMotion ? 1.0 : _logoFade.value;
                  final logoScale = reduceMotion ? 1.0 : _logoScale.value;
                  final logoDy = reduceMotion ? 0.0 : _logoLift.value;
                  final tagOpacity = reduceMotion ? 1.0 : _taglineFade.value;
                  final tagDy = reduceMotion ? 0.0 : _taglineSlide.value;
                  final tagSpacing = reduceMotion
                      ? 0.45
                      : _taglineSpacing.value;
                  final lineFactor = reduceMotion ? 1.0 : _underlineDraw.value;
                  final footerOpacity = reduceMotion ? 1.0 : _footerFade.value;
                  final progress = reduceMotion ? 1.0 : _progressFill.value;

                  return Column(
                    children: <Widget>[
                      const Spacer(flex: 5),
                      // Centerpiece Logo over soft ambient glow (no hard circle)
                      Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          ExcludeSemantics(
                            child: Opacity(
                              opacity: logoOpacity * (isDark ? 0.45 : 0.65),
                              child: Container(
                                width: 220,
                                height: 130,
                                decoration: BoxDecoration(
                                  borderRadius: AppRadius.pillBorder,
                                  boxShadow: <BoxShadow>[
                                    BoxShadow(
                                      color: appColors.splashGlow,
                                      blurRadius: 68,
                                      spreadRadius: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Opacity(
                            opacity: logoOpacity.clamp(0, 1),
                            child: Transform.translate(
                              offset: Offset(0, logoDy),
                              child: Transform.scale(
                                scale: logoScale,
                                child: const RemasLandLogo(height: 156),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      // Animated Tagline + Self-Drawing Curved Accent Underline
                      Opacity(
                        opacity: tagOpacity.clamp(0, 1),
                        child: Transform.translate(
                          offset: Offset(0, tagDy),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                l10n.splashTagline,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: tagSpacing,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              ExcludeSemantics(
                                child: SizedBox(
                                  width: 116,
                                  height: 12,
                                  child: ClipRect(
                                    child: Align(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      widthFactor: clampDouble(
                                        lineFactor,
                                        0,
                                        1,
                                      ),
                                      child: SvgPicture.asset(
                                        isDark
                                            ? AppAssets.splashUnderlineDark
                                            : AppAssets.splashUnderlineLight,
                                        width: 116,
                                        height: 12,
                                        matchTextDirection: true,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(flex: 6),
                      // Minimal Slim Progress Bar + Loading Label
                      Opacity(
                        opacity: footerOpacity.clamp(0, 1),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            ClipRRect(
                              borderRadius: AppRadius.pillBorder,
                              child: Container(
                                width: 128,
                                height: 4,
                                color: appColors.spinnerTrack,
                                alignment: AlignmentDirectional.centerStart,
                                child: FractionallySizedBox(
                                  widthFactor: clampDouble(progress, 0.06, 1),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: appColors.spinnerActive,
                                      borderRadius: AppRadius.pillBorder,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm + 2),
                            Text(
                              l10n.commonLoading,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.55,
                                color: appColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 48),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
