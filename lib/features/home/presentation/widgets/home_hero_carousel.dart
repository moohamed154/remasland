import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_durations.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Hero promotional carousel matching Figma `1:802` (Light) & `1:2517` (Dark)
/// with smooth auto-play, drag-pause, and tappable indicator dots.
class HomeHeroCarousel extends StatefulWidget {
  const HomeHeroCarousel({
    required this.activeIndex,
    required this.onPageChanged,
    required this.onShopNow,
    this.onSlideAction,
    this.autoPlayInterval = const Duration(seconds: 4),
    super.key,
  });

  final int activeIndex;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onShopNow;
  final ValueChanged<String>? onSlideAction;
  final Duration autoPlayInterval;

  @override
  State<HomeHeroCarousel> createState() => _HomeHeroCarouselState();
}

class _HomeHeroCarouselState extends State<HomeHeroCarousel> {
  static const int _slideCount = 4;
  late final PageController _pageController;
  Timer? _autoPlayTimer;
  bool _isUserInteracting = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.activeIndex);
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(widget.autoPlayInterval, (_) {
      if (!mounted || !_pageController.hasClients || _isUserInteracting) {
        return;
      }
      if (MediaQuery.disableAnimationsOf(context)) return;

      final nextPage = (widget.activeIndex + 1) % _slideCount;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _jumpToSlide(int index) {
    if (!_pageController.hasClients) return;
    _startAutoPlay();
    _pageController.animateToPage(
      index,
      duration: AppDurations.normal,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  List<_HeroSlideData> _slides(AppLocalizations l10n) => <_HeroSlideData>[
    _HeroSlideData(
      badge: l10n.homeNaturalBadge,
      title: l10n.homeHeroTitle,
      subtitle: l10n.homeHeroSubtitle,
      imageAsset: AppAssets.catFreshMilk,
      categoryKey: 'freshMilk',
    ),
    _HeroSlideData(
      badge: l10n.badgeFresh,
      title: l10n.catCheeseTitle,
      subtitle: l10n.catCheeseSub,
      imageAsset: AppAssets.prodFetaCheese,
      categoryKey: 'cheese',
    ),
    _HeroSlideData(
      badge: l10n.badgeBaladi,
      title: l10n.catCreamButterTitle,
      subtitle: l10n.catCreamButterSub,
      imageAsset: AppAssets.catButterGhee,
      categoryKey: 'creamButter',
    ),
    _HeroSlideData(
      badge: l10n.categoryOffersTitle,
      title: l10n.catSavingsTitle,
      subtitle: l10n.catSavingsSub,
      imageAsset: AppAssets.catHeroDairy,
      categoryKey: 'offers',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;
    final slides = _slides(l10n);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Listener(
          onPointerDown: (_) => _isUserInteracting = true,
          onPointerUp: (_) {
            _isUserInteracting = false;
            _startAutoPlay();
          },
          onPointerCancel: (_) {
            _isUserInteracting = false;
            _startAutoPlay();
          },
          child: SizedBox(
            height: 162,
            child: PageView.builder(
              controller: _pageController,
              itemCount: slides.length,
              onPageChanged: widget.onPageChanged,
              itemBuilder: (context, index) {
                final slide = slides[index];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.lgBorder,
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: <Color>[
                        appColors.bannerStart,
                        appColors.bannerEnd,
                      ],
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
                                      slide.badge,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: appColors.bannerBadgeText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    slide.title,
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
                                    slide.subtitle,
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
                                  onTap: () {
                                    final handler = widget.onSlideAction;
                                    if (handler != null) {
                                      handler(slide.categoryKey);
                                    } else {
                                      widget.onShopNow();
                                    }
                                  },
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
                                slide.imageAsset,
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
        ),
        const SizedBox(height: AppSpacing.sm),
        // Interactive Animated Carousel Indicator Dots
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (var i = 0; i < _slideCount; i++)
                GestureDetector(
                  onTap: () => _jumpToSlide(i),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 4,
                    ),
                    child: AnimatedContainer(
                      duration: AppDurations.fast,
                      width: i == widget.activeIndex ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == widget.activeIndex
                            ? colorScheme.primary
                            : appColors.checkboxBorder,
                        borderRadius: AppRadius.pillBorder,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroSlideData {
  const _HeroSlideData({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.categoryKey,
  });

  final String badge;
  final String title;
  final String subtitle;
  final String imageAsset;
  final String categoryKey;
}
