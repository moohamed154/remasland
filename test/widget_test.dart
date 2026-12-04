import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/app/app.dart';
import 'package:remas_land/app/router/app_router.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/di/injection.dart';
import 'package:remas_land/core/localization/cubit/locale_cubit.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/storage/local_storage.dart';
import 'package:remas_land/core/storage/secure_storage.dart';
import 'package:remas_land/core/theme/cubit/theme_cubit.dart';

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
      ..registerSingleton<SessionCubit>(sessionCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
    'renders foundation screen, toggles Theme and AR/EN RTL, and supports 1.5x text scale',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final router = createAppRouter(
        sl<SessionCubit>(),
        initialLocation: AppRoutes.home,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            textScaler: TextScaler.linear(1.5),
          ),
          child: RemasLandApp(router: router),
        ),
      );
      await tester.pumpAndSettle();

      // Starts in English (LTR)
      expect(find.text('Remas Land Foundation Ready'), findsOneWidget);

      // Toggle language -> Arabic (RTL)
      final languageBtn = find.text('Switch Language');
      await tester.ensureVisible(languageBtn);
      await tester.tap(languageBtn);
      await tester.pumpAndSettle();
      expect(find.text('أساس مشروع ريماس لاند جاهز'), findsOneWidget);

      // Toggle theme -> Dark Mode
      final themeBtn = find.text('تغيير المظهر');
      await tester.ensureVisible(themeBtn);
      await tester.tap(themeBtn);
      await tester.pumpAndSettle();
      expect(sl<ThemeCubit>().state, ThemeMode.dark);
    },
  );
}
