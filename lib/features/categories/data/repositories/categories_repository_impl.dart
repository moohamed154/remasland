import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';
import 'package:remas_land/features/categories/domain/repositories/categories_repository.dart';

/// Concrete [CategoriesRepository] serving the 6 Figma dairy categories
/// until the backend `/categories` endpoint is connected via `ApiClient`.
class CategoriesRepositoryImpl implements CategoriesRepository {
  const CategoriesRepositoryImpl();

  static const List<DairyCategory> _categories = <DairyCategory>[
    DairyCategory(
      id: 'cat_fresh_milk',
      key: DairyCategoryKey.freshMilk,
      itemCount: 12,
      iconAsset: AppAssets.icCatMilkDrop,
      imageAsset: AppAssets.catFreshMilk,
    ),
    DairyCategory(
      id: 'cat_artisan_cheese',
      key: DairyCategoryKey.artisanCheese,
      itemCount: 24,
      iconAsset: AppAssets.icCatCheese,
    ),
    DairyCategory(
      id: 'cat_yogurt_rayeb',
      key: DairyCategoryKey.yogurtRayeb,
      itemCount: 18,
      iconAsset: AppAssets.icCatYogurtBowl,
      imageAsset: AppAssets.catYogurt,
    ),
    DairyCategory(
      id: 'cat_cream_butter',
      key: DairyCategoryKey.creamButter,
      itemCount: 9,
      iconAsset: AppAssets.icCatCream,
      imageAsset: AppAssets.catButterGhee,
    ),
    DairyCategory(
      id: 'cat_juices',
      key: DairyCategoryKey.juicesCocktails,
      itemCount: 14,
      iconAsset: AppAssets.icCatJuices,
      imageAsset: AppAssets.catJuices,
    ),
    DairyCategory(
      id: 'cat_savings_boxes',
      key: DairyCategoryKey.valueBoxes,
      itemCount: 6,
      iconAsset: AppAssets.icCatSavings,
      isBundleOffer: true,
    ),
  ];

  @override
  Future<Result<List<DairyCategory>>> fetchCategories({
    Object? cancelToken,
  }) async {
    return const Success<List<DairyCategory>>(_categories);
  }
}
