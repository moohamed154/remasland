import 'package:equatable/equatable.dart';

enum CartSectionKey { milk, cheese, butter }

enum CartProductKey { fullCreamMilk, naturalFeta, baladiButter }

enum CartBadgeType { fresh, natural, baladi }

/// Pure Dart domain entity representing an item in the shopping cart.
class CartItem extends Equatable {
  const CartItem({
    required this.id,
    required this.key,
    required this.section,
    required this.unitPrice,
    required this.quantity,
    required this.badgeType,
    this.imageAsset,
  });

  final String id;
  final CartProductKey key;
  final CartSectionKey section;
  final int unitPrice;
  final int quantity;
  final CartBadgeType badgeType;
  final String? imageAsset;

  /// Lightweight placeholders used ONLY while loading inside `AppSkeletonizer`.
  static const List<CartItem> placeholders = <CartItem>[
    CartItem(
      id: 'placeholder_1',
      key: CartProductKey.fullCreamMilk,
      section: CartSectionKey.milk,
      unitPrice: 42,
      quantity: 2,
      badgeType: CartBadgeType.fresh,
      imageAsset: 'assets/images/cat_fresh_milk.png',
    ),
    CartItem(
      id: 'placeholder_2',
      key: CartProductKey.naturalFeta,
      section: CartSectionKey.cheese,
      unitPrice: 68,
      quantity: 1,
      badgeType: CartBadgeType.natural,
      imageAsset: 'assets/images/prod_feta_cheese.png',
    ),
    CartItem(
      id: 'placeholder_3',
      key: CartProductKey.baladiButter,
      section: CartSectionKey.butter,
      unitPrice: 240,
      quantity: 1,
      badgeType: CartBadgeType.baladi,
      imageAsset: 'assets/images/prod_baladi_butter.png',
    ),
  ];

  int get lineTotal => unitPrice * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      id: id,
      key: key,
      section: section,
      unitPrice: unitPrice,
      quantity: quantity ?? this.quantity,
      badgeType: badgeType,
      imageAsset: imageAsset,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    key,
    section,
    unitPrice,
    quantity,
    badgeType,
    imageAsset,
  ];
}
