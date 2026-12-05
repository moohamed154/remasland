import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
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

  const fetaProducts = <HomeProduct>[
    HomeProduct(
      id: 'p2',
      key: HomeProductKey.premiumFeta,
      price: 68,
      badgeType: ProductBadgeType.discount,
      emoji: '🧀',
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
            query: any(named: 'query'),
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
            query: any(named: 'query'),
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

    test('debounces rapid typing into a single server request and suppresses duplicate normalized queries', () async {
      when(
        () => repository.fetchFeaturedProducts(
          query: any(named: 'query'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => const Success<List<HomeProduct>>(sampleProducts),
      );

      final cubit = HomeCubit(
        repository,
        searchDebounce: const Duration(milliseconds: 60),
      );
      addTearDown(cubit.close);

      await cubit.loadHome();
      verify(
        () => repository.fetchFeaturedProducts(
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);

      // Rapid burst of 4 keystrokes -> should collapse into 1 server query.
      cubit
        ..setSearchQuery('m')
        ..setSearchQuery('mi')
        ..setSearchQuery('mil')
        ..setSearchQuery('  milk   ');

      await Future<void>.delayed(const Duration(milliseconds: 110));

      verify(
        () => repository.fetchFeaturedProducts(
          query: 'milk',
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);
      expect(cubit.state.searchQuery, 'milk');
      expect(cubit.state.isSearching, isFalse);

      // Repeating the same query with extra whitespace fires 0 new requests.
      cubit.setSearchQuery('   milk ');
      await Future<void>.delayed(const Duration(milliseconds: 110));
      verifyNoMoreInteractions(repository);
    });

    test(
      'cancels superseded in-flight search request and ignores stale response',
      () async {
        final slowCompleter = Completer<Result<List<HomeProduct>>>();
        CancelToken? firstToken;
        CancelToken? secondToken;

        when(
          () => repository.fetchFeaturedProducts(
            query: 'milk',
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((invocation) {
          firstToken = invocation.namedArguments[#cancelToken] as CancelToken?;
          return slowCompleter.future;
        });

        when(
          () => repository.fetchFeaturedProducts(
            query: 'feta',
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((invocation) async {
          secondToken = invocation.namedArguments[#cancelToken] as CancelToken?;
          return const Success<List<HomeProduct>>(fetaProducts);
        });

        final cubit = HomeCubit(
          repository,
          searchDebounce: const Duration(milliseconds: 20),
        );
        addTearDown(cubit.close);

        // Start first (slow) search.
        cubit.submitSearch('milk');
        await Future<void>.delayed(Duration.zero);
        expect(firstToken, isNotNull);
        expect(firstToken!.isCancelled, isFalse);

        // Supersede with second (fast) search.
        cubit.submitSearch('feta');
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(firstToken!.isCancelled, isTrue);
        expect(secondToken!.isCancelled, isFalse);
        expect(cubit.state.products, fetaProducts);
        expect(cubit.state.status, HomeStatus.success);

        // Complete the old canceled request with a failure -> must be ignored.
        slowCompleter.complete(
          const FailureResult<List<HomeProduct>>(
            UnknownFailure(message: 'Request cancelled.'),
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.products, fetaProducts);
        expect(cubit.state.status, HomeStatus.success);
        expect(cubit.state.failure, isNull);
      },
    );

    blocTest<HomeCubit, HomeState>(
      'updates activeBannerIndex cleanly',
      build: () => HomeCubit(repository),
      act: (cubit) => cubit.setBannerIndex(2),
      expect: () => const <HomeState>[HomeState(activeBannerIndex: 2)],
    );

    blocTest<HomeCubit, HomeState>(
      'loadHome(forceRefresh: true) emits [loading, success] and bypasses cache',
      build: () {
        when(
          () => repository.fetchFeaturedProducts(
            query: any(named: 'query'),
            cancelToken: any(named: 'cancelToken'),
            forceRefresh: true,
          ),
        ).thenAnswer(
          (_) async => const Success<List<HomeProduct>>(fetaProducts),
        );
        return HomeCubit(repository);
      },
      seed: () =>
          const HomeState(status: HomeStatus.success, products: sampleProducts),
      act: (cubit) => cubit.loadHome(forceRefresh: true),
      expect: () => const <HomeState>[
        HomeState(status: HomeStatus.loading, products: sampleProducts),
        HomeState(status: HomeStatus.success, products: fetaProducts),
      ],
      verify: (_) {
        verify(
          () => repository.fetchFeaturedProducts(
            cancelToken: any(named: 'cancelToken'),
            forceRefresh: true,
          ),
        ).called(1);
      },
    );
  });
}
