import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';

/// Renders the official Remas Land brand logo seamlessly in both Light & Dark modes.
///
/// The source asset (`289x288`) has generous outer padding around the `188x109`
/// calligraphy mark; cropping to the content box keeps [height] proportional to
/// the visible wordmark without wasted whitespace.
class RemasLandLogo extends StatelessWidget {
  const RemasLandLogo({super.key, this.height = 120});

  /// Visible height of the cropped brand wordmark.
  final double height;

  static const double _widthCropFactor = 0.72;
  static const double _heightCropFactor = 0.46;

  /// Maps pure white (`#FFFFFF`) -> `#000000` AMOLED bg and dark navy (`#132238`) -> `#F5F7FA`.
  static const List<double> _darkModeMatrix = <double>[
    -1.038,
    0,
    0,
    0,
    265,
    0,
    -1.118,
    0,
    0,
    285,
    0,
    0,
    -1.256,
    0,
    320,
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
        alignment: const Alignment(0, -0.06),
        widthFactor: _widthCropFactor,
        heightFactor: _heightCropFactor,
        child: Image.asset(
          AppAssets.logo,
          height: height / _heightCropFactor,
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
