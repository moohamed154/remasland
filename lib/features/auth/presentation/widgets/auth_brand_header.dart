import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_hero_tags.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/remas_land_logo.dart';

/// Shared top brand header (logo + dual divider dashes + title + subtitle)
/// keeping pixel-identical vertical alignment across Login, Register, and
/// Forgot Password screens.
class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    required this.title,
    required this.subtitle,
    this.logoHeight = 112,
    super.key,
  });

  final String title;
  final String subtitle;
  final double logoHeight;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: AppSpacing.xxl),
        Center(
          child: Hero(
            tag: AppHeroTags.brandLogo,
            child: RemasLandLogo(height: logoHeight),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _DividerDash(color: appColors.dividerDash),
              const SizedBox(width: AppSpacing.sm),
              _DividerDash(color: appColors.dividerDash),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            height: 1.33,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: appColors.textMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

class _DividerDash extends StatelessWidget {
  const _DividerDash({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 1.5,
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadius.pillBorder,
      ),
    );
  }
}
