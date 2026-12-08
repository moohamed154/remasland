import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';

/// Centralized, collision-free Hero tags across Remas Land's navigation tree.
///
/// Because `StatefulShellRoute.indexedStack` keeps all 5 tab branches mounted
/// simultaneously, tags are namespaced by origin surface (`home`, `cat`,
/// `wishlist`, `related`) so duplicate-tag exceptions can never occur.
abstract final class AppHeroTags {
  static const String brandLogo = 'hero_remas_brand_logo';

  static String homeProduct(String productId) => 'hero_home_product_$productId';

  static String categoryProduct(String categoryKey, String productId) =>
      'hero_cat_${categoryKey}_product_$productId';

  static String wishlistProduct(String itemId) =>
      'hero_wishlist_product_$itemId';

  static String cartProduct(String itemId) => 'hero_cart_product_$itemId';

  static String relatedProduct(String parentId, String relatedId) =>
      'hero_rel_${parentId}_product_$relatedId';

  static String productFallback(String productId) =>
      'hero_product_fallback_$productId';

  static String categoryIcon(String categoryKey) =>
      'hero_cat_icon_$categoryKey';

  static String homeCategoryIcon(String categoryKey) =>
      'hero_home_cat_icon_$categoryKey';

  static String homeQuickActionIcon(String categoryKey) =>
      'hero_home_qa_icon_$categoryKey';

  /// Keeps rounded corners smoothly clipped during image Hero flight.
  static Widget roundedFlightShuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection flightDirection,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final target = flightDirection == HeroFlightDirection.push
        ? toHeroContext.widget
        : fromHeroContext.widget;
    return ClipRRect(borderRadius: AppRadius.lgBorder, child: target);
  }
}

/// Optional route `extra` carrying the source Hero tag + immediate preview asset
/// so `ProductDetailsScreen` flies the exact tapped image with zero flicker.
class ProductHeroArgs {
  const ProductHeroArgs({required this.heroTag, this.previewImageAsset});

  final String heroTag;
  final String? previewImageAsset;
}

/// Optional route `extra` carrying the source category icon Hero tag + SVG asset.
class CategoryHeroArgs {
  const CategoryHeroArgs({required this.heroTag, required this.iconAsset});

  final String heroTag;
  final String iconAsset;
}
