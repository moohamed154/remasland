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
  });

  final String id;
  final HomeProductKey key;
  final int price;
  final ProductBadgeType badgeType;
  final String emoji;
  final int? discountAmount;
  final String? imageAsset;

  @override
  List<Object?> get props => <Object?>[
    id,
    key,
    price,
    badgeType,
    emoji,
    discountAmount,
    imageAsset,
  ];
}
