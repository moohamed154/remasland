import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/home/domain/entities/home_product.dart';
import 'package:remas_land/features/home/domain/repositories/home_repository.dart';
import 'package:remas_land/features/home/presentation/cubit/home_cubit.dart';
import 'package:remas_land/features/home/presentation/cubit/home_state.dart';

class _MockHomeRepository extends Mock implements HomeRepository;

void main() {
  late _MockHomeRepository repository;

  const sampleProducts = <HomeProduct>[
    HomeProduct(
      id: 'p1',
      key: HomeProductKey.fullCreamMilk,
      price: 42,
      badgeType: ProductBadgeType.fresh,
      emoji: '🥛',
    ),
  ];

  setUp(() {
    repository = _MockHomeRepository();
  });

  group('HomeCubit', () {
    blocTest<HomeCubit, HomeState>(
      'emits [loading, success] with products when loadHome succeeds',
      build: () {
        when(
          () => repository.fetchFeaturedProducts(
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const Success<List<HomeProduct>>(sampleProducts),
        );
        return HomeCubit(repository);
      },
      act: (cubit) => cubit.loadHome(),
      expect: () => const <HomeState>[
        HomeState(status: HomeStatus.loading),
        HomeState(status: HomeStatus.success, products: sampleProducts),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'emits [loading, failure] when loadHome fails',
      build: () {
        when(
          () => repository.fetchFeaturedProducts(
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const FailureResult<List<HomeProduct>>(NetworkFailure()),
        );
        return HomeCubit(repository);
      },
      act: (cubit) => cubit.loadHome(),
      expect: () => const <HomeState>[
        HomeState(status: HomeStatus.loading),
        HomeState(status: HomeStatus.failure, failure: NetworkFailure()),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'updates searchQuery and activeBannerIndex cleanly',
      build: () => HomeCubit(repository),
      act: (cubit) => cubit
        ..setSearchQuery('  milk ')
        ..setBannerIndex(2),
      expect: () => const <HomeState>[
        HomeState(searchQuery: 'milk'),
        HomeState(searchQuery: 'milk', activeBannerIndex: 2),
      ],
    );
  });
}
