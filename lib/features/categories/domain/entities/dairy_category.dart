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

  /// Lightweight placeholder used ONLY while loading inside `AppSkeletonizer`.
  static const DairyCategory placeholder = DairyCategory(
    id: 'placeholder',
    key: DairyCategoryKey.freshMilk,
    itemCount: 12,
    iconAsset: 'assets/icons/ic_cat_milk_drop.svg',
    imageAsset: 'assets/images/cat_fresh_milk.png',
  );

  static const List<DairyCategory> placeholders = <DairyCategory>[
    placeholder,
    placeholder,
    placeholder,
    placeholder,
    placeholder,
    placeholder,
  ];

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
