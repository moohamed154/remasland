import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_durations.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';

/// Gamified Free Shipping progress card matching Figma `1:1430` & `1:2244`.
class FreeShippingBanner extends StatelessWidget {
  const FreeShippingBanner({
    required this.remainingAmount,
    required this.progress,
    required this.isUnlocked,
    super.key,
  });

  final int remainingAmount;
  final double progress;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdBorder,
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: <Color>[appColors.bannerStart, appColors.bannerEnd],
        ),
        border: context.isDarkMode
            ? Border.all(color: appColors.cardBorder)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SvgPicture.asset(
                      AppAssets.icDeliveryTruck,
                      width: 22,
                      height: 20,
                      matchTextDirection: true,
                      colorFilter: ColorFilter.mode(
                        appColors.bannerBadgeText,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        isUnlocked
                            ? l10n.cartFreeShippingQualified
                            : l10n.cartFreeShippingAlmost,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: appColors.onBanner,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isUnlocked) ...<Widget>[
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: appColors.bannerBadgeBg,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: Text(
                    l10n.cartAddMoreForFree(remainingAmount),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: appColors.bannerBadgeText,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: AppRadius.pillBorder,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: progress),
              duration: AppDurations.normal,
              curve: AppDurations.defaultCurve,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: appColors.bannerBadgeBg,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isUnlocked ? appColors.success : appColors.bannerBadgeText,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isUnlocked
                ? l10n.cartFreeShippingUnlockedHint
                : l10n.cartFreeShippingHint,
            style: TextStyle(fontSize: 11, color: appColors.bannerSubtitle),
          ),
        ],
      ),
    );
  }
}
