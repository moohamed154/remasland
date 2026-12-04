import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';

/// Social auth icon button matching Figma `56x48` (`rounded-[16px]`) in Light & Dark modes.
class SocialLoginButton extends StatelessWidget {
  const SocialLoginButton({
    required this.assetPath,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
  });

  final String assetPath;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Semantics(
      button: true,
      label: semanticLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 56, minHeight: 48),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: AppRadius.lgBorder,
            border: Border.all(color: appColors.cardBorder),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: AppRadius.lgBorder,
              child: Center(
                child: SvgPicture.asset(assetPath, width: 20, height: 20),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
