import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_hero_tags.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_back_button.dart';
import 'package:remas_land/core/widgets/app_button.dart';
import 'package:remas_land/core/widgets/app_error_view.dart';
import 'package:remas_land/core/widgets/app_feedback.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/features/wishlist/domain/entities/wishlist_item.dart';
import 'package:remas_land/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:remas_land/features/wishlist/presentation/cubit/wishlist_state.dart';
import 'package:remas_land/features/wishlist/presentation/widgets/wishlist_item_card.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Remas Land Wishlist Screen matching Figma `1:230` (Light) & `1:3643` (Dark).
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  String _filterLabel(WishlistFilter filter, AppLocalizations l10n) {
    return switch (filter) {
      WishlistFilter.all => l10n.wishlistFilterAll,
      WishlistFilter.cheese => l10n.wishlistFilterCheese,
      WishlistFilter.milkAndCream => l10n.wishlistFilterMilkCream,
      WishlistFilter.offers => l10n.wishlistFilterOffers,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return BlocListener<CatalogSyncCubit, CatalogSyncState>(
      listenWhen: (prev, curr) => prev.wishlistVersion != curr.wishlistVersion,
      listener: (context, _) {
        unawaited(context.read<WishlistCubit>().loadWishlist());
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leadingWidth: 64,
          leading: Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
            child: AppBackButton(
              key: const Key('wishlist_back_button'),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.profile);
                }
              },
            ),
          ),
          title: Text(
            l10n.navWishlist,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<WishlistCubit, WishlistState>(
            builder: (context, rawState) {
              if (rawState.status == WishlistStatus.failure &&
                  rawState.items.isEmpty) {
                return AppErrorView(
                  failure: rawState.failure,
                  onRetry: () =>
                      unawaited(context.read<WishlistCubit>().loadWishlist()),
                );
              }
              if (rawState.items.isEmpty &&
                  rawState.status == WishlistStatus.success) {
                return RefreshIndicator(
                  onRefresh: () => context.read<WishlistCubit>().loadWishlist(
                    forceRefresh: true,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: _EmptyWishlistView(
                          onBrowse: () => context.go(AppRoutes.categories),
                        ),
                      ),
                    ),
                  ),
                );
              }

              final isLoading =
                  rawState.status == WishlistStatus.initial ||
                  rawState.status == WishlistStatus.loading;
              final state = isLoading
                  ? rawState.copyWith(items: WishlistItem.placeholders)
                  : rawState;

              final filtered = state.filteredItems;

              return RefreshIndicator(
                onRefresh: () => context.read<WishlistCubit>().loadWishlist(
                  forceRefresh: true,
                ),
                child: AppSkeletonizer(
                  enabled: isLoading,
                  child: CustomScrollView(
                    physics: isLoading
                        ? const NeverScrollableScrollPhysics()
                        : const AlwaysScrollableScrollPhysics(),
                    slivers: <Widget>[
                      // Top Brand Header + Bulk Move All to Cart + Price Alert Banner
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg + 4,
                          AppSpacing.sm,
                          AppSpacing.lg + 4,
                          AppSpacing.md,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Flexible(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            color: appColors.tileSurface,
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.favorite,
                                            size: 20,
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Flexible(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.md,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: appColors.tileSurfaceAlt,
                                              borderRadius:
                                                  AppRadius.pillBorder,
                                            ),
                                            child: Text(
                                              l10n.cartItemsCount(
                                                state.items.length,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: colorScheme.onSurface,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Flexible(
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        final moved = context
                                            .read<WishlistCubit>()
                                            .moveAllToCart();
                                        if (moved > 0) {
                                          AppFeedback.showSuccess(
                                            context,
                                            l10n.wishlistMovedAllToCart,
                                          );
                                        }
                                      },
                                      icon: Icon(
                                        Icons.shopping_cart_checkout,
                                        size: 16,
                                        color: colorScheme.onSurface,
                                      ),
                                      label: Text(
                                        l10n.wishlistMoveAllToCart,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: colorScheme.onSurface,
                                        ),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(48, 38),
                                        side: BorderSide(
                                          color: appColors.cardBorder,
                                        ),
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: AppRadius.pillBorder,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              // Price Alert Banner
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md + 2,
                                  vertical: AppSpacing.md,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: AppRadius.mdBorder,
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
                                child: Row(
                                  children: <Widget>[
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: appColors.bannerBadgeBg,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.notifications_active_outlined,
                                        size: 18,
                                        color: appColors.bannerBadgeText,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Text(
                                            l10n.wishlistPriceAlertTitle,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: appColors.onBanner,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            l10n.wishlistPriceAlertSub,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color: appColors.bannerSubtitle,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right,
                                      size: 18,
                                      color: appColors.bannerSubtitle,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Horizontal Filter Chips
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 44,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg + 4,
                            ),
                            itemCount: WishlistFilter.values.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final filter = WishlistFilter.values[index];
                              final isSelected = state.activeFilter == filter;
                              final count = state.countFor(filter);

                              return ChoiceChip(
                                selected: isSelected,
                                onSelected: (_) => context
                                    .read<WishlistCubit>()
                                    .setFilter(filter),
                                showCheckmark: false,
                                backgroundColor: colorScheme.surface,
                                selectedColor: colorScheme.primary,
                                side: BorderSide(
                                  color: isSelected
                                      ? colorScheme.primary
                                      : appColors.cardBorder,
                                ),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: AppRadius.pillBorder,
                                ),
                                label: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      _filterLabel(filter, l10n),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? colorScheme.onPrimary
                                            : colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? colorScheme.onPrimary.withValues(
                                                alpha: 0.2,
                                              )
                                            : appColors.tileSurfaceAlt,
                                        borderRadius: AppRadius.pillBorder,
                                      ),
                                      child: Text(
                                        '$count',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: isSelected
                                              ? colorScheme.onPrimary
                                              : appColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      // Wishlist Cards SliverList (120 FPS)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg + 4,
                          AppSpacing.md,
                          AppSpacing.lg + 4,
                          AppSpacing.xxl + AppSpacing.xl,
                        ),
                        sliver: SliverList.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            final heroTag = isLoading
                                ? null
                                : AppHeroTags.wishlistProduct(item.id);
                            return WishlistItemCard(
                              item: item,
                              heroTag: heroTag,
                              onTap: isLoading
                                  ? null
                                  : () {
                                      unawaited(
                                        context.push(
                                          AppRoutes.productDetailsPath(item.id),
                                          extra: ProductHeroArgs(
                                            heroTag: heroTag!,
                                            previewImageAsset: item.imageAsset,
                                          ),
                                        ),
                                      );
                                    },
                              onRemove: () => context
                                  .read<WishlistCubit>()
                                  .removeItem(item.id),
                              onAddToCart: () async {
                                final ok = await context
                                    .read<WishlistCubit>()
                                    .addSingleToCart(item);
                                if (!ok || !context.mounted) return;
                                final lang = Localizations.localeOf(context)
                                    .languageCode;
                                final title =
                                    item.customName(lang) ??
                                    WishlistItemCard.localizedTitle(
                                      item.key,
                                      l10n,
                                    );
                                AppFeedback.showSuccess(
                                  context,
                                  l10n.homeAddedToCart(title),
                                );
                              },
                            );
                          },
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
    );
  }
}

class _EmptyWishlistView extends StatelessWidget {
  const _EmptyWishlistView({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;

    return ResponsiveCenter(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.favorite_border, size: 64, color: appColors.textMuted),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.wishlistEmptyTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.wishlistEmptySubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: appColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(label: l10n.cartBrowseProducts, onPressed: onBrowse),
        ],
      ),
    );
  }
}
