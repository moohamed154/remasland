import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/theme/app_colors.dart';

/// Custom semantic colors beyond Material 3 [ColorScheme] matching Figma Light/Dark designs.
@immutable
class AppColorExtension extends ThemeExtension<AppColorExtension> {
  const AppColorExtension({
    required this.inputFill,
    required this.inputBorder,
    required this.checkboxBorder,
    required this.textSecondary,
    required this.textMuted,
    required this.gradientStart,
    required this.gradientEnd,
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
  final Color textSecondary;
  final Color textMuted;
  final Color gradientStart;
  final Color gradientEnd;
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
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    gradientStart: AppColors.navyPrimary,
    gradientEnd: AppColors.navyGradientEnd,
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
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    gradientStart: AppColors.darkPrimary,
    gradientEnd: AppColors.darkPrimary,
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
    Color? textSecondary,
    Color? textMuted,
    Color? gradientStart,
    Color? gradientEnd,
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
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      gradientStart: gradientStart ?? this.gradientStart,
      gradientEnd: gradientEnd ?? this.gradientEnd,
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
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      gradientStart: Color.lerp(gradientStart, other.gradientStart, t)!,
      gradientEnd: Color.lerp(gradientEnd, other.gradientEnd, t)!,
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
