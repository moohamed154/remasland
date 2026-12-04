import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/features/categories/domain/entities/category_product.dart';
import 'package:remas_land/features/categories/domain/repositories/categories_repository.dart';
import 'package:remas_land/features/categories/presentation/cubit/category_products_cubit.dart';

class _MockCategoriesRepository extends Mock implements CategoriesRepository;

void main() {
  const sampleProduct = CategoryProduct(
    id: 'cp_milk_full',
    categoryKey: 'freshMilk',
    productKey: 'fullCreamMilk',
    sectionKey: 'milk',
    nameEn: 'Remas Full Cream Milk 1L',
    nameAr: 'حليب ريماس كامل الدسم 1 لتر',
    subtitleEn: '100% Natural Pasteurized',
    subtitleAr: 'طبيعي مبستر 100%',
    price: 42,
    badgeType: 'fresh',
    rating: 4.9,
    reviewCount: 210,
    imageKey: 'catFreshMilk',
    imageAsset: AppAssets.catFreshMilk,
  );

  setUpAll(() {
    registerFallbackValue(sampleProduct);
  });

  test('CategoryProductsCubit loads products, adds to cart, and toggles wishlist with sync', () async {
    final repo = _MockCategoriesRepository();
    final cartBadge = CartBadgeCubit();
    final syncCubit = CatalogSyncCubit();
    addTearDown(cartBadge.close);
    addTearDown(syncCubit.close);

    when(
      () => repo.fetchProductsByCategory(
        'freshMilk',
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const Success<List<CategoryProduct>>(<CategoryProduct>[
        sampleProduct,
      ]),
    );
    when(() => repo.addProductToCart(any()))
        .thenAnswer((_) async => const Success<int>(4));
    when(() => repo.toggleProductWishlist(any()))
        .thenAnswer((_) async => const Success<bool>(true));

    final cubit = CategoryProductsCubit(
      repository: repo,
      cartBadgeCubit: cartBadge,
      catalogSyncCubit: syncCubit,
    );
    addTearDown(cubit.close);

    await cubit.loadProducts('freshMilk');
    expect(cubit.state.status, CategoryProductsStatus.success);
    expect(cubit.state.products.length, 1);

    final added = await cubit.addToCart(sampleProduct);
    expect(added, isTrue);
    expect(cartBadge.state, 4);
    expect(syncCubit.state.cartVersion, 1);

    final wished = await cubit.toggleWishlist(sampleProduct);
    expect(wished, isTrue);
    expect(cubit.state.products.first.isWishlisted, isTrue);
    expect(syncCubit.state.wishlistVersion, 1);
  });
}
