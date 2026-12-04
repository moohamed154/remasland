import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/home/domain/entities/home_product.dart';
import 'package:remas_land/features/home/domain/repositories/home_repository.dart';

/// Concrete [HomeRepository].
///
/// Serves the Remas Land dairy showcase catalog matching Figma until the
/// live backend `/products/featured` endpoint is connected via `ApiClient`.
class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl();

  static const List<HomeProduct> _catalog = <HomeProduct>[
    HomeProduct(
      id: 'prod_milk_1l',
      key: HomeProductKey.fullCreamMilk,
      price: 42,
      badgeType: ProductBadgeType.fresh,
      emoji: '🥛',
      imageAsset: AppAssets.catFreshMilk,
    ),
    HomeProduct(
      id: 'prod_feta_500g',
      key: HomeProductKey.premiumFeta,
      price: 68,
      badgeType: ProductBadgeType.discount,
      discountAmount: 10,
      emoji: '🧀',
      imageAsset: AppAssets.prodFetaCheese,
    ),
    HomeProduct(
      id: 'prod_butter_1kg',
      key: HomeProductKey.farmButter,
      price: 240,
      badgeType: ProductBadgeType.baladi,
      emoji: '🧈',
      imageAsset: AppAssets.catButterGhee,
    ),
    HomeProduct(
      id: 'prod_cream_250g',
      key: HomeProductKey.baladiCream,
      price: 45,
      badgeType: ProductBadgeType.fresh,
      emoji: '🥣',
      imageAsset: AppAssets.catYogurt,
    ),
  ];

  @override
  Future<Result<List<HomeProduct>>> fetchFeaturedProducts({
    Object? cancelToken,
  }) async {
    return const Success<List<HomeProduct>>(_catalog);
  }
}
