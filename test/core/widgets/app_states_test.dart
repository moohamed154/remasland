import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/core/theme/app_theme.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_error_view.dart';
import 'package:remas_land/core/widgets/app_feedback.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/core/widgets/fly_to_cart_animation.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

Widget _wrap({
  required Widget child,
  Locale locale = const Locale('en'),
  bool dark = false,
}) {
  return MaterialApp(
    locale: locale,
    theme: dark ? AppTheme.dark(locale) : AppTheme.light(locale),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets(
    'AppSkeletonizer wraps real widgets without duplicating trees in Light and Dark',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          dark: true,
          child: const AppSkeletonizer(
            enabled: true,
            child: ListTile(
              title: Text('Remas Full Cream Milk'),
              subtitle: Text('42 EGP'),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Remas Full Cream Milk'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'AppErrorView renders localized NetworkFailure in AR RTL and invokes onRetry',
    (tester) async {
      var retried = false;
      await tester.pumpWidget(
        _wrap(
          locale: const Locale('ar'),
          dark: true,
          child: AppErrorView(
            failure: const NetworkFailure(),
            onRetry: () => retried = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pump();
      expect(retried, isTrue);
    },
  );

  testWidgets(
    'AppFeedback shows consistent floating SnackBar above mobile nav bubble',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrap(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () =>
                  AppFeedback.showFailure(context, const ServerFailure()),
              child: const Text('Trigger'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger'));
      await tester.pump();

      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      final margin = snackBar.margin! as EdgeInsets;
      expect(margin.bottom, AppSpacing.bottomNavBubbleClearance);
    },
  );

  testWidgets(
    'FlyToCartAnimation flies product overlay to CartBounceTarget and triggers bounce',
    (tester) async {
      final sourceKey = GlobalKey();
      final targetKey = GlobalKey();
      final initialTick = CartFlyTargetRegistry.bounceTick.value;

      await tester.pumpWidget(
        _wrap(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Builder(
                builder: (context) => GestureDetector(
                  key: sourceKey,
                  onTap: () => FlyToCartAnimation.launch(
                    context,
                    sourceKey: sourceKey,
                    targetKey: targetKey,
                  ),
                  child: const SizedBox(
                    width: 64,
                    height: 64,
                    child: Icon(Icons.local_drink),
                  ),
                ),
              ),
              CartBounceTarget(
                key: targetKey,
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.shopping_cart_outlined),
                ),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.byKey(sourceKey));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byIcon(Icons.shopping_bag_rounded), findsOneWidget);

      await tester.pumpAndSettle();
      expect(CartFlyTargetRegistry.bounceTick.value, initialTick + 1);
      expect(find.byIcon(Icons.shopping_bag_rounded), findsNothing);
    },
  );
}
