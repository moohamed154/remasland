import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_hero_tags.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/features/cart/domain/entities/cart_item.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Cart item row card matching Figma `1:1415` (Light) & `1:2225` (Dark).
class CartItemCard extends StatelessWidget {
  const CartItemCard({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    this.heroTag,
    this.onTap,
    super.key,
  });

  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;
  final String? heroTag;
  final VoidCallback? onTap;

  static String localizedTitle(CartProductKey key, AppLocalizations l10n) {
    return switch (key) {
      CartProductKey.fullCreamMilk => l10n.cartMilkName,
      CartProductKey.naturalFeta => l10n.cartFetaName,
      CartProductKey.baladiButter => l10n.cartButterName,
    };
  }

  static String localizedSubtitle(CartProductKey key, AppLocalizations l10n) {
    return switch (key) {
      CartProductKey.fullCreamMilk => l10n.cartMilkSub,
      CartProductKey.naturalFeta => l10n.cartFetaSub,
      CartProductKey.baladiButter => l10n.cartButterSub,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    final title = localizedTitle(item.key, l10n);
    final subtitle = localizedSubtitle(item.key, l10n);
    final badgeLabel = switch (item.badgeType) {
      CartBadgeType.fresh => l10n.badgeFresh,
      CartBadgeType.natural => l10n.homeNaturalBadge,
      CartBadgeType.baladi => l10n.badgeBaladi,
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Product Thumbnail + Corner Badge
              SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  children: <Widget>[
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: appColors.tileSurfaceAlt,
                        borderRadius: AppRadius.mdBorder,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: item.imageAsset != null
                          ? (heroTag != null
                                ? Hero(
                                    tag: heroTag!,
                                    flightShuttleBuilder:
                                        AppHeroTags.roundedFlightShuttle,
                                    child: Image.asset(
                                      item.imageAsset!,
                                      fit: BoxFit.cover,
                                      cacheWidth: 240,
                                      semanticLabel: title,
                                    ),
                                  )
                                : Image.asset(
                                    item.imageAsset!,
                                    fit: BoxFit.cover,
                                    cacheWidth: 240,
                                    semanticLabel: title,
                                  ))
                          : Icon(
                              Icons.local_drink_outlined,
                              color: appColors.textMuted,
                            ),
                    ),
                    PositionedDirectional(
                      top: 4,
                      start: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.isDarkMode
                              ? appColors.bannerStart
                              : colorScheme.primary,
                          borderRadius: AppRadius.xsBorder,
                        ),
                        child: Text(
                          badgeLabel,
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
              // Details + Price + Stepper
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: appColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.cartRemoveItem,
                          onPressed: onRemove,
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: appColors.textMuted,
                          ),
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
                            spacing: 4,
                            children: <Widget>[
                              Text(
                                '${item.lineTotal} ${l10n.commonCurrency}',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              if (item.quantity > 1)
                                Text(
                                  l10n.cartUnitPrice(item.unitPrice),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: appColors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        // Quantity Stepper (+ / qty / -)
                        Container(
                          decoration: BoxDecoration(
                            color: appColors.tileSurfaceAlt,
                            borderRadius: AppRadius.smBorder,
                            border: Border.all(color: appColors.cardBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              _StepperButton(
                                icon: Icons.remove,
                                tooltip: l10n.cartDecreaseQty,
                                onTap: onDecrement,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                ),
                                child: Text(
                                  '${item.quantity}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              _StepperButton(
                                icon: Icons.add,
                                tooltip: l10n.cartIncreaseQty,
                                onTap: onIncrement,
                              ),
                            ],
                          ),
                        ),
                      ],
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

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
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
          width: 32,
          height: 32,
          child: Icon(icon, size: 16, color: context.colorScheme.onSurface),
        ),
      ),
    );
  }
}
