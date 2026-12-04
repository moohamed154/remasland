import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/theme/app_theme.dart';
import 'package:remas_land/features/auth/domain/repositories/auth_repository.dart';
import 'package:remas_land/features/auth/presentation/cubit/login_cubit.dart';
import 'package:remas_land/features/auth/presentation/screens/login_screen.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSessionCubit extends Mock implements SessionCubit;

void main() {
  late _MockAuthRepository authRepository;
  late _MockSessionCubit sessionCubit;

  setUp(() {
    authRepository = _MockAuthRepository();
    sessionCubit = _MockSessionCubit();
  });

  Widget buildSubject({required Locale locale, required ThemeMode themeMode}) {
    return MaterialApp(
      locale: locale,
      themeMode: themeMode,
      theme: AppTheme.light(locale),
      darkTheme: AppTheme.dark(locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: BlocProvider<LoginCubit>(
        create: (_) => LoginCubit(
          authRepository: authRepository,
          sessionCubit: sessionCubit,
        ),
        child: const LoginScreen(),
      ),
    );
  }

  testWidgets(
    'renders LoginScreen in Light EN with validation and 1.5x text scale',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            textScaler: TextScaler.linear(1.5),
          ),
          child: buildSubject(
            locale: const Locale('en'),
            themeMode: ThemeMode.light,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back!'), findsOneWidget);
      expect(find.text('Sign in to your account'), findsOneWidget);

      final loginButton = find.text('Login');
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      expect(find.text('This field is required'), findsNWidgets(2));
    },
  );

  testWidgets('renders LoginScreen in Dark AR (RTL) without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildSubject(locale: const Locale('ar'), themeMode: ThemeMode.dark),
    );
    await tester.pumpAndSettle();

    expect(find.text('مرحباً بعودتك!'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });
}
