import 'package:material_ui/material_ui.dart';

/// Raw brand color palette extracted directly from Remas Land Figma designs.
///
/// Import ONLY inside `lib/core/theme/`. UI widgets must read colors via
/// `context.colorScheme` or `context.appColors`.
abstract final class AppColors {
  // Light Mode Palette (Figma: 1:3115, 1:3163)
  static const Color navyPrimary = Color(0xFF132238);
  static const Color navyGradientEnd = Color(0xFF1E3A63);
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightInputFill = Color(0xFFF2F5FA);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightCheckboxBorder = Color(0xFFCBD5E1);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightTextMuted = Color(0xFF94A3B8);
  static const Color lightDividerDash = Color(0x4D132238);
  static const Color lightSplashCircleTop = Color(0xFFE0F2FE);
  static const Color lightSplashCircleBorder = Color(0xFFFFFFFF);
  static const Color lightSplashGlow = Color(0x99DBEAFE);
  static const Color lightSpinnerTrack = Color(0x80BFDBFE);
  static const Color lightSpinnerActive = Color(0xFF2563EB);
  static const Color lightButtonShadow = Color(0x330F172A);

  // Dark Mode Palette (Figma: 1:3067, 1:2433)
  static const Color darkBackground = Color(0xFF0C1421);
  static const Color darkSurface = Color(0xFF141C29);
  static const Color darkInputFill = Color(0xFF141C29);
  static const Color darkPrimary = Color(0xFF3B82F6);
  static const Color darkBorder = Color(0xFF2D3543);
  static const Color darkCheckboxBorder = Color(0xFF424754);
  static const Color darkTextPrimary = Color(0xFFF7F9FD);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF94A3B8);
  static const Color darkDividerDash = Color(0x4D94A3B8);
  static const Color darkSplashCircleTop = Color(0xFF132238);
  static const Color darkSplashCircleBorder = Color(0xFF1A2B45);
  static const Color darkSplashGlow = Color(0x404D8EFF);
  static const Color darkSpinnerTrack = Color(0x334D8EFF);
  static const Color darkSpinnerActive = Color(0xFF60A5FA);
  static const Color darkButtonShadow = Color(0x403B82F6);

  // Semantic Status Colors
  static const Color errorLight = Color(0xFFD32F2F);
  static const Color errorDark = Color(0xFFEF5350);
  static const Color successLight = Color(0xFF1E8E3E);
  static const Color successDark = Color(0xFF4CAF50);
  static const Color warningLight = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFF59E0B);
}
