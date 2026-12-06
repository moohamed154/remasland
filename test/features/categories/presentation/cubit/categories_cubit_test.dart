import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';
import 'package:remas_land/features/categories/domain/repositories/categories_repository.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_state.dart';

class _MockCategoriesRepository extends Mock implements CategoriesRepository;

void main() {
  late _MockCategoriesRepository repository;

  const sampleCategories = <DairyCategory>[
    DairyCategory(
      id: 'c1',
      key: DairyCategoryKey.freshMilk,
      itemCount: 12,
      iconAsset: AppAssets.icCatMilkDrop,
    ),
  ];

  setUp(() {
    repository = _MockCategoriesRepository();
  });

  group('CategoriesCubit', () {
    blocTest<CategoriesCubit, CategoriesState>(
      'emits [loading, success] with categories on loadCategories',
      build: () {
        when(
          () => repository.fetchCategories(
            query: any(named: 'query'),
            type: any(named: 'type'),
            sort: any(named: 'sort'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const Success<List<DairyCategory>>(sampleCategories),
        );
        return CategoriesCubit(repository);
      },
      act: (cubit) => cubit.loadCategories(),
      expect: () => const <CategoriesState>[
        CategoriesState(status: CategoriesStatus.loading),
        CategoriesState(
          status: CategoriesStatus.success,
          categories: sampleCategories,
        ),
      ],
    );

    test('debounces server-side search query and forwards type/sort filters to repository', () async {
      when(
        () => repository.fetchCategories(
          query: any(named: 'query'),
          type: any(named: 'type'),
          sort: any(named: 'sort'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => const Success<List<DairyCategory>>(sampleCategories),
      );

      final cubit = CategoriesCubit(
        repository,
        searchDebounce: const Duration(milliseconds: 50),
      );
      addTearDown(cubit.close);

      await cubit.loadCategories();

      // Rapid typing -> only final query sent to server.
      cubit
        ..setSearchQuery('ch')
        ..setSearchQuery('chee')
        ..setSearchQuery('  cheese  ');

      await Future<void>.delayed(const Duration(milliseconds: 90));

      verify(
        () => repository.fetchCategories(
          query: 'cheese',
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);
      expect(cubit.state.searchQuery, 'cheese');

      // Apply filter & sort -> immediately requests server with query + type + sort.
      cubit.applyFilter(
        filterType: CategoriesFilterType.dairy,
        sortBy: CategoriesSortBy.mostProducts,
      );
      await Future<void>.delayed(Duration.zero);

      verify(
        () => repository.fetchCategories(
          query: 'cheese',
          type: 'dairy',
          sort: 'mostProducts',
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);

      // Reset filters -> requests server with query only.
      cubit.resetFilters();
      await Future<void>.delayed(Duration.zero);

      verify(
        () => repository.fetchCategories(
          query: 'cheese',
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);
      expect(cubit.state.hasActiveFilter, isFalse);
    });

    blocTest<CategoriesCubit, CategoriesState>(
      'loadCategories(forceRefresh: true) emits [loading, success] and forwards forceRefresh',
      build: () {
        when(
          () => repository.fetchCategories(
            query: any(named: 'query'),
            type: any(named: 'type'),
            sort: any(named: 'sort'),
            cancelToken: any(named: 'cancelToken'),
            forceRefresh: true,
          ),
        ).thenAnswer(
          (_) async => const Success<List<DairyCategory>>(sampleCategories),
        );
        return CategoriesCubit(repository);
      },
      seed: () => const CategoriesState(
        status: CategoriesStatus.success,
        categories: sampleCategories,
      ),
      act: (cubit) => cubit.loadCategories(forceRefresh: true),
      expect: () => const <CategoriesState>[
        CategoriesState(
          status: CategoriesStatus.loading,
          categories: sampleCategories,
        ),
        CategoriesState(
          status: CategoriesStatus.success,
          categories: sampleCategories,
        ),
      ],
      verify: (_) {
        verify(
          () => repository.fetchCategories(
            cancelToken: any(named: 'cancelToken'),
            forceRefresh: true,
          ),
        ).called(1);
      },
    );
  });
}
