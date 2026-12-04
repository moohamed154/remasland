import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/app/app.dart';
import 'package:remas_land/app/router/app_router.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/di/injection.dart';
import 'package:remas_land/core/localization/cubit/locale_cubit.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/storage/local_storage.dart';
import 'package:remas_land/core/storage/secure_storage.dart';
import 'package:remas_land/core/theme/cubit/theme_cubit.dart';
import 'package:remas_land/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:remas_land/features/cart/domain/repositories/cart_repository.dart';
import 'package:remas_land/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:remas_land/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:remas_land/features/categories/domain/repositories/categories_repository.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:remas_land/features/home/data/repositories/home_repository_impl.dart';
import 'package:remas_land/features/home/domain/repositories/home_repository.dart';
import 'package:remas_land/features/home/presentation/cubit/home_cubit.dart';
import 'package:remas_land/features/wishlist/data/repositories/wishlist_repository_impl.dart';
import 'package:remas_land/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:remas_land/features/wishlist/presentation/cubit/wishlist_cubit.dart';

class _MockLocalStorage extends Mock implements LocalStorage;

class _MockSecureStorage extends Mock implements SecureStorage;

void main() {
  late _MockLocalStorage localStorage;
  late _MockSecureStorage secureStorage;

  setUp(() async {
    await sl.reset();
    localStorage = _MockLocalStorage();
    secureStorage = _MockSecureStorage();

    when(() => localStorage.getString(any())).thenReturn(null);
    when(() => localStorage.setString(any(), any()))
        .thenAnswer((_) async => true);
    when(() => secureStorage.readAccessToken())
        .thenAnswer((_) async => 'valid_token');
    when(() => secureStorage.clearAll()).thenAnswer((_) async {});

    final sessionCubit = SessionCubit(secureStorage);
    await sessionCubit.checkSession();

    sl
      ..registerSingleton<ThemeCubit>(ThemeCubit(localStorage))
      ..registerSingleton<LocaleCubit>(LocaleCubit(localStorage))
      ..registerSingleton<SessionCubit>(sessionCubit)
      ..registerSingleton<CartBadgeCubit>(CartBadgeCubit())
      ..registerLazySingleton<HomeRepository>(HomeRepositoryImpl.new)
      ..registerFactory<HomeCubit>(() => HomeCubit(sl<HomeRepository>()))
      ..registerLazySingleton<CategoriesRepository>(
        CategoriesRepositoryImpl.new,
      )
      ..registerFactory<CategoriesCubit>(
        () => CategoriesCubit(sl<CategoriesRepository>()),
      )
      ..registerLazySingleton<CartRepository>(CartRepositoryImpl.new)
      ..registerFactory<CartCubit>(
        () => CartCubit(
          repository: sl<CartRepository>(),
          cartBadgeCubit: sl<CartBadgeCubit>(),
        ),
      )
      ..registerLazySingleton<WishlistRepository>(WishlistRepositoryImpl.new)
      ..registerFactory<WishlistCubit>(
        () => WishlistCubit(
          repository: sl<WishlistRepository>(),
          cartBadgeCubit: sl<CartBadgeCubit>(),
        ),
      );
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
    'navigates all 5 tabs (Home, Categories, Cart, Wishlist, Profile) and toggles AR RTL + Dark Mode',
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

      // Home tab
      expect(find.text('Product Categories'), findsOneWidget);

      // Categories tab
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
      expect(find.text('All Categories'), findsOneWidget);

      // Cart tab
      await tester.tap(find.text('Cart'));
      await tester.pumpAndSettle();
      expect(find.text('Proceed to Checkout'), findsOneWidget);

      // Wishlist tab
      await tester.tap(find.text('Wishlist'));
      await tester.pumpAndSettle();
      expect(find.text('Move All to Cart'), findsOneWidget);

      // Profile tab -> toggle AR RTL & Dark Mode
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      final languageBtn = find.text('Switch Language');
      await tester.ensureVisible(languageBtn);
      await tester.tap(languageBtn);
      await tester.pumpAndSettle();
      expect(sl<LocaleCubit>().state.languageCode, 'ar');

      final themeBtn = find.text('تغيير المظهر');
      await tester.ensureVisible(themeBtn);
      await tester.tap(themeBtn);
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
