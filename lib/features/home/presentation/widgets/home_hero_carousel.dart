import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_durations.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';

/// Hero promotional carousel matching Figma `1:802` (Light) & `1:2517` (Dark).
class HomeHeroCarousel extends StatefulWidget {
  const HomeHeroCarousel({
    required this.activeIndex,
    required this.onPageChanged,
    required this.onShopNow,
    super.key,
  });

  final int activeIndex;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onShopNow;

  @override
  State<HomeHeroCarousel> createState() => _HomeHeroCarouselState();
}

class _HomeHeroCarouselState extends State<HomeHeroCarousel> {
  static const int _slideCount = 4;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.activeIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: 162,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _slideCount,
            onPageChanged: widget.onPageChanged,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.lgBorder,
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: <Color>[appColors.bannerStart, appColors.bannerEnd],
                  ),
                  border: context.isDarkMode
                      ? Border.all(color: appColors.cardBorder)
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: appColors.bannerBadgeBg,
                                    borderRadius: AppRadius.pillBorder,
                                  ),
                                  child: Text(
                                    l10n.homeNaturalBadge,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: appColors.bannerBadgeText,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  l10n.homeHeroTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: appColors.onBanner,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.homeHeroSubtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    height: 1.3,
                                    color: appColors.bannerSubtitle,
                                  ),
                                ),
                              ],
                            ),
                            Material(
                              color: appColors.onBanner,
                              borderRadius: AppRadius.pillBorder,
                              child: InkWell(
                                onTap: widget.onShopNow,
                                borderRadius: AppRadius.pillBorder,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.lg,
                                    vertical: 7,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Text(
                                        l10n.homeShopNow,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: appColors.onWhitePill,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      SvgPicture.asset(
                                        AppAssets.icArrowForward,
                                        width: 14,
                                        height: 14,
                                        matchTextDirection: true,
                                        colorFilter: ColorFilter.mode(
                                          appColors.onWhitePill,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      // Stylized Dairy Bottle Graphic matching Figma hero art
                      ExcludeSemantics(
                        child: RepaintBoundary(
                          child: Container(
                            width: 96,
                            height: 126,
                            decoration: BoxDecoration(
                              borderRadius: AppRadius.mdBorder,
                              color: appColors.bannerBadgeBg,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset(
                              AppAssets.catFreshMilk,
                              fit: BoxFit.cover,
                              cacheWidth: 260,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        // Animated Carousel Indicator Dots
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (var i = 0; i < _slideCount; i++)
                AnimatedContainer(
                  duration: AppDurations.fast,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == widget.activeIndex ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == widget.activeIndex
                        ? colorScheme.primary
                        : appColors.checkboxBorder,
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
