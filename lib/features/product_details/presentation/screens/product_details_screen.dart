import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_hero_tags.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/theme/tokens/app_durations.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_button.dart';
import 'package:remas_land/core/widgets/app_error_view.dart';
import 'package:remas_land/core/widgets/app_feedback.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/core/widgets/fly_to_cart_animation.dart';
import 'package:remas_land/features/product_details/domain/entities/product_detail.dart';
import 'package:remas_land/features/product_details/presentation/cubit/product_details_cubit.dart';
import 'package:remas_land/features/product_details/presentation/cubit/product_details_state.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Full-screen Product Details page with Hero image, quantity selector,
/// wishlist toggle, related dairy items, and live Add-to-Cart action.
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({
    required this.productId,
    this.heroTag,
    this.previewImageAsset,
    super.key,
  });

  final String productId;
  final String? heroTag;
  final String? previewImageAsset;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final GlobalKey _heroImageKey = GlobalKey();
  final GlobalKey _cartIconKey = GlobalKey();

  String _categoryLabel(String key, AppLocalizations l10n) {
    return switch (key) {
      'freshMilk' => l10n.catFreshMilkTitle,
      'cheese' => l10n.catCheeseTitle,
      'yogurt' => l10n.catYogurtTitle,
      'creamButter' => l10n.catCreamButterTitle,
      'juices' => l10n.catJuicesTitle,
      'savings' => l10n.catSavingsTitle,
      _ => l10n.categoryAllProductsTitle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final productId = widget.productId;
    final heroTag = widget.heroTag;
    final previewImageAsset = widget.previewImageAsset;
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: BlocConsumer<ProductDetailsCubit, ProductDetailsState>(
        listenWhen: (prev, curr) =>
            curr.failure != null && curr.failure != prev.failure,
        listener: (context, state) {
          final failure = state.failure;
          if (failure == null) return;
          if (state.product != null) {
            AppFeedback.showFailure(context, failure);
          }
        },
        builder: (context, state) {
          if (state.status == ProductDetailsStatus.failure &&
              state.product == null) {
            return SafeArea(
              child: Column(
                children: <Widget>[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: _CircleActionButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.home);
                          }
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: AppErrorView(
                      failure: state.failure,
                      onRetry: () => unawaited(
                        context.read<ProductDetailsCubit>().loadProduct(
                          productId,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final isLoading =
              state.status == ProductDetailsStatus.initial ||
              state.status == ProductDetailsStatus.loading ||
              state.product == null;
          final product = isLoading
              ? ProductDetail.placeholder
              : state.product!;

          final (badgeLabel, badgeColor) = switch (product.badgeType) {
            'discount' => (
              l10n.badgeSaveAmount(product.discountAmount ?? 10),
              appColors.badgeDiscount,
            ),
            'baladi' => (l10n.badgeBaladi, appColors.badgeBaladi),
            _ => (l10n.badgeFresh, appColors.badgeFresh),
          };

          final resolvedHeroTag =
              heroTag ?? AppHeroTags.productFallback(productId);
          final heroImageAsset = isLoading
              ? (previewImageAsset ?? product.imageAsset)
              : product.imageAsset;

          return Column(
            children: <Widget>[
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context
                      .read<ProductDetailsCubit>()
                      .loadProduct(productId, forceRefresh: true),
                  child: CustomScrollView(
                    physics: isLoading
                        ? const NeverScrollableScrollPhysics()
                        : const AlwaysScrollableScrollPhysics(),
                    slivers: <Widget>[
                      // Hero Image Banner + Floating Top Controls
                      // Kept outside AppSkeletonizer so Hero flight and fly-to-cart
                      // GlobalKeys are never duplicated during AnimatedSwitcher crossfades.
                      SliverToBoxAdapter(
                        child: _ProductHeroHeader(
                          product: product,
                          heroTag: resolvedHeroTag,
                          imageAsset: heroImageAsset,
                          heroImageKey: _heroImageKey,
                          cartIconKey: _cartIconKey,
                          badgeLabel: badgeLabel,
                          badgeColor: badgeColor,
                          semanticLabel: product.localizedName(lang),
                          onBack: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.home);
                            }
                          },
                          onToggleWishlist: isLoading
                              ? null
                              : () async {
                                  unawaited(HapticFeedback.selectionClick());
                                  final wished = await context
                                      .read<ProductDetailsCubit>()
                                      .toggleWishlist();
                                  if (wished == null || !context.mounted) {
                                    return;
                                  }
                                  AppFeedback.showInfo(
                                    context,
                                    wished
                                        ? l10n.wishlistAddedFeedback(
                                            product.localizedName(lang),
                                          )
                                        : l10n.wishlistRemovedFeedback(
                                            product.localizedName(lang),
                                          ),
                                  );
                                },
                          onOpenCart: () => context.go(AppRoutes.cart),
                        ),
                      ),

                      // Main Product Info Body
                      SliverAppSkeletonizer(
                        enabled: isLoading,
                        sliver: SliverToBoxAdapter(
                          child: ResponsiveCenter(
                            maxWidth: 720,
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg + 4,
                              AppSpacing.lg,
                              AppSpacing.lg + 4,
                              AppSpacing.xl,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                // Category + Rating + In-Cart Chips
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.xs,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: <Widget>[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: appColors.tileSurface,
                                        borderRadius: AppRadius.pillBorder,
                                        border: Border.all(
                                          color: appColors.cardBorder,
                                        ),
                                      ),
                                      child: Text(
                                        _categoryLabel(
                                          product.categoryKey,
                                          l10n,
                                        ),
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: appColors.linkAccent,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm + 2,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: appColors.tileSurface,
                                        borderRadius: AppRadius.pillBorder,
                                        border: Border.all(
                                          color: appColors.cardBorder,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Icon(
                                            Icons.star_rounded,
                                            size: 15,
                                            color: appColors.warning,
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            product.rating.toStringAsFixed(1),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: colorScheme.onSurface,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            l10n.productDetailsReviewsCount(
                                              product.reviewCount,
                                            ),
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: appColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (product.inCartQuantity > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm + 2,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: appColors.success.withValues(
                                            alpha: 0.14,
                                          ),
                                          borderRadius: AppRadius.pillBorder,
                                        ),
                                        child: Text(
                                          l10n.productDetailsInCartCount(
                                            product.inCartQuantity,
                                          ),
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: appColors.success,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.md),

                                // Title & Subtitle
                                Text(
                                  product.localizedName(lang),
                                  style: TextStyle(
                                    fontSize: 22,
                                    height: 1.25,
                                    fontWeight: FontWeight.w800,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  product.localizedSubtitle(lang),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: appColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),

                                // Price + Old Price + Savings Pill
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.xs,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: <Widget>[
                                    Text(
                                      '${product.price} ${l10n.commonCurrency}',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                    if (product.oldPrice != null)
                                      Text(
                                        '${product.oldPrice} ${l10n.commonCurrency}',
                                        style: TextStyle(
                                          fontSize: 15,
                                          decoration:
                                              TextDecoration.lineThrough,
                                          color: appColors.textMuted,
                                        ),
                                      ),
                                    if (product.discountAmount != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: appColors.offerPillBg,
                                          borderRadius: AppRadius.pillBorder,
                                        ),
                                        child: Text(
                                          l10n.badgeSaveAmount(
                                            product.discountAmount!,
                                          ),
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: appColors.offerPillText,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.lg),

                                // 3 Freshness & Quality Guarantees
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: _GuaranteeTile(
                                        icon: Icons.ac_unit_rounded,
                                        label:
                                            l10n.productDetailsGuaranteeChilled,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: _GuaranteeTile(
                                        icon: Icons.verified_outlined,
                                        label:
                                            l10n.productDetailsGuaranteeNatural,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: _GuaranteeTile(
                                        icon: Icons.eco_outlined,
                                        label: l10n.productDetailsGuaranteeFarm,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.lg),

                                // About This Product Card
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  decoration: BoxDecoration(
                                    color: colorScheme.surface,
                                    borderRadius: AppRadius.lgBorder,
                                    border: Border.all(
                                      color: appColors.cardBorder,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        l10n.productDetailsAboutTitle,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: colorScheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Text(
                                        product.localizedDescription(lang),
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          height: 1.6,
                                          color: appColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Related Dairy Products
                                if (product.related.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: AppSpacing.xl),
                                  Text(
                                    l10n.productDetailsRelatedTitle,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  SizedBox(
                                    height: 186,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: product.related.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(width: AppSpacing.sm),
                                      itemBuilder: (context, index) {
                                        final item = product.related[index];
                                        final relHeroTag =
                                            AppHeroTags.relatedProduct(
                                              product.id,
                                              item.id,
                                            );
                                        return _RelatedProductCard(
                                          item: item,
                                          heroTag: relHeroTag,
                                          languageCode: lang,
                                          currency: l10n.commonCurrency,
                                          onTap: () {
                                            unawaited(
                                              context.push(
                                                AppRoutes.productDetailsPath(
                                                  item.id,
                                                ),
                                                extra: ProductHeroArgs(
                                                  heroTag: relHeroTag,
                                                  previewImageAsset:
                                                      item.imageAsset,
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Sticky Bottom Quantity Stepper + Add-to-Cart CTA
              AppSkeletonizer(
                enabled: isLoading,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg + 4,
                    AppSpacing.md,
                    AppSpacing.lg + 4,
                    AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    border: Border(
                      top: BorderSide(color: appColors.cardBorder),
                    ),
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
                    child: ResponsiveCenter(
                      maxWidth: 720,
                      child: Row(
                        children: <Widget>[
                          // Quantity Stepper
                          Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: appColors.tileSurface,
                              borderRadius: AppRadius.mdBorder,
                              border: Border.all(color: appColors.cardBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                IconButton(
                                  key: const Key('product_qty_decrement'),
                                  onPressed: isLoading || state.quantity <= 1
                                      ? null
                                      : () {
                                          unawaited(
                                            HapticFeedback.selectionClick(),
                                          );
                                          context
                                              .read<ProductDetailsCubit>()
                                              .decrementQuantity();
                                        },
                                  icon: Icon(
                                    Icons.remove_rounded,
                                    size: 18,
                                    color: state.quantity > 1
                                        ? colorScheme.onSurface
                                        : appColors.textMuted,
                                  ),
                                ),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minWidth: 26,
                                  ),
                                  child: Text(
                                    '${state.quantity}',
                                    key: const Key('product_qty_value'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  key: const Key('product_qty_increment'),
                                  onPressed: isLoading || state.quantity >= 20
                                      ? null
                                      : () {
                                          unawaited(
                                            HapticFeedback.selectionClick(),
                                          );
                                          context
                                              .read<ProductDetailsCubit>()
                                              .incrementQuantity();
                                        },
                                  icon: Icon(
                                    Icons.add_rounded,
                                    size: 18,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          // Add to Cart Primary CTA
                          Expanded(
                            child: AppButton(
                              key: const Key('product_add_to_cart_cta'),
                              label:
                                  '${l10n.productDetailsAddToCart} • ${isLoading ? product.price : state.lineTotal} ${l10n.commonCurrency}',
                              isLoading: state.isAddingToCart,
                              trailingIcon: Icons.add_shopping_cart_rounded,
                              onPressed: isLoading
                                  ? null
                                  : () async {
                                      FlyToCartAnimation.launch(
                                        context,
                                        sourceKey: _heroImageKey,
                                        targetKey: _cartIconKey,
                                        imageAsset: product.imageAsset,
                                      );
                                      final qty = state.quantity;
                                      final ok = await context
                                          .read<ProductDetailsCubit>()
                                          .addToCart();
                                      if (!ok || !context.mounted) return;
                                      unawaited(HapticFeedback.mediumImpact());
                                      AppFeedback.showSuccess(
                                        context,
                                        l10n.productDetailsAddedQty(
                                          qty,
                                          product.localizedName(lang),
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
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProductHeroHeader extends StatelessWidget {
  const _ProductHeroHeader({
    required this.product,
    required this.heroTag,
    required this.imageAsset,
    required this.heroImageKey,
    required this.cartIconKey,
    required this.badgeLabel,
    required this.badgeColor,
    required this.semanticLabel,
    required this.onBack,
    required this.onToggleWishlist,
    required this.onOpenCart,
  });

  final ProductDetail product;
  final String heroTag;
  final String imageAsset;
  final GlobalKey heroImageKey;
  final GlobalKey cartIconKey;
  final String badgeLabel;
  final Color badgeColor;
  final String semanticLabel;
  final VoidCallback onBack;
  final VoidCallback? onToggleWishlist;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final topInset = MediaQuery.paddingOf(context).top;

    return Container(
      key: heroImageKey,
      height: 290 + topInset,
      decoration: BoxDecoration(
        color: appColors.tileSurface,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Hero(
            tag: heroTag,
            flightShuttleBuilder: AppHeroTags.roundedFlightShuttle,
            child: Image.asset(
              imageAsset,
              fit: BoxFit.cover,
              cacheWidth: 900,
              semanticLabel: semanticLabel,
            ),
          ),
          // Top subtle gradient for floating buttons legibility
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: topInset + 84,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    colorScheme.scrim.withValues(alpha: 0.45),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Top Floating Bar (Back + Wishlist + Cart with live badge)
          Positioned(
            top: topInset + AppSpacing.sm,
            left: AppSpacing.md,
            right: AppSpacing.md,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                _CircleActionButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: onBack,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _CircleActionButton(
                      key: const Key('product_details_wishlist_btn'),
                      icon: product.isWishlisted
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: product.isWishlisted
                          ? appColors.badgeDiscount
                          : null,
                      onTap: onToggleWishlist,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    BlocBuilder<CartBadgeCubit, int>(
                      builder: (context, cartCount) {
                        return CartBounceTarget(
                          key: cartIconKey,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: <Widget>[
                              _CircleActionButton(
                                icon: Icons.shopping_cart_outlined,
                                onTap: onOpenCart,
                              ),
                              if (cartCount > 0)
                                PositionedDirectional(
                                  top: 2,
                                  end: 2,
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minWidth: 18,
                                      minHeight: 18,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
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
                                      cartCount > 99 ? '99+' : '$cartCount',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: appColors.onBanner,
                                        height: 1,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Bottom-Start Freshness / Discount Badge
          PositionedDirectional(
            bottom: AppSpacing.md,
            start: AppSpacing.lg,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: AppRadius.pillBorder,
              ),
              child: Text(
                badgeLabel,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: appColors.onBanner,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.icon,
    this.iconColor,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final Color? iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Material(
      color: colorScheme.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: AnimatedSwitcher(
            duration: AppDurations.fast,
            child: Icon(
              icon,
              key: ValueKey<IconData>(icon),
              size: 21,
              color: iconColor ?? colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _GuaranteeTile extends StatelessWidget {
  const _GuaranteeTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs + 2,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: appColors.cardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 20, color: colorScheme.primary),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: appColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RelatedProductCard extends StatelessWidget {
  const _RelatedProductCard({
    required this.item,
    required this.heroTag,
    required this.languageCode,
    required this.currency,
    required this.onTap,
  });

  final RelatedProduct item;
  final String heroTag;
  final String languageCode;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return SizedBox(
      width: 146,
      child: Material(
        color: colorScheme.surface,
        borderRadius: AppRadius.mdBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: AppRadius.mdBorder,
              border: Border.all(color: appColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: ClipRRect(
                    borderRadius: AppRadius.smBorder,
                    child: Hero(
                      tag: heroTag,
                      flightShuttleBuilder: AppHeroTags.roundedFlightShuttle,
                      child: Image.asset(
                        item.imageAsset,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        cacheWidth: 280,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs + 2),
                Text(
                  item.localizedName(languageCode),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        '${item.price} $currency',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: appColors.warning,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          item.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: appColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
