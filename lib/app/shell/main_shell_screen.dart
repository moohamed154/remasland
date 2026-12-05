import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/breakpoints.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/theme/tokens/app_durations.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/fly_to_cart_animation.dart';

/// Adaptive navigation shell preserving all 5 tab states via `StatefulShellRoute.indexedStack`:
/// - Mobile (`< 600`): Signature Figma floating-circle Bottom Navigation Bar
/// - Tablet (`600..1023`): Compact `NavigationRail`
/// - Desktop (`>= 1024`): Extended `NavigationRail`
class MainShellScreen extends StatelessWidget {
  const MainShellScreen({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _onSelectTab(int index) {
    if (index != navigationShell.currentIndex) {
      unawaited(HapticFeedback.selectionClick());
    }
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = <_NavItemData>[
      _NavItemData(label: l10n.navHome, assetPath: AppAssets.icNavHome),
      _NavItemData(
        label: l10n.navCategories,
        assetPath: AppAssets.icNavCategories,
      ),
      _NavItemData(
        label: l10n.navCart,
        assetPath: AppAssets.icNavCart,
        isCart: true,
      ),
      _NavItemData(label: l10n.navWishlist, assetPath: AppAssets.icNavWishlist),
      _NavItemData(label: l10n.navProfile, assetPath: AppAssets.icNavProfile),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (AppBreakpoints.isMobile(width)) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: _RemasBottomNavBar(
              items: items,
              currentIndex: navigationShell.currentIndex,
              onTap: _onSelectTab,
            ),
          );
        }

        final isDesktop = AppBreakpoints.isDesktop(width);
        return Scaffold(
          body: Row(
            children: <Widget>[
              BlocBuilder<CartBadgeCubit, int>(
                builder: (context, cartCount) {
                  return NavigationRail(
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: _onSelectTab,
                    extended: isDesktop,
                    labelType: isDesktop
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    destinations: <NavigationRailDestination>[
                      for (var i = 0; i < items.length; i++)
                        NavigationRailDestination(
                          icon: items[i].isCart
                              ? CartBounceTarget(
                                  key: CartFlyTargetRegistry.shellCartKey,
                                  child: _RailIcon(
                                    assetPath: items[i].assetPath,
                                    isSelected:
                                        navigationShell.currentIndex == i,
                                    badgeCount: cartCount,
                                  ),
                                )
                              : _RailIcon(
                                  assetPath: items[i].assetPath,
                                  isSelected: navigationShell.currentIndex == i,
                                  badgeCount: 0,
                                ),
                          label: Text(items[i].label),
                        ),
                    ],
                  );
                },
              ),
              const VerticalDivider(width: 1),
              Expanded(child: navigationShell),
            ],
          ),
        );
      },
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.label,
    required this.assetPath,
    this.isCart = false,
  });

  final String label;
  final String assetPath;
  final bool isCart;
}

class _RemasBottomNavBar extends StatelessWidget {
  const _RemasBottomNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  static const double _bubbleSize = 54;
  static const double _bubbleTopOffset = -22;

  final List<_NavItemData> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final slideDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 340);
    final iconSwapDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final safeIndex = currentIndex.clamp(0, items.length - 1);
    final visualIndex = isRtl ? (items.length - 1 - safeIndex) : safeIndex;
    final activeItem = items[safeIndex];

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(top: BorderSide(color: appColors.cardBorder)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: appColors.buttonShadow,
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: BlocBuilder<CartBadgeCubit, int>(
              builder: (context, cartCount) {
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final slotWidth = constraints.maxWidth / items.length;
                    final bubbleLeft =
                        visualIndex * slotWidth + (slotWidth - _bubbleSize) / 2;

                    return Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            for (var i = 0; i < items.length; i++)
                              Expanded(
                                child: items[i].isCart
                                    ? CartBounceTarget(
                                        key: CartFlyTargetRegistry.shellCartKey,
                                        child: _BottomNavSlot(
                                          item: items[i],
                                          isSelected: i == safeIndex,
                                          badgeCount: cartCount,
                                          disableAnimations: disableAnimations,
                                          onTap: () => onTap(i),
                                        ),
                                      )
                                    : _BottomNavSlot(
                                        item: items[i],
                                        isSelected: i == safeIndex,
                                        badgeCount: 0,
                                        disableAnimations: disableAnimations,
                                        onTap: () => onTap(i),
                                      ),
                              ),
                          ],
                        ),
                        // Smoothly gliding royal-blue floating indicator bubble
                        AnimatedPositioned(
                          key: const Key('remas_nav_floating_bubble'),
                          duration: slideDuration,
                          curve: Curves.easeOutCubic,
                          left: bubbleLeft,
                          top: _bubbleTopOffset,
                          width: _bubbleSize,
                          height: _bubbleSize,
                          child: IgnorePointer(
                            child: _FloatingNavBubble(
                              assetPath: activeItem.assetPath,
                              badgeCount: activeItem.isCart ? cartCount : 0,
                              iconSwapDuration: iconSwapDuration,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingNavBubble extends StatelessWidget {
  const _FloatingNavBubble({
    required this.assetPath,
    required this.badgeCount,
    required this.iconSwapDuration,
  });

  final String assetPath;
  final int badgeCount;
  final Duration iconSwapDuration;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[appColors.navFabStart, appColors.navFabEnd],
        ),
        border: Border.all(color: colorScheme.surface, width: 4),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: appColors.navFabRing,
            blurRadius: 0,
            spreadRadius: 2.5,
          ),
          BoxShadow(
            color: appColors.navFabGlow,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: <Widget>[
          AnimatedSwitcher(
            duration: iconSwapDuration,
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.65, end: 1).animate(animation),
                  child: child,
                ),
              );
            },
            child: SvgPicture.asset(
              assetPath,
              key: ValueKey<String>(assetPath),
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                appColors.onBanner,
                BlendMode.srcIn,
              ),
            ),
          ),
          PositionedDirectional(
            top: 4,
            end: 4,
            child: AnimatedScale(
              duration: iconSwapDuration,
              curve: Curves.easeOutBack,
              scale: badgeCount > 0 ? 1 : 0,
              child: badgeCount > 0
                  ? _CartBadgePill(count: badgeCount)
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNavSlot extends StatelessWidget {
  const _BottomNavSlot({
    required this.item,
    required this.isSelected,
    required this.badgeCount,
    required this.disableAnimations,
    required this.onTap,
  });

  final _NavItemData item;
  final bool isSelected;
  final int badgeCount;
  final bool disableAnimations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final animDuration = disableAnimations
        ? Duration.zero
        : AppDurations.normal;

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8, top: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              SizedBox(
                height: 24,
                child: Center(
                  child: AnimatedOpacity(
                    duration: animDuration,
                    curve: AppDurations.defaultCurve,
                    opacity: isSelected ? 0 : 1,
                    child: AnimatedScale(
                      duration: animDuration,
                      curve: AppDurations.defaultCurve,
                      scale: isSelected ? 0.55 : 1,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          SvgPicture.asset(
                            item.assetPath,
                            width: 21,
                            height: 21,
                            colorFilter: ColorFilter.mode(
                              appColors.textMuted,
                              BlendMode.srcIn,
                            ),
                          ),
                          if (badgeCount > 0)
                            PositionedDirectional(
                              top: -5,
                              end: -9,
                              child: _CartBadgePill(count: badgeCount),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: animDuration,
                curve: AppDurations.defaultCurve,
                style: TextStyle(
                  fontFamily: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.fontFamily,
                  fontFamilyFallback: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.fontFamilyFallback,
                  fontSize: 10.5,
                  height: 1.1,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? colorScheme.onSurface
                      : appColors.textMuted,
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartBadgePill extends StatelessWidget {
  const _CartBadgePill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Container(
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: appColors.badgeDiscount,
        shape: BoxShape.circle,
        border: Border.all(color: context.colorScheme.surface, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: appColors.onBanner,
          height: 1,
        ),
      ),
    );
  }
}

class _RailIcon extends StatelessWidget {
  const _RailIcon({
    required this.assetPath,
    required this.isSelected,
    required this.badgeCount,
  });

  final String assetPath;
  final bool isSelected;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? context.colorScheme.primary
        : context.appColors.textMuted;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        SvgPicture.asset(
          assetPath,
          width: 22,
          height: 22,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        ),
        if (badgeCount > 0)
          PositionedDirectional(
            top: -5,
            end: -9,
            child: _CartBadgePill(count: badgeCount),
          ),
      ],
    );
  }
}
