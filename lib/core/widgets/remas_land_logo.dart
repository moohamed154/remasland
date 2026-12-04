import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';

/// Renders the official transparent Remas Land brand logo in Light & Dark modes.
///
/// The source PNG (`289x288`, transparent alpha) has generous outer padding
/// around the `188x109` calligraphy mark; cropping to the content box keeps
/// [height] proportional to the visible wordmark without wasted whitespace.
class RemasLandLogo extends StatelessWidget {
  const RemasLandLogo({super.key, this.height = 120, this.color});

  /// Visible height of the cropped brand wordmark.
  final double height;

  /// Optional tint color. Defaults to original brand navy in Light Mode and
  /// `colorScheme.onSurface` in Dark Mode.
  final Color? color;

  static const double _widthCropFactor = 0.72;
  static const double _heightCropFactor = 0.46;

  @override
  Widget build(BuildContext context) {
    final tint =
        color ?? (context.isDarkMode ? context.colorScheme.onSurface : null);

    return ClipRect(
      child: Align(
        alignment: const Alignment(0, -0.06),
        widthFactor: _widthCropFactor,
        heightFactor: _heightCropFactor,
        child: Image.asset(
          AppAssets.logo,
          height: height / _heightCropFactor,
          fit: BoxFit.contain,
          color: tint,
          colorBlendMode: tint != null ? BlendMode.srcIn : null,
          semanticLabel: context.l10n.appName,
        ),
      ),
    );
  }
}
