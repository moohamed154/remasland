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
