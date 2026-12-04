import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/features/wishlist/domain/entities/wishlist_item.dart';
import 'package:remas_land/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:remas_land/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:remas_land/features/wishlist/presentation/cubit/wishlist_state.dart';

class _MockWishlistRepository extends Mock implements WishlistRepository;

void main() {
  late _MockWishlistRepository repository;
  late CartBadgeCubit cartBadgeCubit;

  const sampleItems = <WishlistItem>[
    WishlistItem(
      id: 'w1',
      key: WishlistProductKey.baramiliCheese,
      category: WishlistFilter.cheese,
      price: 75,
      oldPrice: 85,
      discountAmount: 10,
      rating: 4.9,
      reviewCount: 128,
      stockTag: WishlistStockTag.inStock,
      imageAsset: AppAssets.prodBaramiliCheese,
    ),
    WishlistItem(
      id: 'w2',
      key: WishlistProductKey.pasteurizedMilk,
      category: WishlistFilter.milkAndCream,
      price: 44,
      rating: 4.8,
      reviewCount: 210,
      stockTag: WishlistStockTag.natural,
      imageAsset: AppAssets.prodPasteurizedMilk,
    ),
  ];

  setUp(() {
    repository = _MockWishlistRepository();
    cartBadgeCubit = CartBadgeCubit();
    when(
      () => repository.fetchWishlist(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => const Success<List<WishlistItem>>(sampleItems));
    when(() => repository.removeItem(any())).thenAnswer(
      (_) async => const Success<List<WishlistItem>>(<WishlistItem>[]),
    );
    when(() => repository.moveAllToCart())
        .thenAnswer((_) async => const Success<int>(2));
  });

  tearDown(() async {
    await cartBadgeCubit.close();
  });

  group('WishlistCubit', () {
    blocTest<WishlistCubit, WishlistState>(
      'loads items, filters by offers, and moves all to cart',
      build: () =>
          WishlistCubit(repository: repository, cartBadgeCubit: cartBadgeCubit),
      act: (cubit) async {
        await cubit.loadWishlist();
        cubit
          ..setFilter(WishlistFilter.offers)
          ..moveAllToCart();
      },
      expect: () => const <WishlistState>[
        WishlistState(status: WishlistStatus.loading),
        WishlistState(status: WishlistStatus.success, items: sampleItems),
        WishlistState(
          status: WishlistStatus.success,
          items: sampleItems,
          activeFilter: WishlistFilter.offers,
        ),
        WishlistState(
          status: WishlistStatus.success,
          activeFilter: WishlistFilter.offers,
        ),
      ],
      verify: (_) {
        expect(cartBadgeCubit.state, 5); // 3 initial + 2 moved
      },
    );
  });
}
