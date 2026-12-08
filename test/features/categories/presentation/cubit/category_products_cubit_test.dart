import 'dart:async';

import 'package:dio/dio.dart';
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
        query: any(named: 'query'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const Success<List<CategoryProduct>>(<CategoryProduct>[
        sampleProduct,
      ]),
    );
    when(() => repo.addProductToCart(any()))
        .thenAnswer((_) async => const Success<int>(4));
    when(
      () => repo.updateCartProductQuantity(
        productId: any(named: 'productId'),
        quantity: 2,
      ),
    ).thenAnswer((_) async => const Success<int>(5));
    when(
      () => repo.updateCartProductQuantity(
        productId: any(named: 'productId'),
        quantity: 1,
      ),
    ).thenAnswer((_) async => const Success<int>(4));
    when(
      () => repo.updateCartProductQuantity(
        productId: any(named: 'productId'),
        quantity: 0,
      ),
    ).thenAnswer((_) async => const Success<int>(3));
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
    expect(cubit.state.products.first.inCartQuantity, 1);
    expect(cartBadge.state, 4);
    expect(syncCubit.state.cartVersion, 1);

    final incremented = await cubit.incrementCartQuantity(
      cubit.state.products.first,
    );
    expect(incremented, isTrue);
    expect(cubit.state.products.first.inCartQuantity, 2);
    expect(cartBadge.state, 5);

    final decremented = await cubit.decrementCartQuantity(
      cubit.state.products.first,
    );
    expect(decremented, isTrue);
    expect(cubit.state.products.first.inCartQuantity, 1);
    expect(cartBadge.state, 4);

    final removed = await cubit.decrementCartQuantity(
      cubit.state.products.first,
    );
    expect(removed, isTrue);
    expect(cubit.state.products.first.inCartQuantity, 0);
    expect(cartBadge.state, 3);

    final wished = await cubit.toggleWishlist(cubit.state.products.first);
    expect(wished, isTrue);
    expect(cubit.state.products.first.isWishlisted, isTrue);
    expect(syncCubit.state.wishlistVersion, 1);
  });

  test('CategoryProductsCubit debounces server-side search and cancels superseded requests', () async {
    final repo = _MockCategoriesRepository();
    final cartBadge = CartBadgeCubit();
    final syncCubit = CatalogSyncCubit();
    addTearDown(cartBadge.close);
    addTearDown(syncCubit.close);

    final slowCompleter = Completer<Result<List<CategoryProduct>>>();
    CancelToken? canceledToken;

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
    when(
      () => repo.fetchProductsByCategory(
        'freshMilk',
        query: 'حليب',
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((invocation) {
      canceledToken = invocation.namedArguments[#cancelToken] as CancelToken?;
      return slowCompleter.future;
    });
    when(
      () => repo.fetchProductsByCategory(
        'freshMilk',
        query: 'جاموسي',
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const Success<List<CategoryProduct>>(<CategoryProduct>[
        sampleProduct,
      ]),
    );

    final cubit = CategoryProductsCubit(
      repository: repo,
      cartBadgeCubit: cartBadge,
      catalogSyncCubit: syncCubit,
      searchDebounce: const Duration(milliseconds: 40),
    );
    addTearDown(cubit.close);

    await cubit.loadProducts('freshMilk');

    // Rapid keystrokes -> only 1 debounced call with 'حليب'.
    cubit
      ..updateSearchQuery('ح')
      ..updateSearchQuery('حل')
      ..updateSearchQuery('حلي')
      ..updateSearchQuery('حليب');

    await Future<void>.delayed(const Duration(milliseconds: 70));
    expect(canceledToken, isNotNull);
    expect(canceledToken!.isCancelled, isFalse);

    // New query cancels the in-flight 'حليب' request.
    cubit.submitSearch('جاموسي');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(canceledToken!.isCancelled, isTrue);
    expect(cubit.state.searchQuery, 'جاموسي');
    expect(cubit.state.status, CategoryProductsStatus.success);
  });
}
