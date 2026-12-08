import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/theme/app_theme.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';
import 'package:remas_land/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:remas_land/features/checkout/presentation/cubit/order_success_cubit.dart';
import 'package:remas_land/features/checkout/presentation/cubit/payment_cubit.dart';
import 'package:remas_land/features/checkout/presentation/screens/order_success_screen.dart';
import 'package:remas_land/features/checkout/presentation/screens/payment_screen.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

class _MockCheckoutRepository extends Mock implements CheckoutRepository;

void main() {
  const sampleItems = <CheckoutItem>[
    CheckoutItem(
      id: 'cart_milk',
      productKey: 'fullCreamMilk',
      unitPrice: 42,
      quantity: 2,
      imageAsset: AppAssets.catFreshMilk,
    ),
    CheckoutItem(
      id: 'cart_feta',
      productKey: 'naturalFeta',
      unitPrice: 68,
      quantity: 1,
      imageAsset: AppAssets.prodFetaCheese,
    ),
  ];

  testWidgets('renders PaymentScreen in Light EN at 1.5x text scale cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = _MockCheckoutRepository();
    final cartBadge = CartBadgeCubit();
    addTearDown(cartBadge.close);

    when(() => repo.loadCheckoutSummary(cancelToken: any(named: 'cancelToken')))
        .thenAnswer(
          (_) async => const Success<CheckoutSummary>(
            CheckoutSummary(
              items: sampleItems,
              addressLabel: 'Home',
              addressLine: '5th Settlement, New Cairo',
              recipientName: 'Mohamed Ahmed',
              recipientPhone: '01012345678',
            ),
          ),
        );

    final cubit = PaymentCubit(repository: repo, cartBadgeCubit: cartBadge);
    addTearDown(cubit.close);
    await cubit.loadCheckout();

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: AppTheme.light(const Locale('en')),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: child!,
        ),
        home: BlocProvider<PaymentCubit>.value(
          value: cubit,
          child: const PaymentScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Payment & Checkout'), findsOneWidget);
    expect(find.text('REMAS PAY'), findsOneWidget);
    expect(find.text('Cash on Delivery'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders OrderSuccessScreen in Dark AR (RTL) without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = _MockCheckoutRepository();
    const order = CheckoutOrder(
      id: 'RL-84920',
      paymentMethod: PaymentMethod.card,
      paymentLabel: 'Mastercard •• 4242',
      isPaid: true,
      addressLabel: 'المنزل',
      addressLine: 'المعادي، شارع النصر، عمارة 14، القاهرة',
      recipientName: 'أحمد محمد',
      recipientPhone: '01012345678',
      couponCode: 'REMAS10',
      subtotal: 392,
      discountAmount: 35,
      deliveryFee: 0,
      total: 357,
      stage: OrderStage.preparing,
      estimatedDelivery: '45-60 min',
      items: sampleItems,
    );

    final cubit = OrderSuccessCubit(repo, initialOrder: order);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        theme: AppTheme.dark(const Locale('ar')),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<OrderSuccessCubit>.value(
          value: cubit,
          child: const OrderSuccessScreen(orderId: 'RL-84920'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('تم تأكيد طلبك بنجاح!'), findsOneWidget);
    expect(find.text('#RL-84920'), findsOneWidget);
    expect(find.text('اليوم (45-60 دقيقة)'), findsOneWidget);
    expect(find.text('Mastercard •• 4242'), findsOneWidget);
    expect(find.text('مدفوع'), findsOneWidget);
    expect(find.text('من الفرع لباب بيتك'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'tapping customer care on OrderSuccessScreen opens Help & Support sheet in place',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final repo = _MockCheckoutRepository();
      const order = CheckoutOrder(
        id: 'RL-84920',
        paymentMethod: PaymentMethod.card,
        paymentLabel: 'Mastercard •• 4242',
        isPaid: true,
        addressLabel: 'المنزل',
        addressLine: 'المعادي، القاهرة',
        recipientName: 'أحمد محمد',
        recipientPhone: '01012345678',
        subtotal: 152,
        discountAmount: 0,
        deliveryFee: 0,
        total: 152,
        stage: OrderStage.preparing,
        estimatedDelivery: '45-60 min',
        items: sampleItems,
      );
      final cubit = OrderSuccessCubit(repo, initialOrder: order);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          theme: AppTheme.dark(const Locale('ar')),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<OrderSuccessCubit>.value(
            value: cubit,
            child: const OrderSuccessScreen(orderId: 'RL-84920'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final careBtn = find.byKey(const Key('order_success_customer_care_btn'));
      await tester.scrollUntilVisible(
        careBtn,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(careBtn);
      await tester.pumpAndSettle();

      expect(find.text('المساعدة والدعم'), findsOneWidget);
      expect(
        find.text('الخط الساخن: 15446 • على مدار 24 ساعة'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
