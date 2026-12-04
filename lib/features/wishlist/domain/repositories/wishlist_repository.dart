import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/wishlist/domain/entities/wishlist_item.dart';

/// Pure Dart domain contract for Wishlist data.
abstract interface class WishlistRepository {
  Future<Result<List<WishlistItem>>> fetchWishlist({
    Object? cancelToken,
    bool forceRefresh = false,
  });

  Future<Result<List<WishlistItem>>> removeItem(String itemId);

  Future<Result<int>> addItemToCart(WishlistItem item);

  Future<Result<int>> moveAllToCart();
}
