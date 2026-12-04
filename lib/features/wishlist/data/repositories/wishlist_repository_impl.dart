import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/wishlist/domain/entities/wishlist_item.dart';
import 'package:remas_land/features/wishlist/domain/repositories/wishlist_repository.dart';

/// Concrete [WishlistRepository] seeded with the 5 Figma wishlist items
/// until the backend `/wishlist` endpoint is wired via `ApiClient`.
class WishlistRepositoryImpl implements WishlistRepository {
  const WishlistRepositoryImpl();

  static const List<WishlistItem> _items = <WishlistItem>[
    WishlistItem(
      id: 'wish_baramili',
      key: WishlistProductKey.baramiliCheese,
      category: WishlistFilter.cheese,
      price: 75,
      oldPrice: 85,
      discountAmount: 10,
      rating: 4.9,
      reviewCount: 128,
      stockTag: WishlistStockTag.inStock,
      overlayBadge: WishlistOverlayBadge.discount,
      imageAsset: AppAssets.prodBaramiliCheese,
    ),
    WishlistItem(
      id: 'wish_milk',
      key: WishlistProductKey.pasteurizedMilk,
      category: WishlistFilter.milkAndCream,
      price: 44,
      rating: 4.8,
      reviewCount: 210,
      stockTag: WishlistStockTag.natural,
      overlayBadge: WishlistOverlayBadge.freshToday,
      imageAsset: AppAssets.prodPasteurizedMilk,
    ),
    WishlistItem(
      id: 'wish_ghee',
      key: WishlistProductKey.baladiGhee,
      category: WishlistFilter.cheese,
      price: 320,
      rating: 5,
      reviewCount: 340,
      stockTag: WishlistStockTag.limited,
      overlayBadge: WishlistOverlayBadge.mostPopular,
      imageAsset: AppAssets.prodBaladiGhee,
    ),
    WishlistItem(
      id: 'wish_yogurt',
      key: WishlistProductKey.naturalYogurt,
      category: WishlistFilter.milkAndCream,
      price: 60,
      rating: 4.7,
      reviewCount: 88,
      stockTag: WishlistStockTag.inStock,
      imageAsset: AppAssets.prodNaturalYogurt,
    ),
    WishlistItem(
      id: 'wish_cream',
      key: WishlistProductKey.baladiCream,
      category: WishlistFilter.milkAndCream,
      price: 45,
      rating: 4.9,
      reviewCount: 96,
      stockTag: WishlistStockTag.readyToShip,
      imageAsset: AppAssets.prodBaladiCream,
    ),
  ];

  @override
  Future<Result<List<WishlistItem>>> fetchWishlist({
    Object? cancelToken,
  }) async {
    return const Success<List<WishlistItem>>(_items);
  }
}
