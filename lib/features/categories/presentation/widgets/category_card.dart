import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Category showcase card matching Figma `1:562` (Light) & `1:2830` (Dark).
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    required this.category,
    required this.onTap,
    this.heroTag,
    super.key,
  });

  final DairyCategory category;
  final VoidCallback onTap;
  final String? heroTag;

  static String localizedTitle(DairyCategoryKey key, AppLocalizations l10n) {
    return switch (key) {
      DairyCategoryKey.freshMilk => l10n.catFreshMilkTitle,
      DairyCategoryKey.artisanCheese => l10n.catCheeseTitle,
      DairyCategoryKey.yogurtRayeb => l10n.catYogurtTitle,
      DairyCategoryKey.creamButter => l10n.catCreamButterTitle,
      DairyCategoryKey.juicesCocktails => l10n.catJuicesTitle,
      DairyCategoryKey.valueBoxes => l10n.catSavingsTitle,
    };
  }

  static String localizedSubtitle(DairyCategoryKey key, AppLocalizations l10n) {
    return switch (key) {
      DairyCategoryKey.freshMilk => l10n.catFreshMilkSub,
      DairyCategoryKey.artisanCheese => l10n.catCheeseSub,
      DairyCategoryKey.yogurtRayeb => l10n.catYogurtSub,
      DairyCategoryKey.creamButter => l10n.catCreamButterSub,
      DairyCategoryKey.juicesCocktails => l10n.catJuicesSub,
      DairyCategoryKey.valueBoxes => l10n.catSavingsSub,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    final title = localizedTitle(category.key, l10n);
    final subtitle = localizedSubtitle(category.key, l10n);
    final countText = category.isBundleOffer
        ? l10n.categoriesBundleCount(category.itemCount)
        : l10n.categoriesProductCount(category.itemCount);

    return Material(
      color: colorScheme.surface,
      borderRadius: AppRadius.lgBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgBorder,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md + 2),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgBorder,
            border: Border.all(color: appColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Top Row: Category Icon Box + Item Count Pill
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  if (heroTag != null)
                    Hero(
                      tag: heroTag!,
                      child: RepaintBoundary(
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: context.isDarkMode
                                ? appColors.tileSurfaceAlt
                                : appColors.tileSurface,
                            borderRadius: AppRadius.mdBorder,
                          ),
                          alignment: Alignment.center,
                          child: SvgPicture.asset(
                            category.iconAsset,
                            width: 22,
                            height: 22,
                            colorFilter: ColorFilter.mode(
                              context.isDarkMode
                                  ? appColors.linkAccent
                                  : colorScheme.onSurface,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    RepaintBoundary(
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: context.isDarkMode
                              ? appColors.tileSurfaceAlt
                              : appColors.tileSurface,
                          borderRadius: AppRadius.mdBorder,
                        ),
                        alignment: Alignment.center,
                        child: SvgPicture.asset(
                          category.iconAsset,
                          width: 22,
                          height: 22,
                          colorFilter: ColorFilter.mode(
                            context.isDarkMode
                                ? appColors.linkAccent
                                : colorScheme.onSurface,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: category.isBundleOffer
                            ? appColors.offerPillBg
                            : appColors.tileSurfaceAlt,
                        borderRadius: AppRadius.pillBorder,
                      ),
                      child: Text(
                        countText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: category.isBundleOffer
                              ? appColors.offerPillText
                              : appColors.linkAccent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              // Image Preview Container
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: appColors.tileSurfaceAlt,
                    borderRadius: AppRadius.mdBorder,
                  ),
                  clipBehavior: Clip.hardEdge,
                  alignment: Alignment.center,
                  child: category.imageAsset != null
                      ? Image.asset(
                          category.imageAsset!,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          cacheWidth: 320,
                          gaplessPlayback: true,
                          semanticLabel: title,
                        )
                      : SvgPicture.asset(
                          category.iconAsset,
                          width: 40,
                          height: 40,
                          colorFilter: ColorFilter.mode(
                            appColors.textMuted,
                            BlendMode.srcIn,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: appColors.textMuted),
              ),
              const SizedBox(height: AppSpacing.sm),
              // Bottom Browse Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      l10n.categoriesBrowse,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: appColors.linkAccent,
                      ),
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: appColors.tileSurfaceAlt,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: appColors.linkAccent,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
