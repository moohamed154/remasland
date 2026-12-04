import 'package:equatable/equatable.dart';

enum ProductBadgeType { fresh, discount, baladi }

enum HomeProductKey { fullCreamMilk, premiumFeta, farmButter, baladiCream }

/// Pure Dart domain entity representing a featured Remas Land dairy product.
class HomeProduct extends Equatable {
  const HomeProduct({
    required this.id,
    required this.key,
    required this.price,
    required this.badgeType,
    required this.emoji,
    this.discountAmount,
    this.imageAsset,
    this.imageKey,
    this.isWishlisted = false,
  });

  final String id;
  final HomeProductKey key;
  final int price;
  final ProductBadgeType badgeType;
  final String emoji;
  final int? discountAmount;
  final String? imageAsset;
  final String? imageKey;
  final bool isWishlisted;

  /// Lightweight placeholder used ONLY while loading inside `AppSkeletonizer`.
  static const HomeProduct placeholder = HomeProduct(
    id: 'placeholder',
    key: HomeProductKey.fullCreamMilk,
    price: 42,
    badgeType: ProductBadgeType.fresh,
    emoji: '🥛',
    imageAsset: 'assets/images/cat_fresh_milk.png',
  );

  static const List<HomeProduct> placeholders = <HomeProduct>[
    placeholder,
    placeholder,
    placeholder,
    placeholder,
  ];

  HomeProduct copyWith({bool? isWishlisted}) {
    return HomeProduct(
      id: id,
      key: key,
      price: price,
      badgeType: badgeType,
      emoji: emoji,
      discountAmount: discountAmount,
      imageAsset: imageAsset,
      imageKey: imageKey,
      isWishlisted: isWishlisted ?? this.isWishlisted,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    key,
    price,
    badgeType,
    emoji,
    discountAmount,
    imageAsset,
    imageKey,
    isWishlisted,
  ];
}
