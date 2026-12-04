import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/features/home/domain/entities/home_product.dart';
import 'package:remas_land/features/home/domain/repositories/home_repository.dart';

/// Concrete [HomeRepository] fetching featured dairy products from the live API.
class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<List<HomeProduct>>> fetchFeaturedProducts({
    Object? cancelToken,
  }) {
    return safeApiCall<List<HomeProduct>>(() async {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.homeFeatured,
        cancelToken: cancelToken is CancelToken ? cancelToken : null,
      );
      final rawList = (response.data?['data'] as List<dynamic>?) ?? <dynamic>[];
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(_fromJson)
          .toList(growable: false);
    });
  }

  HomeProduct _fromJson(Map<String, dynamic> json) {
    final keyStr = (json['key'] ?? '') as String;
    final badgeStr = (json['badge_type'] ?? 'fresh') as String;

    return HomeProduct(
      id: (json['id'] ?? '').toString(),
      key: HomeProductKey.values.firstWhere(
        (e) => e.name == keyStr,
        orElse: () => HomeProductKey.fullCreamMilk,
      ),
      price: (json['price'] as num?)?.toInt() ?? 0,
      badgeType: ProductBadgeType.values.firstWhere(
        (e) => e.name == badgeStr,
        orElse: () => ProductBadgeType.fresh,
      ),
      discountAmount: (json['discount_amount'] as num?)?.toInt(),
      emoji: (json['emoji'] ?? '🥛') as String,
      imageAsset: AppAssets.resolveKey(json['image_key'] as String?),
    );
  }
}
