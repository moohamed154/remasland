/// Standard width breakpoints for adaptive Flutter layouts.
abstract final class AppBreakpoints {
  static const double mobileMax = 600;
  static const double tabletMax = 1024;
  static const double formMaxWidth = 480;

  static bool isMobile(double width) => width < mobileMax;
  static bool isTablet(double width) => width >= mobileMax && width < tabletMax;
  static bool isDesktop(double width) => width >= tabletMax;
}
