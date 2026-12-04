import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';
import 'package:remas_land/features/categories/domain/repositories/categories_repository.dart';

/// Concrete [CategoriesRepository] fetching dairy categories from the live API.
class CategoriesRepositoryImpl implements CategoriesRepository {
  const CategoriesRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<List<DairyCategory>>> fetchCategories({Object? cancelToken}) {
    return safeApiCall<List<DairyCategory>>(() async {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.categories,
        cancelToken: cancelToken is CancelToken ? cancelToken : null,
      );
      final rawList = (response.data?['data'] as List<dynamic>?) ?? <dynamic>[];
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(_fromJson)
          .toList(growable: false);
    });
  }

  DairyCategory _fromJson(Map<String, dynamic> json) {
    final keyStr = (json['key'] ?? '') as String;
    return DairyCategory(
      id: (json['id'] ?? '').toString(),
      key: DairyCategoryKey.values.firstWhere(
        (e) => e.name == keyStr,
        orElse: () => DairyCategoryKey.freshMilk,
      ),
      itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
      iconAsset:
          AppAssets.resolveKey(json['icon_key'] as String?) ??
          AppAssets.icCatMilkDrop,
      imageAsset: AppAssets.resolveKey(json['image_key'] as String?),
      isBundleOffer: (json['is_bundle_offer'] as bool?) ?? false,
    );
  }
}
