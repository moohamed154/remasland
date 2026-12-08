import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/theme/app_color_extension.dart';
import 'package:remas_land/core/theme/app_colors.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';

/// Builds Material 3 Light and Dark [ThemeData] aligned with Remas Land Figma specs.
abstract final class AppTheme {
  static const String arabicFontFamily = 'Cairo';
  static const String englishFontFamily = 'PlusJakartaSans';

  static final Map<String, ThemeData> _lightCache = <String, ThemeData>{};
  static final Map<String, ThemeData> _darkCache = <String, ThemeData>{};

  static String _cacheKey(Locale locale) =>
      locale.languageCode == 'ar' ? 'ar' : 'en';

  static ThemeData light(Locale locale) {
    return _lightCache.putIfAbsent(_cacheKey(locale), () {
      const colorScheme = ColorScheme.light(
        primary: AppColors.navyPrimary,
        secondary: AppColors.navyGradientEnd,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.lightTileSurface,
        onSecondaryContainer: AppColors.navyPrimary,
        onSurface: AppColors.lightTextPrimary,
        error: AppColors.errorLight,
        outline: AppColors.lightBorder,
      );

      return _buildTheme(
        colorScheme: colorScheme,
        scaffoldBackgroundColor: AppColors.lightBackground,
        appColors: AppColorExtension.light,
        locale: locale,
      );
    });
  }

  static ThemeData dark(Locale locale) {
    return _darkCache.putIfAbsent(_cacheKey(locale), () {
      const colorScheme = ColorScheme.dark(
        primary: AppColors.darkPrimary,
        onPrimary: Colors.white,
        secondary: AppColors.darkPrimary,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.darkTileSurfaceAlt,
        onSecondaryContainer: AppColors.darkTextPrimary,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkTextPrimary,
        error: AppColors.errorDark,
        outline: AppColors.darkBorder,
      );

      return _buildTheme(
        colorScheme: colorScheme,
        scaffoldBackgroundColor: AppColors.darkBackground,
        appColors: AppColorExtension.dark,
        locale: locale,
      );
    });
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackgroundColor,
    required AppColorExtension appColors,
    required Locale locale,
  }) {
    final isArabic = locale.languageCode == 'ar';
    final fontFamily = isArabic ? arabicFontFamily : englishFontFamily;
    final fontFamilyFallback = <String>[
      if (isArabic) englishFontFamily else arabicFontFamily,
    ];
    final defaultBorderSide = appColors.inputBorder == Colors.transparent
        ? BorderSide.none
        : BorderSide(color: appColors.inputBorder);

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      extensions: <ThemeExtension<dynamic>>[appColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackgroundColor,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: appColors.inputFill,
        hintStyle: TextStyle(
          fontSize: 14,
          color: appColors.textMuted,
          fontWeight: FontWeight.w500,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md + 2,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: defaultBorderSide,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: defaultBorderSide,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: BorderSide(color: colorScheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgBorder,
          side: BorderSide(color: appColors.cardBorder),
        ),
      ),
    );
  }
}
