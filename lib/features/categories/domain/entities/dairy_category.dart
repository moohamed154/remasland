import 'package:equatable/equatable.dart';

enum DairyCategoryKey {
  freshMilk,
  artisanCheese,
  yogurtRayeb,
  creamButter,
  juicesCocktails,
  valueBoxes,
}

/// Pure Dart domain entity representing a main Remas Land product category.
class DairyCategory extends Equatable {
  const DairyCategory({
    required this.id,
    required this.key,
    required this.itemCount,
    required this.iconAsset,
    this.imageAsset,
    this.isBundleOffer = false,
  });

  final String id;
  final DairyCategoryKey key;
  final int itemCount;
  final String iconAsset;
  final String? imageAsset;
  final bool isBundleOffer;

  @override
  List<Object?> get props => <Object?>[
    id,
    key,
    itemCount,
    iconAsset,
    imageAsset,
    isBundleOffer,
  ];
}
