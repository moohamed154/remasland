import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_hero_tags.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/fly_to_cart_animation.dart';
import 'package:remas_land/features/wishlist/domain/entities/wishlist_item.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Detailed Wishlist product card matching Figma `1:230` (Light) & `1:3643` (Dark).
class WishlistItemCard extends StatefulWidget {
  const WishlistItemCard({
    required this.item,
    required this.onRemove,
    required this.onAddToCart,
    this.heroTag,
    this.onTap,
    super.key,
  });

  final WishlistItem item;
  final VoidCallback onRemove;
  final VoidCallback onAddToCart;
  final String? heroTag;
  final VoidCallback? onTap;

  static String localizedTitle(WishlistProductKey key, AppLocalizations l10n) {
    return switch (key) {
      WishlistProductKey.baramiliCheese => l10n.wishlistBaramiliName,
      WishlistProductKey.pasteurizedMilk => l10n.wishlistMilkName,
      WishlistProductKey.baladiGhee => l10n.wishlistGheeName,
      WishlistProductKey.naturalYogurt => l10n.wishlistYogurtName,
      WishlistProductKey.baladiCream => l10n.wishlistCreamName,
    };
  }

  static String localizedSubtitle(
    WishlistProductKey key,
    AppLocalizations l10n,
  ) {
    return switch (key) {
      WishlistProductKey.baramiliCheese => l10n.wishlistBaramiliSub,
      WishlistProductKey.pasteurizedMilk => l10n.wishlistMilkSub,
      WishlistProductKey.baladiGhee => l10n.wishlistGheeSub,
      WishlistProductKey.naturalYogurt => l10n.wishlistYogurtSub,
      WishlistProductKey.baladiCream => l10n.wishlistCreamSub,
    };
  }

  static (String, IconData) localizedHighlight(
    WishlistProductKey key,
    AppLocalizations l10n,
  ) {
    return switch (key) {
      WishlistProductKey.baramiliCheese => (
        l10n.wishlistBaramiliNote,
        Icons.local_shipping_outlined,
      ),
      WishlistProductKey.pasteurizedMilk => (
        l10n.wishlistMilkNote,
        Icons.verified_outlined,
      ),
      WishlistProductKey.baladiGhee => (
        l10n.wishlistGheeNote,
        Icons.workspace_premium_outlined,
      ),
      WishlistProductKey.naturalYogurt => (
        l10n.wishlistYogurtNote,
        Icons.health_and_safety_outlined,
      ),
      WishlistProductKey.baladiCream => (
        l10n.wishlistCreamNote,
        Icons.eco_outlined,
      ),
    };
  }

  @override
  State<WishlistItemCard> createState() => _WishlistItemCardState();
}

class _WishlistItemCardState extends State<WishlistItemCard> {
  final GlobalKey _imageKey = GlobalKey();

  void _handleAddToCart() {
    FlyToCartAnimation.launch(
      context,
      sourceKey: _imageKey,
      imageAsset: widget.item.imageAsset,
    );
    widget.onAddToCart();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final heroTag = widget.heroTag;
    final onTap = widget.onTap;
    final onRemove = widget.onRemove;
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    final lang = Localizations.localeOf(context).languageCode;
    final title =
        item.customName(lang) ??
        WishlistItemCard.localizedTitle(item.key, l10n);
    final subtitle =
        item.customSubtitle(lang) ??
        WishlistItemCard.localizedSubtitle(item.key, l10n);
    final (highlightText, highlightIcon) = WishlistItemCard.localizedHighlight(
      item.key,
      l10n,
    );

    final (stockLabel, stockColor) = switch (item.stockTag) {
      WishlistStockTag.inStock => (l10n.wishlistInStock, appColors.success),
      WishlistStockTag.natural => (l10n.homeNaturalBadge, appColors.success),
      WishlistStockTag.limited => (
        l10n.wishlistLimitedStock,
        appColors.warning,
      ),
      WishlistStockTag.readyToShip => (
        l10n.wishlistReadyToShip,
        appColors.success,
      ),
    };

    final (overlayLabel, overlayColor) = switch (item.overlayBadge) {
      WishlistOverlayBadge.none => (null, Colors.transparent),
      WishlistOverlayBadge.discount => (
        l10n.badgeSaveAmount(item.discountAmount ?? 10),
        appColors.badgeDiscount,
      ),
      WishlistOverlayBadge.freshToday => (
        l10n.wishlistFreshToday,
        appColors.badgeFresh,
      ),
      WishlistOverlayBadge.mostPopular => (
        l10n.wishlistMostPopular,
        appColors.badgeBaladi,
      ),
    };

    return Material(
      color: colorScheme.surface,
      borderRadius: AppRadius.lgBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgBorder,
            border: Border.all(color: appColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Real Product Photo + Optional Corner Badge
                  SizedBox(
                    width: 92,
                    height: 92,
                    child: Stack(
                      children: <Widget>[
                        Container(
                          key: _imageKey,
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            color: appColors.tileSurfaceAlt,
                            borderRadius: AppRadius.mdBorder,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: heroTag != null
                              ? Hero(
                                  tag: heroTag,
                                  flightShuttleBuilder:
                                      AppHeroTags.roundedFlightShuttle,
                                  child: Image.asset(
                                    item.imageAsset,
                                    fit: BoxFit.cover,
                                    cacheWidth: 260,
                                    semanticLabel: title,
                                  ),
                                )
                              : Image.asset(
                                  item.imageAsset,
                                  fit: BoxFit.cover,
                                  cacheWidth: 260,
                                  semanticLabel: title,
                                ),
                        ),
                        if (overlayLabel != null)
                          PositionedDirectional(
                            top: 6,
                            start: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: overlayColor,
                                borderRadius: AppRadius.pillBorder,
                              ),
                              child: Text(
                                overlayLabel,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: appColors.onBanner,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  // Title, Rating, Price & Stock Pill
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.wishlistRemove,
                              onPressed: onRemove,
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              icon: Icon(
                                Icons.favorite,
                                size: 20,
                                color: appColors.badgeDiscount,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          children: <Widget>[
                            Text(
                              subtitle,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: appColors.textMuted,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: appColors.badgeBaladi,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${item.rating.toStringAsFixed(1)} (${item.reviewCount})',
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
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Flexible(
                              child: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 6,
                                children: <Widget>[
                                  Text(
                                    '${item.price} ${l10n.commonCurrency}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                  if (item.oldPrice != null)
                                    Text(
                                      '${item.oldPrice} ${l10n.commonCurrency}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        decoration: TextDecoration.lineThrough,
                                        color: appColors.textMuted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: stockColor.withValues(alpha: 0.14),
                                borderRadius: AppRadius.smBorder,
                              ),
                              child: Text(
                                stockLabel,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: stockColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              // Bottom Highlight + Add to Cart Strip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: appColors.tileSurfaceAlt,
                  borderRadius: AppRadius.mdBorder,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            highlightIcon,
                            size: 16,
                            color: appColors.linkAccent,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              highlightText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: appColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton.icon(
                      onPressed: _handleAddToCart,
                      icon: const Icon(Icons.add_shopping_cart, size: 15),
                      label: Text(
                        l10n.wishlistAddToCart,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.smBorder,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
