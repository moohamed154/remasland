import 'package:equatable/equatable.dart';

enum WishlistFilter { all, cheese, milkAndCream, offers }

enum WishlistProductKey {
  baramiliCheese,
  pasteurizedMilk,
  baladiGhee,
  naturalYogurt,
  baladiCream,
}

enum WishlistStockTag { inStock, natural, limited, readyToShip }

enum WishlistOverlayBadge { none, discount, freshToday, mostPopular }

/// Pure Dart domain entity representing a saved wishlist product.
class WishlistItem extends Equatable {
  const WishlistItem({
    required this.id,
    required this.key,
    required this.category,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.stockTag,
    required this.imageAsset,
    this.oldPrice,
    this.discountAmount,
    this.overlayBadge = WishlistOverlayBadge.none,
  });

  final String id;
  final WishlistProductKey key;
  final WishlistFilter category;
  final int price;
  final int? oldPrice;
  final int? discountAmount;
  final double rating;
  final int reviewCount;
  final WishlistStockTag stockTag;
  final WishlistOverlayBadge overlayBadge;
  final String imageAsset;

  bool get isOffer => oldPrice != null || discountAmount != null;

  @override
  List<Object?> get props => <Object?>[
    id,
    key,
    category,
    price,
    oldPrice,
    discountAmount,
    rating,
    reviewCount,
    stockTag,
    overlayBadge,
    imageAsset,
  ];
}
