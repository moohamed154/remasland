import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/localization/cubit/locale_cubit.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/storage/local_storage.dart';
import 'package:remas_land/core/storage/secure_storage.dart';
import 'package:remas_land/core/theme/app_theme.dart';
import 'package:remas_land/core/theme/cubit/theme_cubit.dart';
import 'package:remas_land/features/auth/data/datasources/auth_remote_ds.dart';
import 'package:remas_land/features/auth/data/models/auth_session_model.dart';
import 'package:remas_land/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:remas_land/features/profile/data/datasources/profile_remote_ds.dart';
import 'package:remas_land/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';
import 'package:remas_land/features/profile/domain/repositories/profile_repository.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:remas_land/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:remas_land/features/profile/presentation/screens/profile_screen.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

class _MockProfileRepository extends Mock implements ProfileRepository;

class _MockLocalStorage extends Mock implements LocalStorage;

class _MockSecureStorage extends Mock implements SecureStorage;

class _MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource;

class _MockProfileRemoteDataSource extends Mock
    implements ProfileRemoteDataSource;

class _InMemoryLocalStorage implements LocalStorage {
  final Map<String, String> _data = <String, String>{};

  @override
  String? getString(String key) => _data[key];

  @override
  Future<bool> setString(String key, String value) async {
    _data[key] = value;
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    _data.remove(key);
    return true;
  }
}

void main() {
  testWidgets(
    'Account Details and Edit Profile sheets dismiss cleanly on Back without disposed controller errors',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final repo = _MockProfileRepository();
      final localStorage = _MockLocalStorage();
      final secureStorage = _MockSecureStorage();

      when(() => localStorage.getString(any())).thenReturn(null);
      when(() => localStorage.setString(any(), any()))
          .thenAnswer((_) async => true);
      when(secureStorage.readAccessToken).thenAnswer((_) async => 'token');
      when(secureStorage.clearAll).thenAnswer((_) async {});

      const profile = UserProfile(
        id: 1,
        name: 'Mostafa Tarek',
        email: 'mostafa@remasland.com',
        phone: '+201012345678',
        points: 200,
        ordersCount: 1,
        wishlistCount: 2,
        addressLabel: 'Home',
        addressLine: 'New Cairo',
        nationality: 'Egypt',
        gender: ProfileGender.preferNotToSay,
        birthDate: '1999-04-12',
      );

      when(
        () => repo.fetchProfile(
          cancelToken: any(named: 'cancelToken'),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer((_) async => const Success<UserProfile>(profile));

      final sessionCubit = SessionCubit(secureStorage);
      final themeCubit = ThemeCubit(localStorage);
      final localeCubit = LocaleCubit(localStorage);
      final catalogSyncCubit = CatalogSyncCubit();
      final profileCubit = ProfileCubit(
        repository: repo,
        sessionCubit: sessionCubit,
      );
      await profileCubit.loadProfile();

      addTearDown(() async {
        await profileCubit.close();
        await catalogSyncCubit.close();
        await localeCubit.close();
        await themeCubit.close();
        await sessionCubit.close();
      });

      final router = GoRouter(
        initialLocation: AppRoutes.profile,
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, _) => const ProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.editProfile,
            builder: (_, state) {
              final cubit = state.extra! as ProfileCubit;
              return BlocProvider<ProfileCubit>.value(
                value: cubit,
                child: const EditProfileScreen(),
              );
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<SessionCubit>.value(value: sessionCubit),
            BlocProvider<ThemeCubit>.value(value: themeCubit),
            BlocProvider<LocaleCubit>.value(value: localeCubit),
            BlocProvider<CatalogSyncCubit>.value(value: catalogSyncCubit),
            BlocProvider<ProfileCubit>.value(value: profileCubit),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('ar'),
            theme: AppTheme.light(const Locale('ar')),
            darkTheme: AppTheme.dark(const Locale('ar')),
            themeMode: ThemeMode.dark,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Account Details tile has been removed; all account fields live in full-screen EditProfileScreen.
      expect(
        find.byKey(const Key('profile_account_details_tile')),
        findsNothing,
      );

      // Open full-screen EditProfileScreen, verify all registered fields appear, focus email, then press Back (pop).
      final editBtn = find.byKey(const Key('profile_edit_btn'));
      await tester.ensureVisible(editBtn);
      await tester.pumpAndSettle();
      await tester.tap(editBtn);
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileScreen), findsOneWidget);
      expect(find.byKey(const Key('edit_sheet_name_field')), findsOneWidget);
      expect(
        find.byKey(const Key('edit_sheet_nationality_field')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('edit_sheet_email_field')), findsOneWidget);
      expect(find.text('🇪🇬 مصر'), findsOneWidget);
      expect(find.text('1999-04-12'), findsOneWidget);
      expect(find.text('أفضل عدم التحديد'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('edit_sheet_email_field')),
      );
      await tester.tap(find.byKey(const Key('edit_sheet_email_field')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('edit_profile_back_btn')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(EditProfileScreen), findsNothing);
      expect(find.byType(ProfileScreen), findsOneWidget);
    },
  );

  testWidgets(
    'profile photo preview opens full-screen viewer across full viewport width and closes cleanly',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      // Valid 1x1 transparent PNG base64
      const samplePngBase64 =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

      final repo = _MockProfileRepository();
      final localStorage = _MockLocalStorage();
      final secureStorage = _MockSecureStorage();

      when(() => localStorage.getString(any())).thenReturn(null);
      when(() => localStorage.setString(any(), any()))
          .thenAnswer((_) async => true);
      when(secureStorage.readAccessToken).thenAnswer((_) async => 'token');
      when(secureStorage.clearAll).thenAnswer((_) async {});

      const profile = UserProfile(
        id: 1,
        name: 'Mostafa Tarek',
        email: 'mostafa@remasland.com',
        phone: '+201012345678',
        points: 200,
        ordersCount: 1,
        wishlistCount: 2,
        addressLabel: 'Home',
        addressLine: 'New Cairo',
        avatarBase64: samplePngBase64,
      );

      when(
        () => repo.fetchProfile(
          cancelToken: any(named: 'cancelToken'),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer((_) async => const Success<UserProfile>(profile));

      final sessionCubit = SessionCubit(secureStorage);
      final themeCubit = ThemeCubit(localStorage);
      final localeCubit = LocaleCubit(localStorage);
      final catalogSyncCubit = CatalogSyncCubit();
      final profileCubit = ProfileCubit(
        repository: repo,
        sessionCubit: sessionCubit,
      );
      await profileCubit.loadProfile();

      addTearDown(() async {
        await profileCubit.close();
        await catalogSyncCubit.close();
        await localeCubit.close();
        await themeCubit.close();
        await sessionCubit.close();
      });

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<SessionCubit>.value(value: sessionCubit),
            BlocProvider<ThemeCubit>.value(value: themeCubit),
            BlocProvider<LocaleCubit>.value(value: localeCubit),
            BlocProvider<CatalogSyncCubit>.value(value: catalogSyncCubit),
            BlocProvider<ProfileCubit>.value(value: profileCubit),
          ],
          child: MaterialApp(
            locale: const Locale('ar'),
            theme: AppTheme.light(const Locale('ar')),
            darkTheme: AppTheme.dark(const Locale('ar')),
            themeMode: ThemeMode.dark,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile_header_avatar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photo_source_view')));
      await tester.pumpAndSettle();

      final fullscreenFinder = find.byKey(
        const Key('photo_preview_fullscreen'),
      );
      expect(fullscreenFinder, findsOneWidget);
      expect(find.text('عرض الصورة'), findsNothing);
      expect(tester.getSize(fullscreenFinder), const Size(390, 844));
      expect(find.byKey(const Key('photo_preview_image')), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('photo_preview_image'))).width,
        390,
      );

      await tester.tap(find.byKey(const Key('photo_preview_close_btn')));
      await tester.pumpAndSettle();
      expect(fullscreenFinder, findsNothing);
    },
  );

  test('registration fields persist into LocalStorage and surface in ProfileRepositoryImpl.fetchProfile', () async {
    final storage = _InMemoryLocalStorage();
    final authRemote = _MockAuthRemoteDataSource();
    final profileRemote = _MockProfileRemoteDataSource();

    when(
      () => authRemote.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        phone: any(named: 'phone'),
        birthDate: any(named: 'birthDate'),
        nationality: any(named: 'nationality'),
        gender: any(named: 'gender'),
        password: any(named: 'password'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const AuthSessionModel(
        accessToken: 'jwt-123',
        userId: '77',
        userName: 'Mostafa Tarek',
      ),
    );

    when(
      () => profileRemote.fetchProfile(
        cancelToken: any(named: 'cancelToken'),
        forceRefresh: any(named: 'forceRefresh'),
      ),
    ).thenAnswer(
      (_) async => const UserProfile(
        id: 77,
        name: 'Mostafa Tarek',
        email: 'mostafa@remasland.com',
        phone: '',
        points: 0,
        ordersCount: 0,
        wishlistCount: 0,
        addressLabel: 'Home',
        addressLine: '',
      ),
    );

    final authRepo = AuthRepositoryImpl(authRemote, localStorage: storage);
    final profileRepo = ProfileRepositoryImpl(
      profileRemote,
      localStorage: storage,
    );

    final regResult = await authRepo.register(
      name: 'Mostafa Tarek',
      email: 'mostafa@remasland.com',
      phone: '+201012345678',
      birthDate: '1999-04-12',
      nationality: 'Egypt',
      gender: 'prefer_not_to_say',
      password: 'password123',
    );
    expect(regResult, isA<Success<dynamic>>());

    final fetched = await profileRepo.fetchProfile();
    expect(fetched, isA<Success<UserProfile>>());
    final user = (fetched as Success<UserProfile>).data;
    expect(user.phone, '+201012345678');
    expect(user.nationality, 'Egypt');
    expect(user.birthDate, '1999-04-12');
    expect(user.gender, ProfileGender.preferNotToSay);
  });

  test('registration fields persist into LocalStorage and surface in ProfileRepositoryImpl.fetchProfile', () async {
    final storage = _InMemoryLocalStorage();
    final authRemote = _MockAuthRemoteDataSource();
    final profileRemote = _MockProfileRemoteDataSource();

    when(
      () => authRemote.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        phone: any(named: 'phone'),
        birthDate: any(named: 'birthDate'),
        nationality: any(named: 'nationality'),
        gender: any(named: 'gender'),
        password: any(named: 'password'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const AuthSessionModel(
        accessToken: 'jwt-123',
        userName: 'Mostafa Tarek',
      ),
    );
    when(
      () => authRemote.login(
        identifier: any(named: 'identifier'),
        password: any(named: 'password'),
        rememberMe: any(named: 'rememberMe'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const AuthSessionModel(
        accessToken: 'jwt-login-123',
        userId: '77',
        userName: 'Mostafa Tarek',
      ),
    );

    when(
      () => profileRemote.fetchProfile(
        cancelToken: any(named: 'cancelToken'),
        forceRefresh: any(named: 'forceRefresh'),
      ),
    ).thenAnswer(
      (_) async => const UserProfile(
        id: 77,
        name: 'Mostafa Tarek',
        email: 'mostafa@remasland.com',
        phone: '',
        points: 0,
        ordersCount: 0,
        wishlistCount: 0,
        addressLabel: 'Home',
        addressLine: '',
      ),
    );

    final authRepo = AuthRepositoryImpl(authRemote, localStorage: storage);
    final profileRepo = ProfileRepositoryImpl(
      profileRemote,
      localStorage: storage,
    );

    final regResult = await authRepo.register(
      name: 'Mostafa Tarek',
      email: 'mostafa@remasland.com',
      phone: '+201012345678',
      birthDate: '1999-04-12',
      nationality: 'Egypt',
      gender: 'prefer_not_to_say',
      password: 'password123',
    );
    expect(regResult, isA<Success<dynamic>>());

    // User then signs in on LoginScreen; pending registration extras reconcile to userId 77.
    final loginResult = await authRepo.login(
      identifier: 'mostafa@remasland.com',
      password: 'password123',
      rememberMe: true,
    );
    expect(loginResult, isA<Success<dynamic>>());

    final fetched = await profileRepo.fetchProfile();
    expect(fetched, isA<Success<UserProfile>>());
    final user = (fetched as Success<UserProfile>).data;
    expect(user.phone, '+201012345678');
    expect(user.nationality, 'Egypt');
    expect(user.birthDate, '1999-04-12');
    expect(user.gender, ProfileGender.preferNotToSay);
  });
}
