import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/features/cart/domain/entities/cart_item.dart';
import 'package:remas_land/features/cart/domain/repositories/cart_repository.dart';
import 'package:remas_land/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:remas_land/features/cart/presentation/cubit/cart_state.dart';

class _MockCartRepository extends Mock implements CartRepository;

void main() {
  late _MockCartRepository repository;
  late CartBadgeCubit cartBadgeCubit;

  const sampleItems = <CartItem>[
    CartItem(
      id: 'i1',
      key: CartProductKey.fullCreamMilk,
      section: CartSectionKey.milk,
      unitPrice: 42,
      quantity: 2,
      badgeType: CartBadgeType.fresh,
    ),
    CartItem(
      id: 'i2',
      key: CartProductKey.naturalFeta,
      section: CartSectionKey.cheese,
      unitPrice: 68,
      quantity: 1,
      badgeType: CartBadgeType.natural,
    ),
  ];

  setUp(() {
    repository = _MockCartRepository();
    cartBadgeCubit = CartBadgeCubit(initialCount: 0);
    when(
      () => repository.fetchCartItems(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => const Success<List<CartItem>>(sampleItems));
    when(
      () => repository.updateQuantity(
        itemId: any(named: 'itemId'),
        quantity: any(named: 'quantity'),
      ),
    ).thenAnswer((_) async => const Success<List<CartItem>>(sampleItems));
    when(() => repository.removeItem(any()))
        .thenAnswer((_) async => const Success<List<CartItem>>(<CartItem>[]));
    when(() => repository.clearCart())
        .thenAnswer((_) async => const Success<List<CartItem>>(<CartItem>[]));
  });

  tearDown(() async {
    await cartBadgeCubit.close();
  });

  group('CartCubit', () {
    blocTest<CartCubit, CartState>(
      'loads items, syncs CartBadgeCubit, increments, decrements, and clears',
      build: () =>
          CartCubit(repository: repository, cartBadgeCubit: cartBadgeCubit),
      act: (cubit) async {
        await cubit.loadCart();
        cubit
          ..incrementQuantity('i1')
          ..decrementQuantity('i2')
          ..clearCart();
      },
      expect: () => <CartState>[
        const CartState(status: CartStatus.loading),
        const CartState(status: CartStatus.success, items: sampleItems),
        CartState(
          status: CartStatus.success,
          items: <CartItem>[
            sampleItems[0].copyWith(quantity: 3),
            sampleItems[1],
          ],
        ),
        CartState(
          status: CartStatus.success,
          items: <CartItem>[sampleItems[0].copyWith(quantity: 3)],
        ),
        const CartState(status: CartStatus.success),
      ],
      verify: (_) {
        expect(cartBadgeCubit.state, 0);
      },
    );

    blocTest<CartCubit, CartState>(
      'loadCart(forceRefresh: true) emits [loading, success] and forwards forceRefresh',
      build: () {
        when(
          () => repository.fetchCartItems(
            cancelToken: any(named: 'cancelToken'),
            forceRefresh: true,
          ),
        ).thenAnswer((_) async => const Success<List<CartItem>>(sampleItems));
        return CartCubit(
          repository: repository,
          cartBadgeCubit: cartBadgeCubit,
        );
      },
      seed: () =>
          const CartState(status: CartStatus.success, items: sampleItems),
      act: (cubit) => cubit.loadCart(forceRefresh: true),
      expect: () => const <CartState>[
        CartState(status: CartStatus.loading, items: sampleItems),
        CartState(status: CartStatus.success, items: sampleItems),
      ],
      verify: (_) {
        verify(
          () => repository.fetchCartItems(
            cancelToken: any(named: 'cancelToken'),
            forceRefresh: true,
          ),
        ).called(1);
      },
    );
  });
}
