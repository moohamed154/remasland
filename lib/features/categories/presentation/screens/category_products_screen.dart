import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_hero_tags.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/breakpoints.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/theme/tokens/app_durations.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_error_view.dart';
import 'package:remas_land/core/widgets/app_feedback.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/core/widgets/fly_to_cart_animation.dart';
import 'package:remas_land/features/categories/domain/entities/category_product.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';
import 'package:remas_land/features/categories/presentation/cubit/category_products_cubit.dart';
import 'package:remas_land/features/categories/presentation/widgets/category_card.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Displays live dairy products for any selected category (`freshMilk`, `artisanCheese`,
/// `yogurtRayeb`, `creamButter`, `juicesCocktails`, `valueBoxes`, `offers`, or `all`).
class CategoryProductsScreen extends StatefulWidget {
  const CategoryProductsScreen({
    required this.categoryKey,
    this.heroTag,
    this.iconAsset,
    super.key,
  });

  final String categoryKey;
  final String? heroTag;
  final String? iconAsset;

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey _cartIconKey = GlobalKey();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _resolveTitle(AppLocalizations l10n) {
    if (widget.categoryKey == 'all') return l10n.categoryAllProductsTitle;
    if (widget.categoryKey == 'offers') return l10n.categoryOffersTitle;
    for (final key in DairyCategoryKey.values) {
      if (key.name == widget.categoryKey) {
        return CategoryCard.localizedTitle(key, l10n);
      }
    }
    return l10n.categoryAllProductsTitle;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final langCode = Localizations.localeOf(context).languageCode;

    return BlocListener<CatalogSyncCubit, CatalogSyncState>(
      listenWhen: (prev, curr) => prev.wishlistVersion != curr.wishlistVersion,
      listener: (context, _) {
        unawaited(
          context.read<CategoryProductsCubit>().loadProducts(
            widget.categoryKey,
          ),
        );
      },
      child: Scaffold(
        body: SafeArea(
          child: ResponsiveCenter(
            child: Column(
              children: <Widget>[
                // Top Bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    border: Border(
                      bottom: BorderSide(color: appColors.cardBorder),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: IconButton(
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.categories);
                            }
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: appColors.tileSurfaceAlt,
                          ),
                          icon: Icon(
                            Icons.arrow_back_rounded,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      if (widget.heroTag != null &&
                          widget.iconAsset != null) ...<Widget>[
                        Hero(
                          tag: widget.heroTag!,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: appColors.tileSurfaceAlt,
                              borderRadius: AppRadius.smBorder,
                            ),
                            alignment: Alignment.center,
                            child: SvgPicture.asset(
                              widget.iconAsset!,
                              width: 19,
                              height: 19,
                              colorFilter: ColorFilter.mode(
                                context.isDarkMode
                                    ? appColors.linkAccent
                                    : colorScheme.onSurface,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Expanded(
                        child: Text(
                          _resolveTitle(l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                      BlocBuilder<CartBadgeCubit, int>(
                        builder: (context, cartCount) {
                          return CartBounceTarget(
                            key: _cartIconKey,
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child: Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                children: <Widget>[
                                  IconButton(
                                    onPressed: () => context.go(AppRoutes.cart),
                                    icon: Icon(
                                      Icons.shopping_cart_outlined,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                  if (cartCount > 0)
                                    PositionedDirectional(
                                      top: 6,
                                      end: 6,
                                      child: IgnorePointer(
                                        child: Container(
                                          constraints: const BoxConstraints(
                                            minWidth: 16,
                                            minHeight: 16,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: appColors.badgeDiscount,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: colorScheme.surface,
                                              width: 1.5,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            cartCount > 99
                                                ? '99+'
                                                : '$cartCount',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                              color: appColors.onBanner,
                                              height: 1,
                                            ),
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
                    ],
                  ),
                ),
                // Search Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _searchController,
                    builder: (context, value, _) {
                      final hasText = value.text.isNotEmpty;
                      return TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onChanged: (q) => context
                            .read<CategoryProductsCubit>()
                            .updateSearchQuery(q),
                        onSubmitted: (q) => context
                            .read<CategoryProductsCubit>()
                            .submitSearch(q),
                        decoration: InputDecoration(
                          hintText: l10n.categorySearchProductsHint,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: hasText
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    context
                                        .read<CategoryProductsCubit>()
                                        .clearSearch();
                                  },
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: appColors.textMuted,
                                  ),
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child:
                      BlocConsumer<
                        CategoryProductsCubit,
                        CategoryProductsState
                      >(
                        listenWhen: (prev, curr) =>
                            prev.failure != curr.failure,
                        buildWhen: (prev, curr) =>
                            prev.status != curr.status ||
                            prev.products != curr.products ||
                            prev.isSearching != curr.isSearching ||
                            prev.failure != curr.failure,
                        listener: (context, state) {
                          final err = state.failure;
                          if (err != null && state.products.isNotEmpty) {
                            AppFeedback.showFailure(context, err);
                          }
                        },
                        builder: (context, state) {
                          final isLoading =
                              state.status == CategoryProductsStatus.initial ||
                              state.status == CategoryProductsStatus.loading;
                          final isBusy = isLoading || state.isSearching;
                          if (state.status == CategoryProductsStatus.failure &&
                              state.products.isEmpty &&
                              !state.isSearching) {
                            return AppErrorView(
                              failure: state.failure,
                              onRetry: () => context
                                  .read<CategoryProductsCubit>()
                                  .loadProducts(widget.categoryKey),
                            );
                          }

                          final items = isBusy
                              ? CategoryProduct.placeholders
                              : state.products;

                          if (items.isEmpty) {
                            return RefreshIndicator(
                              onRefresh: () => context
                                  .read<CategoryProductsCubit>()
                                  .loadProducts(
                                    widget.categoryKey,
                                    forceRefresh: true,
                                  ),
                              child: LayoutBuilder(
                                builder: (context, constraints) =>
                                    SingleChildScrollView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minHeight: constraints.maxHeight,
                                        ),
                                        child: Center(
                                          child: Text(
                                            l10n.categoriesEmptySearch,
                                            style: TextStyle(
                                              color: appColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                              ),
                            );
                          }

                          final width = MediaQuery.sizeOf(context).width;
                          final cols = AppBreakpoints.isDesktop(width)
                              ? 4
                              : AppBreakpoints.isTablet(width)
                              ? 3
                              : 2;
                          return RefreshIndicator(
                            onRefresh: () => context
                                .read<CategoryProductsCubit>()
                                .loadProducts(
                                  widget.categoryKey,
                                  forceRefresh: true,
                                ),
                            child: AppSkeletonizer(
                              enabled: isBusy,
                              child: GridView.builder(
                                scrollCacheExtent:
                                    const ScrollCacheExtent.pixels(600),
                                physics: isBusy
                                    ? const NeverScrollableScrollPhysics()
                                    : const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  AppSpacing.lg,
                                  AppSpacing.sm,
                                  AppSpacing.lg,
                                  AppSpacing.xxl,
                                ),
                                itemCount: items.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: cols,
                                      crossAxisSpacing: AppSpacing.md - 2,
                                      mainAxisSpacing: AppSpacing.md - 2,
                                      childAspectRatio: 0.72,
                                    ),
                                itemBuilder: (context, index) {
                                  final product = items[index];
                                  final title = product.localizedName(langCode);
                                  final prodHeroTag = isBusy
                                      ? null
                                      : AppHeroTags.categoryProduct(
                                          widget.categoryKey,
                                          product.id,
                                        );
                                  return _CategoryProductCard(
                                    product: product,
                                    langCode: langCode,
                                    heroTag: prodHeroTag,
                                    cartTargetKey: _cartIconKey,
                                    onTap: isBusy
                                        ? null
                                        : () {
                                            unawaited(
                                              context.push(
                                                AppRoutes.productDetailsPath(
                                                  product.id,
                                                ),
                                                extra: ProductHeroArgs(
                                                  heroTag: prodHeroTag!,
                                                  previewImageAsset:
                                                      product.imageAsset,
                                                ),
                                              ),
                                            );
                                          },
                                    onAddToCart: () async {
                                      final ok = await context
                                          .read<CategoryProductsCubit>()
                                          .addToCart(product);
                                      if (ok && context.mounted) {
                                        AppFeedback.showSuccess(
                                          context,
                                          l10n.homeAddedToCart(title),
                                        );
                                      }
                                    },
                                    onIncrementCart: () {
                                      unawaited(
                                        HapticFeedback.selectionClick(),
                                      );
                                      unawaited(
                                        context
                                            .read<CategoryProductsCubit>()
                                            .incrementCartQuantity(product),
                                      );
                                    },
                                    onDecrementCart: () {
                                      unawaited(
                                        HapticFeedback.selectionClick(),
                                      );
                                      unawaited(
                                        context
                                            .read<CategoryProductsCubit>()
                                            .decrementCartQuantity(product),
                                      );
                                    },
                                    onToggleWishlist: () async {
                                      final isNowWished = await context
                                          .read<CategoryProductsCubit>()
                                          .toggleWishlist(product);
                                      if (isNowWished != null &&
                                          context.mounted) {
                                        AppFeedback.showInfo(
                                          context,
                                          isNowWished
                                              ? l10n.wishlistAddedFeedback(
                                                  title,
                                                )
                                              : l10n.wishlistRemovedFeedback(
                                                  title,
                                                ),
                                        );
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                          );
                        },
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

class _CategoryProductCard extends StatefulWidget {
  const _CategoryProductCard({
    required this.product,
    required this.langCode,
    required this.onAddToCart,
    required this.onIncrementCart,
    required this.onDecrementCart,
    required this.onToggleWishlist,
    this.heroTag,
    this.cartTargetKey,
    this.onTap,
  });

  final CategoryProduct product;
  final String langCode;
  final VoidCallback onAddToCart;
  final VoidCallback onIncrementCart;
  final VoidCallback onDecrementCart;
  final VoidCallback onToggleWishlist;
  final String? heroTag;
  final GlobalKey? cartTargetKey;
  final VoidCallback? onTap;

  @override
  State<_CategoryProductCard> createState() => _CategoryProductCardState();
}

class _CategoryProductCardState extends State<_CategoryProductCard> {
  final GlobalKey _imageKey = GlobalKey();

  void _launchFlyToCart() {
    FlyToCartAnimation.launch(
      context,
      sourceKey: _imageKey,
      targetKey: widget.cartTargetKey,
      imageAsset: widget.product.imageAsset,
    );
  }

  void _handleAddToCart() {
    _launchFlyToCart();
    widget.onAddToCart();
  }

  void _handleIncrementCart() {
    _launchFlyToCart();
    widget.onIncrementCart();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final langCode = widget.langCode;
    final heroTag = widget.heroTag;
    final onTap = widget.onTap;
    final onToggleWishlist = widget.onToggleWishlist;
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final title = product.localizedName(langCode);
    final subtitle = product.localizedSubtitle(langCode);

    final (badgeLabel, badgeColor) = switch (product.badgeType) {
      'discount' => (
        l10n.badgeSaveAmount(product.discountAmount ?? 10),
        appColors.badgeDiscount,
      ),
      'baladi' => (l10n.badgeBaladi, appColors.badgeBaladi),
      _ => (l10n.badgeFresh, appColors.badgeFresh),
    };

    return Material(
      color: colorScheme.surface,
      borderRadius: AppRadius.lgBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgBorder,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgBorder,
            border: Border.all(color: appColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: Stack(
                  children: <Widget>[
                    Container(
                      key: _imageKey,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: appColors.tileSurface,
                        borderRadius: AppRadius.mdBorder,
                      ),
                      clipBehavior: Clip.hardEdge,
                      child: heroTag != null
                          ? Hero(
                              tag: heroTag,
                              flightShuttleBuilder:
                                  AppHeroTags.roundedFlightShuttle,
                              child: Image.asset(
                                product.imageAsset,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                                cacheWidth: 320,
                                gaplessPlayback: true,
                                semanticLabel: title,
                              ),
                            )
                          : Image.asset(
                              product.imageAsset,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              cacheWidth: 320,
                              gaplessPlayback: true,
                              semanticLabel: title,
                            ),
                    ),
                    PositionedDirectional(
                      top: 6,
                      start: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: AppRadius.pillBorder,
                        ),
                        child: Text(
                          badgeLabel,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: appColors.onBanner,
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      top: 2,
                      end: 2,
                      child: Semantics(
                        button: true,
                        label: l10n.categoryToggleWishlist,
                        child: Material(
                          color: colorScheme.surface.withValues(alpha: 0.9),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onToggleWishlist,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Icon(
                                product.isWishlisted
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 18,
                                color: product.isWishlisted
                                    ? appColors.badgeDiscount
                                    : appColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5, color: appColors.textMuted),
              ),
              const SizedBox(height: 4),
              Row(
                children: <Widget>[
                  Icon(Icons.star_rounded, size: 13, color: appColors.warning),
                  const SizedBox(width: 2),
                  Text(
                    product.rating.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      '(${product.reviewCount})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        color: appColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs + 2),
              Divider(height: 1, color: appColors.cardBorder),
              const SizedBox(height: AppSpacing.xs + 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (product.oldPrice != null)
                          Text(
                            '${product.oldPrice} ${l10n.commonCurrency}',
                            style: TextStyle(
                              fontSize: 10,
                              color: appColors.textMuted,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        Text(
                          '${product.price} ${l10n.commonCurrency}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedSwitcher(
                    duration: AppDurations.fast,
                    switchInCurve: AppDurations.defaultCurve,
                    switchOutCurve: AppDurations.defaultCurve,
                    child: product.inCartQuantity > 0
                        ? Container(
                            key: Key('category_qty_stepper_${product.id}'),
                            decoration: BoxDecoration(
                              color: appColors.tileSurfaceAlt,
                              borderRadius: AppRadius.smBorder,
                              border: Border.all(color: appColors.cardBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                _CompactStepperBtn(
                                  key: Key('category_qty_dec_${product.id}'),
                                  icon: product.inCartQuantity == 1
                                      ? Icons.delete_outline_rounded
                                      : Icons.remove_rounded,
                                  tooltip: l10n.cartDecreaseQty,
                                  color: product.inCartQuantity == 1
                                      ? colorScheme.error
                                      : colorScheme.onSurface,
                                  onTap: widget.onDecrementCart,
                                ),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minWidth: 20,
                                  ),
                                  child: Text(
                                    '${product.inCartQuantity}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                _CompactStepperBtn(
                                  key: Key('category_qty_inc_${product.id}'),
                                  icon: Icons.add_rounded,
                                  tooltip: l10n.cartIncreaseQty,
                                  color: colorScheme.primary,
                                  onTap: _handleIncrementCart,
                                ),
                              ],
                            ),
                          )
                        : Material(
                            key: Key('category_add_btn_${product.id}'),
                            color: colorScheme.primary,
                            borderRadius: AppRadius.smBorder,
                            child: InkWell(
                              onTap: _handleAddToCart,
                              borderRadius: AppRadius.smBorder,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm + 2,
                                  vertical: 6,
                                ),
                                child: Text(
                                  l10n.commonAdd,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                            ),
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

class _CompactStepperBtn extends StatelessWidget {
  const _CompactStepperBtn({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.smBorder,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(icon, size: 15, color: color),
        ),
      ),
    );
  }
}
