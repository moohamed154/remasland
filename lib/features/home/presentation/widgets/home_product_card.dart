import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_hero_tags.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/fly_to_cart_animation.dart';
import 'package:remas_land/features/home/domain/entities/home_product.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Featured dairy product card matching Figma `1:954`.
class HomeProductCard extends StatefulWidget {
  const HomeProductCard({
    required this.product,
    required this.onAddToCart,
    this.heroTag,
    this.onTap,
    this.onToggleWishlist,
    super.key,
  });

  final HomeProduct product;
  final VoidCallback onAddToCart;
  final String? heroTag;
  final VoidCallback? onTap;
  final VoidCallback? onToggleWishlist;

  static String localizedTitle(HomeProductKey key, AppLocalizations l10n) {
    return switch (key) {
      HomeProductKey.fullCreamMilk => l10n.prodFullCreamMilk,
      HomeProductKey.premiumFeta => l10n.prodPremiumFeta,
      HomeProductKey.farmButter => l10n.prodFarmButter,
      HomeProductKey.baladiCream => l10n.prodBaladiCream,
    };
  }

  static String localizedSubtitle(HomeProductKey key, AppLocalizations l10n) {
    return switch (key) {
      HomeProductKey.fullCreamMilk => l10n.prodFullCreamMilkSub,
      HomeProductKey.premiumFeta => l10n.prodPremiumFetaSub,
      HomeProductKey.farmButter => l10n.prodFarmButterSub,
      HomeProductKey.baladiCream => l10n.prodBaladiCreamSub,
    };
  }

  @override
  State<HomeProductCard> createState() => _HomeProductCardState();
}

class _HomeProductCardState extends State<HomeProductCard> {
  final GlobalKey _imageKey = GlobalKey();

  void _handleAddToCart() {
    FlyToCartAnimation.launch(
      context,
      sourceKey: _imageKey,
      imageAsset: widget.product.imageAsset,
    );
    widget.onAddToCart();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final heroTag = widget.heroTag;
    final onTap = widget.onTap;
    final onToggleWishlist = widget.onToggleWishlist;
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    final title = HomeProductCard.localizedTitle(product.key, l10n);
    final subtitle = HomeProductCard.localizedSubtitle(product.key, l10n);
    final (badgeLabel, badgeColor) = switch (product.badgeType) {
      ProductBadgeType.fresh => (l10n.badgeFresh, appColors.badgeFresh),
      ProductBadgeType.discount => (
        l10n.badgeSaveAmount(product.discountAmount ?? 10),
        appColors.badgeDiscount,
      ),
      ProductBadgeType.baladi => (l10n.badgeBaladi, appColors.badgeBaladi),
    };

    return Material(
      color: colorScheme.surface,
      borderRadius: AppRadius.lgBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md - 1),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgBorder,
            border: Border.all(color: appColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Visual preview box + corner badge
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
                      clipBehavior: Clip.antiAlias,
                      alignment: Alignment.center,
                      child: product.imageAsset != null
                          ? (heroTag != null
                                ? Hero(
                                    tag: heroTag,
                                    flightShuttleBuilder:
                                        AppHeroTags.roundedFlightShuttle,
                                    child: Image.asset(
                                      product.imageAsset!,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      cacheWidth: 320,
                                      semanticLabel: title,
                                    ),
                                  )
                                : Image.asset(
                                    product.imageAsset!,
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                    cacheWidth: 320,
                                    semanticLabel: title,
                                  ))
                          : Text(
                              product.emoji,
                              style: const TextStyle(fontSize: 36),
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
                    if (onToggleWishlist != null)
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
                                padding: const EdgeInsets.all(5),
                                child: Icon(
                                  product.isWishlisted
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 17,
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
              const SizedBox(height: AppSpacing.sm),
              Divider(height: 1, color: appColors.cardBorder),
              const SizedBox(height: AppSpacing.xs + 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          TextSpan(
                            text: '${product.price} ',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          TextSpan(
                            text: l10n.commonCurrency,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: appColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Material(
                    color: colorScheme.primary,
                    borderRadius: AppRadius.smBorder,
                    child: InkWell(
                      onTap: _handleAddToCart,
                      borderRadius: AppRadius.smBorder,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm + 2,
                          vertical: 5,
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
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
