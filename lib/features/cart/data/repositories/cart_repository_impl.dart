import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/features/cart/domain/entities/cart_item.dart';
import 'package:remas_land/features/cart/domain/repositories/cart_repository.dart';

/// Concrete [CartRepository] synced with the live Express + SQLite Cart API.
class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<List<CartItem>>> fetchCartItems({
    Object? cancelToken,
    bool forceRefresh = false,
  }) {
    return safeApiCall<List<CartItem>>(() async {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.cart,
        cancelToken: cancelToken is CancelToken ? cancelToken : null,
        forceRefresh: forceRefresh,
      );
      return _parseList(response.data);
    });
  }

  @override
  Future<Result<List<CartItem>>> updateQuantity({
    required String itemId,
    required int quantity,
  }) {
    return safeApiCall<List<CartItem>>(() async {
      final response = await _apiClient.patch<Map<String, dynamic>>(
        ApiEndpoints.cartItem(itemId),
        data: <String, dynamic>{'quantity': quantity},
      );
      return _parseList(response.data);
    });
  }

  @override
  Future<Result<List<CartItem>>> removeItem(String itemId) {
    return safeApiCall<List<CartItem>>(() async {
      final response = await _apiClient.delete<Map<String, dynamic>>(
        ApiEndpoints.cartItem(itemId),
      );
      return _parseList(response.data);
    });
  }

  @override
  Future<Result<List<CartItem>>> clearCart() {
    return safeApiCall<List<CartItem>>(() async {
      final response = await _apiClient.delete<Map<String, dynamic>>(
        ApiEndpoints.cart,
      );
      return _parseList(response.data);
    });
  }

  List<CartItem> _parseList(Map<String, dynamic>? body) {
    final rawList = (body?['data'] as List<dynamic>?) ?? <dynamic>[];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(_fromJson)
        .toList(growable: false);
  }

  CartItem _fromJson(Map<String, dynamic> json) {
    final productKey = (json['product_key'] ?? '') as String;
    final sectionKey = (json['section_key'] ?? '') as String;
    final badgeKey = (json['badge_type'] ?? 'fresh') as String;

    return CartItem(
      id: (json['id'] ?? '').toString(),
      key: CartProductKey.values.firstWhere(
        (e) => e.name == productKey,
        orElse: () => CartProductKey.fullCreamMilk,
      ),
      section: CartSectionKey.values.firstWhere(
        (e) => e.name == sectionKey,
        orElse: () => CartSectionKey.milk,
      ),
      unitPrice: (json['unit_price'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      badgeType: CartBadgeType.values.firstWhere(
        (e) => e.name == badgeKey,
        orElse: () => CartBadgeType.fresh,
      ),
      imageAsset: AppAssets.resolveKey(json['image_key'] as String?),
    );
  }
}
