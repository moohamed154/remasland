import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/theme/app_colors.dart';

/// Custom semantic colors beyond Material 3 [ColorScheme] matching Figma Light/Dark designs.
@immutable
class AppColorExtension extends ThemeExtension<AppColorExtension> {
  const AppColorExtension({
    required this.inputFill,
    required this.inputBorder,
    required this.checkboxBorder,
    required this.tileSurface,
    required this.tileSurfaceAlt,
    required this.textSecondary,
    required this.textMuted,
    required this.linkAccent,
    required this.gradientStart,
    required this.gradientEnd,
    required this.bannerStart,
    required this.bannerEnd,
    required this.bannerDeliveryEnd,
    required this.bannerBadgeBg,
    required this.bannerBadgeText,
    required this.bannerSubtitle,
    required this.onBanner,
    required this.onWhitePill,
    required this.navFabStart,
    required this.navFabEnd,
    required this.navFabGlow,
    required this.navFabRing,
    required this.badgeFresh,
    required this.badgeDiscount,
    required this.badgeBaladi,
    required this.offerPillBg,
    required this.offerPillText,
    required this.buttonShadow,
    required this.cardBorder,
    required this.dividerDash,
    required this.splashCircleTop,
    required this.splashCircleBorder,
    required this.splashGlow,
    required this.spinnerTrack,
    required this.spinnerActive,
    required this.success,
    required this.warning,
  });

  final Color inputFill;
  final Color inputBorder;
  final Color checkboxBorder;
  final Color tileSurface;
  final Color tileSurfaceAlt;
  final Color textSecondary;
  final Color textMuted;
  final Color linkAccent;
  final Color gradientStart;
  final Color gradientEnd;
  final Color bannerStart;
  final Color bannerEnd;
  final Color bannerDeliveryEnd;
  final Color bannerBadgeBg;
  final Color bannerBadgeText;
  final Color bannerSubtitle;
  final Color onBanner;
  final Color onWhitePill;
  final Color navFabStart;
  final Color navFabEnd;
  final Color navFabGlow;
  final Color navFabRing;
  final Color badgeFresh;
  final Color badgeDiscount;
  final Color badgeBaladi;
  final Color offerPillBg;
  final Color offerPillText;
  final Color buttonShadow;
  final Color cardBorder;
  final Color dividerDash;
  final Color splashCircleTop;
  final Color splashCircleBorder;
  final Color splashGlow;
  final Color spinnerTrack;
  final Color spinnerActive;
  final Color success;
  final Color warning;

  static const AppColorExtension light = AppColorExtension(
    inputFill: AppColors.lightInputFill,
    inputBorder: Colors.transparent,
    checkboxBorder: AppColors.lightCheckboxBorder,
    tileSurface: AppColors.lightTileSurface,
    tileSurfaceAlt: AppColors.lightTileSurfaceAlt,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    linkAccent: AppColors.navyPrimary,
    gradientStart: AppColors.navyPrimary,
    gradientEnd: AppColors.navyGradientEnd,
    bannerStart: AppColors.bannerStart,
    bannerEnd: AppColors.bannerEnd,
    bannerDeliveryEnd: AppColors.bannerDeliveryEnd,
    bannerBadgeBg: AppColors.bannerBadgeBg,
    bannerBadgeText: AppColors.bannerBadgeText,
    bannerSubtitle: AppColors.bannerSubtitle,
    onBanner: AppColors.whiteOnBanner,
    onWhitePill: AppColors.textOnWhitePill,
    navFabStart: AppColors.navFabStart,
    navFabEnd: AppColors.navFabEnd,
    navFabGlow: AppColors.navFabGlow,
    navFabRing: AppColors.navFabRing,
    badgeFresh: AppColors.badgeFresh,
    badgeDiscount: AppColors.badgeDiscount,
    badgeBaladi: AppColors.badgeBaladi,
    offerPillBg: AppColors.lightOfferPillBg,
    offerPillText: AppColors.lightOfferPillText,
    buttonShadow: AppColors.lightButtonShadow,
    cardBorder: AppColors.lightBorder,
    dividerDash: AppColors.lightDividerDash,
    splashCircleTop: AppColors.lightSplashCircleTop,
    splashCircleBorder: AppColors.lightSplashCircleBorder,
    splashGlow: AppColors.lightSplashGlow,
    spinnerTrack: AppColors.lightSpinnerTrack,
    spinnerActive: AppColors.lightSpinnerActive,
    success: AppColors.successLight,
    warning: AppColors.warningLight,
  );

  static const AppColorExtension dark = AppColorExtension(
    inputFill: AppColors.darkInputFill,
    inputBorder: AppColors.darkBorder,
    checkboxBorder: AppColors.darkCheckboxBorder,
    tileSurface: AppColors.darkTileSurface,
    tileSurfaceAlt: AppColors.darkTileSurfaceAlt,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    linkAccent: AppColors.darkLinkAccent,
    gradientStart: AppColors.darkPrimary,
    gradientEnd: AppColors.darkPrimary,
    bannerStart: AppColors.bannerStart,
    bannerEnd: AppColors.bannerEnd,
    bannerDeliveryEnd: AppColors.bannerDeliveryEnd,
    bannerBadgeBg: AppColors.bannerBadgeBg,
    bannerBadgeText: AppColors.bannerBadgeText,
    bannerSubtitle: AppColors.bannerSubtitle,
    onBanner: AppColors.whiteOnBanner,
    onWhitePill: AppColors.textOnWhitePill,
    navFabStart: AppColors.navFabStart,
    navFabEnd: AppColors.navFabEnd,
    navFabGlow: AppColors.navFabGlow,
    navFabRing: AppColors.navFabRing,
    badgeFresh: AppColors.badgeFresh,
    badgeDiscount: AppColors.badgeDiscount,
    badgeBaladi: AppColors.badgeBaladi,
    offerPillBg: AppColors.darkOfferPillBg,
    offerPillText: AppColors.darkOfferPillText,
    buttonShadow: AppColors.darkButtonShadow,
    cardBorder: AppColors.darkBorder,
    dividerDash: AppColors.darkDividerDash,
    splashCircleTop: AppColors.darkSplashCircleTop,
    splashCircleBorder: AppColors.darkSplashCircleBorder,
    splashGlow: AppColors.darkSplashGlow,
    spinnerTrack: AppColors.darkSpinnerTrack,
    spinnerActive: AppColors.darkSpinnerActive,
    success: AppColors.successDark,
    warning: AppColors.warningDark,
  );

  @override
  AppColorExtension copyWith({
    Color? inputFill,
    Color? inputBorder,
    Color? checkboxBorder,
    Color? tileSurface,
    Color? tileSurfaceAlt,
    Color? textSecondary,
    Color? textMuted,
    Color? linkAccent,
    Color? gradientStart,
    Color? gradientEnd,
    Color? bannerStart,
    Color? bannerEnd,
    Color? bannerDeliveryEnd,
    Color? bannerBadgeBg,
    Color? bannerBadgeText,
    Color? bannerSubtitle,
    Color? onBanner,
    Color? onWhitePill,
    Color? navFabStart,
    Color? navFabEnd,
    Color? navFabGlow,
    Color? navFabRing,
    Color? badgeFresh,
    Color? badgeDiscount,
    Color? badgeBaladi,
    Color? offerPillBg,
    Color? offerPillText,
    Color? buttonShadow,
    Color? cardBorder,
    Color? dividerDash,
    Color? splashCircleTop,
    Color? splashCircleBorder,
    Color? splashGlow,
    Color? spinnerTrack,
    Color? spinnerActive,
    Color? success,
    Color? warning,
  }) {
    return AppColorExtension(
      inputFill: inputFill ?? this.inputFill,
      inputBorder: inputBorder ?? this.inputBorder,
      checkboxBorder: checkboxBorder ?? this.checkboxBorder,
      tileSurface: tileSurface ?? this.tileSurface,
      tileSurfaceAlt: tileSurfaceAlt ?? this.tileSurfaceAlt,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      linkAccent: linkAccent ?? this.linkAccent,
      gradientStart: gradientStart ?? this.gradientStart,
      gradientEnd: gradientEnd ?? this.gradientEnd,
      bannerStart: bannerStart ?? this.bannerStart,
      bannerEnd: bannerEnd ?? this.bannerEnd,
      bannerDeliveryEnd: bannerDeliveryEnd ?? this.bannerDeliveryEnd,
      bannerBadgeBg: bannerBadgeBg ?? this.bannerBadgeBg,
      bannerBadgeText: bannerBadgeText ?? this.bannerBadgeText,
      bannerSubtitle: bannerSubtitle ?? this.bannerSubtitle,
      onBanner: onBanner ?? this.onBanner,
      onWhitePill: onWhitePill ?? this.onWhitePill,
      navFabStart: navFabStart ?? this.navFabStart,
      navFabEnd: navFabEnd ?? this.navFabEnd,
      navFabGlow: navFabGlow ?? this.navFabGlow,
      navFabRing: navFabRing ?? this.navFabRing,
      badgeFresh: badgeFresh ?? this.badgeFresh,
      badgeDiscount: badgeDiscount ?? this.badgeDiscount,
      badgeBaladi: badgeBaladi ?? this.badgeBaladi,
      offerPillBg: offerPillBg ?? this.offerPillBg,
      offerPillText: offerPillText ?? this.offerPillText,
      buttonShadow: buttonShadow ?? this.buttonShadow,
      cardBorder: cardBorder ?? this.cardBorder,
      dividerDash: dividerDash ?? this.dividerDash,
      splashCircleTop: splashCircleTop ?? this.splashCircleTop,
      splashCircleBorder: splashCircleBorder ?? this.splashCircleBorder,
      splashGlow: splashGlow ?? this.splashGlow,
      spinnerTrack: spinnerTrack ?? this.spinnerTrack,
      spinnerActive: spinnerActive ?? this.spinnerActive,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  AppColorExtension lerp(covariant AppColorExtension? other, double t) {
    if (other == null) return this;
    return AppColorExtension(
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      checkboxBorder: Color.lerp(checkboxBorder, other.checkboxBorder, t)!,
      tileSurface: Color.lerp(tileSurface, other.tileSurface, t)!,
      tileSurfaceAlt: Color.lerp(tileSurfaceAlt, other.tileSurfaceAlt, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      linkAccent: Color.lerp(linkAccent, other.linkAccent, t)!,
      gradientStart: Color.lerp(gradientStart, other.gradientStart, t)!,
      gradientEnd: Color.lerp(gradientEnd, other.gradientEnd, t)!,
      bannerStart: Color.lerp(bannerStart, other.bannerStart, t)!,
      bannerEnd: Color.lerp(bannerEnd, other.bannerEnd, t)!,
      bannerDeliveryEnd: Color.lerp(
        bannerDeliveryEnd,
        other.bannerDeliveryEnd,
        t,
      )!,
      bannerBadgeBg: Color.lerp(bannerBadgeBg, other.bannerBadgeBg, t)!,
      bannerBadgeText: Color.lerp(bannerBadgeText, other.bannerBadgeText, t)!,
      bannerSubtitle: Color.lerp(bannerSubtitle, other.bannerSubtitle, t)!,
      onBanner: Color.lerp(onBanner, other.onBanner, t)!,
      onWhitePill: Color.lerp(onWhitePill, other.onWhitePill, t)!,
      navFabStart: Color.lerp(navFabStart, other.navFabStart, t)!,
      navFabEnd: Color.lerp(navFabEnd, other.navFabEnd, t)!,
      navFabGlow: Color.lerp(navFabGlow, other.navFabGlow, t)!,
      navFabRing: Color.lerp(navFabRing, other.navFabRing, t)!,
      badgeFresh: Color.lerp(badgeFresh, other.badgeFresh, t)!,
      badgeDiscount: Color.lerp(badgeDiscount, other.badgeDiscount, t)!,
      badgeBaladi: Color.lerp(badgeBaladi, other.badgeBaladi, t)!,
      offerPillBg: Color.lerp(offerPillBg, other.offerPillBg, t)!,
      offerPillText: Color.lerp(offerPillText, other.offerPillText, t)!,
      buttonShadow: Color.lerp(buttonShadow, other.buttonShadow, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      dividerDash: Color.lerp(dividerDash, other.dividerDash, t)!,
      splashCircleTop: Color.lerp(splashCircleTop, other.splashCircleTop, t)!,
      splashCircleBorder: Color.lerp(
        splashCircleBorder,
        other.splashCircleBorder,
        t,
      )!,
      splashGlow: Color.lerp(splashGlow, other.splashGlow, t)!,
      spinnerTrack: Color.lerp(spinnerTrack, other.spinnerTrack, t)!,
      spinnerActive: Color.lerp(spinnerActive, other.spinnerActive, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}
