import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';
import 'package:remas_land/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:remas_land/features/checkout/presentation/cubit/payment_cubit.dart';
import 'package:remas_land/features/checkout/presentation/cubit/payment_state.dart';

class _MockCheckoutRepository extends Mock implements CheckoutRepository;

void main() {
  late _MockCheckoutRepository repository;
  late CartBadgeCubit cartBadgeCubit;

  setUpAll(() {
    registerFallbackValue(PaymentMethod.card);
  });

  setUp(() {
    repository = _MockCheckoutRepository();
    cartBadgeCubit = CartBadgeCubit()..setCount(3);
  });

  tearDown(() async {
    await cartBadgeCubit.close();
  });

  test('PaymentCubit loads checkout, applies REMAS10 coupon, and places order clearing badge', () async {
    const sampleItems = <CheckoutItem>[
      CheckoutItem(
        id: 'cart_milk',
        productKey: 'fullCreamMilk',
        unitPrice: 100,
        quantity: 3,
        imageAsset: AppAssets.catFreshMilk,
      ),
    ];
    const summary = CheckoutSummary(
      items: sampleItems,
      addressLabel: 'Home',
      addressLine: '5th Settlement, New Cairo',
      recipientName: 'Mohamed Ahmed',
      recipientPhone: '01012345678',
    );
    const placedOrder = CheckoutOrder(
      id: 'RL-84920',
      paymentMethod: PaymentMethod.card,
      paymentLabel: 'Mastercard •• 4242',
      isPaid: true,
      addressLabel: 'Home',
      addressLine: '5th Settlement, New Cairo',
      recipientName: 'Mohamed Ahmed',
      recipientPhone: '01012345678',
      couponCode: 'REMAS10',
      subtotal: 300,
      discountAmount: 30,
      deliveryFee: 0,
      total: 270,
      stage: OrderStage.preparing,
      estimatedDelivery: '45-60 min',
      items: sampleItems,
    );

    when(
      () => repository.loadCheckoutSummary(
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => const Success<CheckoutSummary>(summary));

    when(
      () => repository.validateCoupon(
        code: 'REMAS10',
        subtotal: 300,
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const Success<CouponDiscount>(
        CouponDiscount(code: 'REMAS10', discountAmount: 30, percent: 10),
      ),
    );

    when(
      () => repository.placeOrder(
        paymentMethod: any(named: 'paymentMethod'),
        addressLabel: any(named: 'addressLabel'),
        addressLine: any(named: 'addressLine'),
        recipientName: any(named: 'recipientName'),
        recipientPhone: any(named: 'recipientPhone'),
        couponCode: any(named: 'couponCode'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => const Success<CheckoutOrder>(placedOrder));

    final cubit = PaymentCubit(
      repository: repository,
      cartBadgeCubit: cartBadgeCubit,
    );
    addTearDown(cubit.close);

    await cubit.loadCheckout();
    expect(cubit.state.status, PaymentStatus.ready);
    expect(cubit.state.subtotal, 300);
    expect(cubit.state.isFreeDelivery, isTrue);

    await cubit.applyCoupon('REMAS10');
    expect(cubit.state.appliedCoupon?.code, 'REMAS10');
    expect(cubit.state.grandTotal, 270);

    await cubit.submitOrder();
    expect(cubit.state.status, PaymentStatus.success);
    expect(cubit.state.placedOrder?.id, 'RL-84920');
    expect(cartBadgeCubit.state, 0);
  });
}
