import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/responsive/breakpoints.dart';
import 'package:remas_land/core/theme/app_color_extension.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Convenient typed getters on [BuildContext] for theme, l10n, RTL & breakpoints.
extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  AppColorExtension get appColors =>
      theme.extension<AppColorExtension>() ?? AppColorExtension.light;

  bool get isDarkMode => theme.brightness == Brightness.dark;
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isMobile => AppBreakpoints.isMobile(screenWidth);
  bool get isTablet => AppBreakpoints.isTablet(screenWidth);
  bool get isDesktop => AppBreakpoints.isDesktop(screenWidth);
}
