import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/storage/secure_storage.dart';
import 'package:remas_land/core/theme/app_theme.dart';
import 'package:remas_land/core/widgets/remas_land_logo.dart';
import 'package:remas_land/features/splash/presentation/screens/splash_screen.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

class _MockSecureStorage extends Mock implements SecureStorage;

void main() {
  late _MockSecureStorage secureStorage;

  setUp(() {
    secureStorage = _MockSecureStorage();
    when(() => secureStorage.readAccessToken()).thenAnswer((_) async => null);
  });

  testWidgets(
    'SplashScreen reveals Arabic tagline in Dark Mode and routes to login',
    (tester) async {
      final sessionCubit = SessionCubit(secureStorage);
      await sessionCubit.checkSession();
      addTearDown(sessionCubit.close);

      final router = GoRouter(
        initialLocation: AppRoutes.splash,
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.splash,
            builder: (_, _) => const SplashScreen(
              taglineDelay: Duration(milliseconds: 50),
              splashDuration: Duration(milliseconds: 200),
            ),
          ),
          GoRoute(
            path: AppRoutes.login,
            builder: (_, _) => const Scaffold(body: Text('LOGIN_TARGET')),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        BlocProvider<SessionCubit>.value(
          value: sessionCubit,
          child: MaterialApp.router(
            locale: const Locale('ar'),
            themeMode: ThemeMode.dark,
            theme: AppTheme.light(const Locale('ar')),
            darkTheme: AppTheme.dark(const Locale('ar')),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            routerConfig: router,
          ),
        ),
      );

      expect(find.byType(RemasLandLogo), findsOneWidget);
      expect(find.text('متتنسيش'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.text('LOGIN_TARGET'), findsOneWidget);
    },
  );
}
