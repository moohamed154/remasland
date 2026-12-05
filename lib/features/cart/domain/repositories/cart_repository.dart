import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/cart/domain/entities/cart_item.dart';

/// Pure Dart domain contract for Cart operations.
abstract interface class CartRepository {
  Future<Result<List<CartItem>>> fetchCartItems({
    Object? cancelToken,
    bool forceRefresh = false,
  });

  Future<Result<List<CartItem>>> updateQuantity({
    required String itemId,
    required int quantity,
  });

  Future<Result<List<CartItem>>> removeItem(String itemId);

  Future<Result<List<CartItem>>> clearCart();
}
