/// Semantic spacing scale for layout rhythm across Remas Land.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double pagePadding = 24;

  /// Vertical clearance above the mobile bottom navigation bar so docked bars
  /// and floating SnackBars never collide with the protruding nav bubble (`-22px`
  /// offset + `2.5px` outer ring + breathing room).
  static const double bottomNavBubbleClearance = 36;
}
