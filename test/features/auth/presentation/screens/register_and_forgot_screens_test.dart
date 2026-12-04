import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/theme/app_theme.dart';
import 'package:remas_land/core/widgets/app_button.dart';
import 'package:remas_land/features/auth/domain/repositories/auth_repository.dart';
import 'package:remas_land/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/register_cubit.dart';
import 'package:remas_land/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:remas_land/features/auth/presentation/screens/register_screen.dart';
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

  Widget wrapScreen({
    required Widget child,
    required Locale locale,
    required ThemeMode themeMode,
  }) {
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
      home: child,
    );
  }

  testWidgets(
    'renders RegisterScreen in Light EN at 1.5x text scale with form validation',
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
          child: wrapScreen(
            locale: const Locale('en'),
            themeMode: ThemeMode.light,
            child: BlocProvider<RegisterCubit>(
              create: (_) => RegisterCubit(
                authRepository: authRepository,
                sessionCubit: sessionCubit,
              ),
              child: const RegisterScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Join Remas Land for fresh daily dairy'),
        findsOneWidget,
      );

      final ctaButton = find.widgetWithText(AppButton, 'Create Account');
      await tester.ensureVisible(ctaButton);
      await tester.tap(ctaButton);
      await tester.pumpAndSettle();

      expect(find.text('This field is required'), findsWidgets);
    },
  );

  testWidgets('renders RegisterScreen in Dark AR (RTL) without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrapScreen(
        locale: const Locale('ar'),
        themeMode: ThemeMode.dark,
        child: BlocProvider<RegisterCubit>(
          create: (_) => RegisterCubit(
            authRepository: authRepository,
            sessionCubit: sessionCubit,
          ),
          child: const RegisterScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('إنشاء حساب جديد'), findsOneWidget);
    expect(find.text('إنشاء الحساب'), findsOneWidget);
  });

  testWidgets(
    'renders ForgotPasswordScreen in Dark AR (RTL) and advances to OTP step',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      when(
        () => authRepository.requestPasswordReset(
          identifier: any(named: 'identifier'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => const Success<String>('654321'));

      await tester.pumpWidget(
        wrapScreen(
          locale: const Locale('ar'),
          themeMode: ThemeMode.dark,
          child: BlocProvider<ForgotPasswordCubit>(
            create: (_) => ForgotPasswordCubit(authRepository),
            child: const ForgotPasswordScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'demo@remasland.com',
      );
      final sendBtn = find.widgetWithText(AppButton, 'إرسال كود التحقق');
      await tester.ensureVisible(sendBtn);
      await tester.tap(sendBtn);
      await tester.pumpAndSettle();

      expect(find.text('تعيين كلمة مرور جديدة'), findsOneWidget);
      expect(find.text('كود التحقق الخاص بك: 654321'), findsOneWidget);
    },
  );
}
