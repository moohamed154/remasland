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
    this.nameEn,
    this.nameAr,
    this.subtitleEn,
    this.subtitleAr,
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
  final String? nameEn;
  final String? nameAr;
  final String? subtitleEn;
  final String? subtitleAr;

  String? customName(String languageCode) {
    final value = languageCode == 'ar' ? nameAr : nameEn;
    return (value == null || value.trim().isEmpty) ? null : value.trim();
  }

  String? customSubtitle(String languageCode) {
    final value = languageCode == 'ar' ? subtitleAr : subtitleEn;
    return (value == null || value.trim().isEmpty) ? null : value.trim();
  }

  bool get isOffer => oldPrice != null || discountAmount != null;

  /// Lightweight placeholders used ONLY while loading inside `AppSkeletonizer`.
  static const List<WishlistItem> placeholders = <WishlistItem>[
    WishlistItem(
      id: 'placeholder_1',
      key: WishlistProductKey.baramiliCheese,
      category: WishlistFilter.cheese,
      price: 75,
      rating: 4.9,
      reviewCount: 128,
      stockTag: WishlistStockTag.inStock,
      imageAsset: 'assets/images/prod_baramili_cheese.png',
    ),
    WishlistItem(
      id: 'placeholder_2',
      key: WishlistProductKey.pasteurizedMilk,
      category: WishlistFilter.milkAndCream,
      price: 44,
      rating: 4.8,
      reviewCount: 210,
      stockTag: WishlistStockTag.natural,
      imageAsset: 'assets/images/prod_pasteurized_milk.png',
    ),
    WishlistItem(
      id: 'placeholder_3',
      key: WishlistProductKey.baladiGhee,
      category: WishlistFilter.cheese,
      price: 320,
      rating: 5,
      reviewCount: 340,
      stockTag: WishlistStockTag.limited,
      imageAsset: 'assets/images/prod_baladi_ghee.png',
    ),
  ];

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
    nameEn,
    nameAr,
    subtitleEn,
    subtitleAr,
  ];
}
