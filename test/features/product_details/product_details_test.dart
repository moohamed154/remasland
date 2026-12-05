import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/constants/app_hero_tags.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/theme/app_theme.dart';
import 'package:remas_land/features/product_details/domain/entities/product_detail.dart';
import 'package:remas_land/features/product_details/domain/repositories/product_details_repository.dart';
import 'package:remas_land/features/product_details/presentation/cubit/product_details_cubit.dart';
import 'package:remas_land/features/product_details/presentation/cubit/product_details_state.dart';
import 'package:remas_land/features/product_details/presentation/screens/product_details_screen.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

class _MockProductDetailsRepository extends Mock
    implements ProductDetailsRepository;

void main() {
  late _MockProductDetailsRepository repository;
  late CartBadgeCubit cartBadgeCubit;
  late CatalogSyncCubit catalogSyncCubit;

  setUpAll(() {
    registerFallbackValue(ProductDetail.placeholder);
  });

  setUp(() {
    repository = _MockProductDetailsRepository();
    cartBadgeCubit = CartBadgeCubit();
    catalogSyncCubit = CatalogSyncCubit();
  });

  tearDown(() async {
    await cartBadgeCubit.close();
    await catalogSyncCubit.close();
  });

  test('ProductDetailsCubit loads product, updates quantity, adds to cart, and toggles wishlist', () async {
    when(
      () => repository.fetchProduct(
        'cp_milk_full',
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const Success<ProductDetail>(ProductDetail.placeholder),
    );
    when(() => repository.addToCart(any(), quantity: 3))
        .thenAnswer((_) async => const Success<int>(5));
    when(() => repository.toggleWishlist(any()))
        .thenAnswer((_) async => const Success<bool>(true));

    final cubit = ProductDetailsCubit(
      repository: repository,
      cartBadgeCubit: cartBadgeCubit,
      catalogSyncCubit: catalogSyncCubit,
    );
    addTearDown(cubit.close);

    await cubit.loadProduct('cp_milk_full');
    expect(cubit.state.status, ProductDetailsStatus.success);
    expect(cubit.state.quantity, 1);

    cubit
      ..incrementQuantity()
      ..incrementQuantity();
    expect(cubit.state.quantity, 3);
    expect(cubit.state.lineTotal, ProductDetail.placeholder.price * 3);

    final added = await cubit.addToCart();
    expect(added, isTrue);
    expect(cartBadgeCubit.state, 5);
    expect(cubit.state.product?.inCartQuantity, 3);
    expect(catalogSyncCubit.state.cartVersion, 1);

    final wished = await cubit.toggleWishlist();
    expect(wished, isTrue);
    expect(cubit.state.product?.isWishlisted, isTrue);
    expect(catalogSyncCubit.state.wishlistVersion, 1);
  });

  testWidgets(
    'ProductDetailsScreen renders in Dark AR (RTL) at 1.5x scale and increments quantity',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      when(
        () => repository.fetchProduct(
          'cp_milk_full',
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => const Success<ProductDetail>(ProductDetail.placeholder),
      );
      when(() => repository.addToCart(any(), quantity: 2))
          .thenAnswer((_) async => const Success<int>(4));

      final cubit = ProductDetailsCubit(
        repository: repository,
        cartBadgeCubit: cartBadgeCubit,
        catalogSyncCubit: catalogSyncCubit,
      );
      addTearDown(cubit.close);
      await cubit.loadProduct('cp_milk_full');

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            textScaler: TextScaler.linear(1.5),
          ),
          child: MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<CartBadgeCubit>.value(value: cartBadgeCubit),
              BlocProvider<ProductDetailsCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              themeMode: ThemeMode.dark,
              theme: AppTheme.light(const Locale('ar')),
              darkTheme: AppTheme.dark(const Locale('ar')),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: ProductDetailsScreen(
                productId: 'cp_milk_full',
                heroTag: AppHeroTags.categoryProduct(
                  'freshMilk',
                  'cp_milk_full',
                ),
                previewImageAsset: ProductDetail.placeholder.imageAsset,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('حليب ريماس كامل الدسم 1 لتر'), findsOneWidget);
      expect(find.text('عن هذا المنتج'), findsOneWidget);
      final heroWidget = tester.widget<Hero>(find.byType(Hero).first);
      expect(
        heroWidget.tag,
        AppHeroTags.categoryProduct('freshMilk', 'cp_milk_full'),
      );

      await tester.tap(find.byKey(const Key('product_qty_increment')));
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.byKey(const Key('product_add_to_cart_cta')));
      await tester.pumpAndSettle();

      expect(cartBadgeCubit.state, 4);
    },
  );

  testWidgets(
    'ProductDetailsScreen transitions from loading skeleton to loaded data without duplicate GlobalKey errors',
    (tester) async {
      final completer = Completer<Result<ProductDetail>>();
      when(
        () => repository.fetchProduct(
          'cp_milk_full',
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) => completer.future);

      final cubit = ProductDetailsCubit(
        repository: repository,
        cartBadgeCubit: cartBadgeCubit,
        catalogSyncCubit: catalogSyncCubit,
      );
      addTearDown(cubit.close);
      unawaited(cubit.loadProduct('cp_milk_full'));

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<CartBadgeCubit>.value(value: cartBadgeCubit),
            BlocProvider<ProductDetailsCubit>.value(value: cubit),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.light(const Locale('en')),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: ProductDetailsScreen(
              productId: 'cp_milk_full',
              heroTag: AppHeroTags.homeProduct('cp_milk_full'),
              previewImageAsset: ProductDetail.placeholder.imageAsset,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(cubit.state.status, ProductDetailsStatus.loading);

      completer.complete(
        const Success<ProductDetail>(ProductDetail.placeholder),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(ProductDetail.placeholder.nameEn), findsOneWidget);
    },
  );
}
