import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';

/// Fast Chilled Delivery promo banner matching Figma `1:919`.
class HomeDeliveryBanner extends StatelessWidget {
  const HomeDeliveryBanner({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;

    return Semantics(
      button: true,
      label: l10n.homeDeliveryTitle,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgBorder,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.lg,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadius.lgBorder,
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: <Color>[
                  appColors.bannerStart,
                  appColors.bannerDeliveryEnd,
                ],
              ),
              border: context.isDarkMode
                  ? Border.all(color: appColors.cardBorder)
                  : null,
            ),
            child: Row(
              children: <Widget>[
                ExcludeSemantics(
                  child: SvgPicture.asset(
                    AppAssets.icDeliveryTruck,
                    width: 48,
                    height: 40,
                    matchTextDirection: true,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: appColors.bannerBadgeBg,
                          borderRadius: AppRadius.xsBorder,
                        ),
                        child: Text(
                          l10n.homeDeliveryBadge,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: appColors.bannerBadgeText,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.homeDeliveryTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: appColors.onBanner,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.homeDeliverySubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: appColors.bannerSubtitle,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: appColors.onBanner,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: appColors.onWhitePill,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
