import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/cart/domain/entities/cart_item.dart';
import 'package:remas_land/features/cart/domain/repositories/cart_repository.dart';

/// Concrete [CartRepository] seeded with the 3 Figma dairy cart items
/// until the backend `/cart` endpoint is wired via `ApiClient`.
class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl();

  static const List<CartItem> _initialItems = <CartItem>[
    CartItem(
      id: 'cart_milk',
      key: CartProductKey.fullCreamMilk,
      section: CartSectionKey.milk,
      unitPrice: 42,
      quantity: 2,
      badgeType: CartBadgeType.fresh,
      imageAsset: AppAssets.catFreshMilk,
    ),
    CartItem(
      id: 'cart_feta',
      key: CartProductKey.naturalFeta,
      section: CartSectionKey.cheese,
      unitPrice: 68,
      quantity: 1,
      badgeType: CartBadgeType.natural,
      imageAsset: AppAssets.prodFetaCheese,
    ),
    CartItem(
      id: 'cart_butter',
      key: CartProductKey.baladiButter,
      section: CartSectionKey.butter,
      unitPrice: 240,
      quantity: 1,
      badgeType: CartBadgeType.baladi,
      imageAsset: AppAssets.prodBaladiButter,
    ),
  ];

  @override
  Future<Result<List<CartItem>>> fetchCartItems({Object? cancelToken}) async {
    return const Success<List<CartItem>>(_initialItems);
  }
}
