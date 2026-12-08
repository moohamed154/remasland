import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/app/app.dart';
import 'package:remas_land/app/router/app_router.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/di/injection.dart';
import 'package:remas_land/core/localization/cubit/locale_cubit.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/session/notification_badge_cubit.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/storage/local_storage.dart';
import 'package:remas_land/core/storage/secure_storage.dart';
import 'package:remas_land/core/theme/cubit/theme_cubit.dart';
import 'package:remas_land/features/cart/domain/entities/cart_item.dart';
import 'package:remas_land/features/cart/domain/repositories/cart_repository.dart';
import 'package:remas_land/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:remas_land/features/categories/domain/entities/category_product.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';
import 'package:remas_land/features/categories/domain/repositories/categories_repository.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:remas_land/features/categories/presentation/cubit/category_products_cubit.dart';
import 'package:remas_land/features/chatbot/domain/entities/chat_message.dart';
import 'package:remas_land/features/chatbot/domain/repositories/chatbot_repository.dart';
import 'package:remas_land/features/chatbot/presentation/cubit/chatbot_cubit.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';
import 'package:remas_land/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:remas_land/features/checkout/presentation/cubit/payment_cubit.dart';
import 'package:remas_land/features/home/domain/entities/home_product.dart';
import 'package:remas_land/features/home/domain/repositories/home_repository.dart';
import 'package:remas_land/features/home/presentation/cubit/home_cubit.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';
import 'package:remas_land/features/profile/domain/repositories/profile_repository.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:remas_land/features/wishlist/domain/entities/wishlist_item.dart';
import 'package:remas_land/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:remas_land/features/wishlist/presentation/cubit/wishlist_cubit.dart';

class _MockLocalStorage extends Mock implements LocalStorage;

class _MockSecureStorage extends Mock implements SecureStorage;

class _MockHomeRepository extends Mock implements HomeRepository;

class _MockCategoriesRepository extends Mock implements CategoriesRepository;

class _MockCartRepository extends Mock implements CartRepository;

class _MockWishlistRepository extends Mock implements WishlistRepository;

class _MockCheckoutRepository extends Mock implements CheckoutRepository;

class _MockProfileRepository extends Mock implements ProfileRepository;

class _MockChatbotRepository extends Mock implements ChatbotRepository;

void main() {
  late _MockLocalStorage localStorage;
  late _MockSecureStorage secureStorage;

  setUp(() async {
    await sl.reset();
    localStorage = _MockLocalStorage();
    secureStorage = _MockSecureStorage();

    final homeRepo = _MockHomeRepository();
    final categoriesRepo = _MockCategoriesRepository();
    final cartRepo = _MockCartRepository();
    final wishlistRepo = _MockWishlistRepository();
    final checkoutRepo = _MockCheckoutRepository();
    final profileRepo = _MockProfileRepository();
    final chatbotRepo = _MockChatbotRepository();

    when(() => localStorage.getString(any())).thenReturn(null);
    when(() => localStorage.setString(any(), any()))
        .thenAnswer((_) async => true);
    when(() => secureStorage.readAccessToken())
        .thenAnswer((_) async => 'valid_token');
    when(() => secureStorage.clearAll()).thenAnswer((_) async {});

    when(
      () => homeRepo.fetchFeaturedProducts(
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const Success<List<HomeProduct>>(<HomeProduct>[
        HomeProduct(
          id: 'prod_milk_1l',
          key: HomeProductKey.fullCreamMilk,
          price: 42,
          badgeType: ProductBadgeType.fresh,
          emoji: '🥛',
          imageAsset: AppAssets.catFreshMilk,
        ),
      ]),
    );

    when(
      () => categoriesRepo.fetchCategories(
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const Success<List<DairyCategory>>(<DairyCategory>[
        DairyCategory(
          id: 'cat_fresh_milk',
          key: DairyCategoryKey.freshMilk,
          itemCount: 12,
          iconAsset: AppAssets.icCatMilkDrop,
          imageAsset: AppAssets.catFreshMilk,
        ),
      ]),
    );

    when(
      () => categoriesRepo.fetchProductsByCategory(
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const Success<List<CategoryProduct>>(<CategoryProduct>[
        CategoryProduct(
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
        ),
      ]),
    );

    when(() => cartRepo.fetchCartItems(cancelToken: any(named: 'cancelToken')))
        .thenAnswer(
          (_) async => const Success<List<CartItem>>(<CartItem>[
            CartItem(
              id: 'cart_milk',
              key: CartProductKey.fullCreamMilk,
              section: CartSectionKey.milk,
              unitPrice: 42,
              quantity: 2,
              badgeType: CartBadgeType.fresh,
              imageAsset: AppAssets.catFreshMilk,
            ),
          ]),
        );

    when(
      () => wishlistRepo.fetchWishlist(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer(
      (_) async => const Success<List<WishlistItem>>(<WishlistItem>[
        WishlistItem(
          id: 'wish_baramili',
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
      ]),
    );

    when(() => profileRepo.fetchProfile(cancelToken: any(named: 'cancelToken')))
        .thenAnswer(
          (_) async => const Success<UserProfile>(
            UserProfile(
              id: 1,
              name: 'Mohamed Ahmed',
              email: 'demo@remasland.com',
              phone: '01012345678',
              points: 350,
              ordersCount: 4,
              wishlistCount: 5,
              addressLabel: 'Home',
              addressLine: 'New Cairo',
            ),
          ),
        );

    when(
      () => checkoutRepo.loadCheckoutSummary(
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const Success<CheckoutSummary>(
        CheckoutSummary(
          items: <CheckoutItem>[
            CheckoutItem(
              id: 'cart_milk',
              productKey: 'fullCreamMilk',
              unitPrice: 42,
              quantity: 2,
              imageAsset: AppAssets.catFreshMilk,
            ),
          ],
          addressLabel: 'Home',
          addressLine: 'New Cairo',
          recipientName: 'Mohamed Ahmed',
          recipientPhone: '01012345678',
        ),
      ),
    );

    when(
      () => chatbotRepo.fetchMessages(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer(
      (_) async => const Success<List<ChatMessage>>(<ChatMessage>[]),
    );
    when(() => chatbotRepo.sendMessage(any())).thenAnswer((invocation) async {
      final msg = invocation.positionalArguments.first as String;
      return Success<({ChatMessage userMessage, ChatMessage botMessage})>((
        userMessage: ChatMessage(
          id: 'u_test',
          text: msg,
          isUser: true,
          createdAt: DateTime(2026, 12, 8),
        ),
        botMessage: ChatMessage(
          id: 'b_test',
          text: 'الخط الساخن 15446 متاح 24 ساعة!',
          isUser: false,
          createdAt: DateTime(2026, 12, 8),
        ),
      ));
    });
    when(chatbotRepo.clearHistory)
        .thenAnswer((_) async => const Success<void>(null));

    final sessionCubit = SessionCubit(secureStorage);
    await sessionCubit.checkSession();

    sl
      ..registerSingleton<ThemeCubit>(ThemeCubit(localStorage))
      ..registerSingleton<LocaleCubit>(LocaleCubit(localStorage))
      ..registerSingleton<SessionCubit>(sessionCubit)
      ..registerSingleton<CartBadgeCubit>(CartBadgeCubit())
      ..registerSingleton<NotificationBadgeCubit>(NotificationBadgeCubit())
      ..registerSingleton<CatalogSyncCubit>(CatalogSyncCubit())
      ..registerLazySingleton<HomeRepository>(() => homeRepo)
      ..registerFactory<HomeCubit>(
        () => HomeCubit(
          sl<HomeRepository>(),
          cartBadgeCubit: sl<CartBadgeCubit>(),
          catalogSyncCubit: sl<CatalogSyncCubit>(),
        ),
      )
      ..registerLazySingleton<CategoriesRepository>(() => categoriesRepo)
      ..registerFactory<CategoriesCubit>(
        () => CategoriesCubit(sl<CategoriesRepository>()),
      )
      ..registerFactory<CategoryProductsCubit>(
        () => CategoryProductsCubit(
          repository: sl<CategoriesRepository>(),
          cartBadgeCubit: sl<CartBadgeCubit>(),
          catalogSyncCubit: sl<CatalogSyncCubit>(),
        ),
      )
      ..registerLazySingleton<CartRepository>(() => cartRepo)
      ..registerFactory<CartCubit>(
        () => CartCubit(
          repository: sl<CartRepository>(),
          cartBadgeCubit: sl<CartBadgeCubit>(),
        ),
      )
      ..registerLazySingleton<WishlistRepository>(() => wishlistRepo)
      ..registerFactory<WishlistCubit>(
        () => WishlistCubit(
          repository: sl<WishlistRepository>(),
          cartBadgeCubit: sl<CartBadgeCubit>(),
        ),
      )
      ..registerLazySingleton<CheckoutRepository>(() => checkoutRepo)
      ..registerFactory<PaymentCubit>(
        () => PaymentCubit(
          repository: sl<CheckoutRepository>(),
          cartBadgeCubit: sl<CartBadgeCubit>(),
        ),
      )
      ..registerLazySingleton<ProfileRepository>(() => profileRepo)
      ..registerFactory<ProfileCubit>(
        () => ProfileCubit(
          repository: sl<ProfileRepository>(),
          sessionCubit: sl<SessionCubit>(),
        ),
      )
      ..registerLazySingleton<ChatbotRepository>(() => chatbotRepo)
      ..registerFactory<ChatbotCubit>(
        () => ChatbotCubit(sl<ChatbotRepository>()),
      );
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
    'launches in Light Mode + Arabic RTL by default, navigates all 5 tabs, opens Wishlist from Profile, and toggles EN + Dark Mode',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final router = createAppRouter(
        sl<SessionCubit>(),
        initialLocation: AppRoutes.home,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(RemasLandApp(router: router));
      await tester.pumpAndSettle();

      // Defaults on first launch: Light Mode + Arabic RTL
      expect(sl<ThemeCubit>().state, ThemeMode.light);
      expect(sl<LocaleCubit>().state.languageCode, 'ar');

      // Home tab
      expect(find.text('أقسام المنتجات'), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsOneWidget);
      final bubbleFinder = find.byKey(const Key('remas_nav_floating_bubble'));
      final homeBubbleX = tester.getCenter(bubbleFinder).dx;

      // Categories tab -> bubble glides left in RTL
      await tester.tap(find.text('الأقسام'));
      await tester.pumpAndSettle();
      expect(find.text('جميع الأقسام'), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsOneWidget);
      final categoriesBubbleX = tester.getCenter(bubbleFinder).dx;
      expect(categoriesBubbleX, lessThan(homeBubbleX));

      // Cart tab
      await tester.tap(find.text('السلة'));
      await tester.pumpAndSettle();
      expect(find.text('إتمام الطلب'), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(tester.getCenter(bubbleFinder).dx, lessThan(categoriesBubbleX));

      // Chatbot tab (replaces Wishlist in bottom nav)
      await tester.tap(find.text('مساعد آلي'));
      await tester.pumpAndSettle();
      expect(find.text('مساعد ريماس لاند'), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsOneWidget);
      await tester.tap(find.byKey(const Key('chatbot_quick_chip_3')));
      await tester.pumpAndSettle();
      expect(find.textContaining('15446'), findsWidgets);
      await tester.tap(find.byKey(const Key('chatbot_clear_button')));
      await tester.pumpAndSettle();

      // Profile tab -> open Wishlist from inside Profile, then pop back
      await tester.tap(find.text('حسابي'));
      await tester.pumpAndSettle();
      expect(find.text('Mohamed Ahmed'), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsOneWidget);

      final wishlistTile = find.byKey(const Key('profile_wishlist_tile'));
      await tester.ensureVisible(wishlistTile);
      await tester.tap(wishlistTile);
      await tester.pumpAndSettle();
      expect(find.text('نقل الكل للسلة'), findsOneWidget);

      await tester.tap(find.byKey(const Key('wishlist_back_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('profile_wishlist_tile')), findsOneWidget);

      final languageTile = find.byKey(const Key('profile_language_tile'));
      await tester.ensureVisible(languageTile);
      await tester.tap(languageTile);
      await tester.pumpAndSettle();
      expect(sl<LocaleCubit>().state.languageCode, 'en');

      final darkModeSwitch = find.byKey(const Key('profile_dark_mode_switch'));
      await tester.ensureVisible(darkModeSwitch);
      await tester.tap(darkModeSwitch);
      await tester.pumpAndSettle();
      expect(sl<ThemeCubit>().state, ThemeMode.dark);
    },
  );

  testWidgets('switches to NavigationRail on Tablet width without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(820, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = createAppRouter(
      sl<SessionCubit>(),
      initialLocation: AppRoutes.home,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(RemasLandApp(router: router));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
  });
}
