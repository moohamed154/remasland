import 'package:material_ui/material_ui.dart';

/// Raw brand color palette extracted directly from Remas Land Figma designs.
///
/// Import ONLY inside `lib/core/theme/`. UI widgets must read colors via
/// `context.colorScheme` or `context.appColors`.
abstract final class AppColors {
  // Light Mode Palette (Figma: 1:3115, 1:3163, 1:799, 1:562)
  static const Color navyPrimary = Color(0xFF132238);
  static const Color navyGradientEnd = Color(0xFF1E3A63);
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightInputFill = Color(0xFFF2F5FA);
  static const Color lightTileSurface = Color(0xFFEDF5FC);
  static const Color lightTileSurfaceAlt = Color(0xFFF1F5F9);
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
  static const Color lightOfferPillBg = Color(0xFFFEE2E2);
  static const Color lightOfferPillText = Color(0xFFB91C1C);

  // Dark Mode Palette (True AMOLED Neutral Zinc + Brand Blue Accents)
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF111113);
  static const Color darkInputFill = Color(0xFF141416);
  static const Color darkTileSurface = Color(0xFF18181B);
  static const Color darkTileSurfaceAlt = Color(0xFF1F1F23);
  static const Color darkPrimary = Color(0xFF3B82F6);
  static const Color darkLinkAccent = Color(0xFFA4C9FF);
  static const Color darkBorder = Color(0xFF27272A);
  static const Color darkCheckboxBorder = Color(0xFF3F3F46);
  static const Color darkTextPrimary = Color(0xFFFAFAFA);
  static const Color darkTextSecondary = Color(0xFFA1A1AA);
  static const Color darkTextMuted = Color(0xFF71717A);
  static const Color darkDividerDash = Color(0x4D71717A);
  static const Color darkSplashCircleTop = Color(0xFF0E0E10);
  static const Color darkSplashCircleBorder = Color(0xFF27272A);
  static const Color darkSplashGlow = Color(0x404D8EFF);
  static const Color darkSpinnerTrack = Color(0x334D8EFF);
  static const Color darkSpinnerActive = Color(0xFF60A5FA);
  static const Color darkButtonShadow = Color(0x403B82F6);
  static const Color darkOfferPillBg = Color(0xFF93000A);
  static const Color darkOfferPillText = Color(0xFFFFDAD6);

  // Shared Brand Banners & Active Navigation Bubble (Figma: 1:803, 1:919, 1:1109)
  static const Color bannerStart = Color(0xFF132238);
  static const Color bannerEnd = Color(0xFF1E3A5F);
  static const Color bannerDeliveryEnd = Color(0xFF204971);
  static const Color bannerBadgeBg = Color(0x3338BDF8);
  static const Color bannerBadgeText = Color(0xFF8BE3FF);
  static const Color bannerSubtitle = Color(0xE6BAE6FD);
  static const Color navFabStart = Color(0xFF1769D2);
  static const Color navFabEnd = Color(0xFF104BA6);
  static const Color navFabGlow = Color(0x731769D2);
  static const Color navFabRing = Color(0x8038BDF8);
  static const Color whiteOnBanner = Color(0xFFFFFFFF);
  static const Color textOnWhitePill = Color(0xFF0F172A);

  // Product Badges & Semantic Status
  static const Color badgeFresh = Color(0xFF0EA5E9);
  static const Color badgeDiscount = Color(0xFFEF4444);
  static const Color badgeBaladi = Color(0xFFF59E0B);
  static const Color errorLight = Color(0xFFD32F2F);
  static const Color errorDark = Color(0xFFEF5350);
  static const Color successLight = Color(0xFF1E8E3E);
  static const Color successDark = Color(0xFF4CAF50);
  static const Color warningLight = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFF59E0B);
}
