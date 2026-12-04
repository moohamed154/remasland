import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';

/// Renders the official Remas Land brand logo seamlessly in both Light & Dark modes.
class RemasLandLogo extends StatelessWidget {
  const RemasLandLogo({super.key, this.height = 144});

  final double height;

  /// Maps pure white (`#FFFFFF`) -> `#0C1421` dark bg and dark navy (`#132238`) -> `#F7F9FD`.
  static const List<double> _darkModeMatrix = <double>[
    -0.996,
    0,
    0,
    0,
    266,
    0,
    -1.036,
    0,
    0,
    284,
    0,
    0,
    -1.106,
    0,
    315,
    0,
    0,
    0,
    1,
    0,
  ];

  @override
  Widget build(BuildContext context) {
    final image = ClipRect(
      child: Align(
        widthFactor: 0.92,
        heightFactor: 0.92,
        child: Image.asset(
          AppAssets.logo,
          height: height,
          fit: BoxFit.contain,
          semanticLabel: context.l10n.appName,
        ),
      ),
    );

    if (!context.isDarkMode) return image;

    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(_darkModeMatrix),
      child: image,
    );
  }
}
