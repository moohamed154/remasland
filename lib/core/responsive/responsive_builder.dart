import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/responsive/breakpoints.dart';

/// Renders adaptive layouts based on available constraints (Mobile/Tablet/Desktop).
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    required this.mobile,
    super.key,
    this.tablet,
    this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (AppBreakpoints.isDesktop(width)) {
          return (desktop ?? tablet ?? mobile)(context);
        }
        if (AppBreakpoints.isTablet(width)) {
          return (tablet ?? mobile)(context);
        }
        return mobile(context);
      },
    );
  }
}
