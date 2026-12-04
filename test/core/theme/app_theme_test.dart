import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/theme/app_theme.dart';

void main() {
  group('AppTheme locale typography', () {
    test('uses PlusJakartaSans with Cairo fallback for English', () {
      final lightTheme = AppTheme.light(const Locale('en'));
      final darkTheme = AppTheme.dark(const Locale('en'));

      expect(
        lightTheme.textTheme.bodyMedium?.fontFamily,
        AppTheme.englishFontFamily,
      );
      expect(
        lightTheme.textTheme.bodyMedium?.fontFamilyFallback,
        contains(AppTheme.arabicFontFamily),
      );
      expect(
        darkTheme.textTheme.titleMedium?.fontFamily,
        AppTheme.englishFontFamily,
      );
    });

    test('uses Cairo with PlusJakartaSans fallback for Arabic', () {
      final lightTheme = AppTheme.light(const Locale('ar'));
      final darkTheme = AppTheme.dark(const Locale('ar'));

      expect(
        lightTheme.textTheme.bodyMedium?.fontFamily,
        AppTheme.arabicFontFamily,
      );
      expect(
        lightTheme.textTheme.bodyMedium?.fontFamilyFallback,
        contains(AppTheme.englishFontFamily),
      );
      expect(
        darkTheme.textTheme.titleMedium?.fontFamily,
        AppTheme.arabicFontFamily,
      );
    });
  });
}
