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

    blocTest<CategoriesCubit, CategoriesState>(
      'updates searchQuery trimmed',
      build: () => CategoriesCubit(repository),
      act: (cubit) => cubit.setSearchQuery(' cheese '),
      expect: () => const <CategoriesState>[
        CategoriesState(searchQuery: 'cheese'),
      ],
    );

    blocTest<CategoriesCubit, CategoriesState>(
      'applies and resets filterType and sortBy cleanly',
      build: () => CategoriesCubit(repository),
      act: (cubit) => cubit
        ..applyFilter(
          filterType: CategoriesFilterType.dairy,
          sortBy: CategoriesSortBy.mostProducts,
        )
        ..resetFilters(),
      expect: () => const <CategoriesState>[
        CategoriesState(
          filterType: CategoriesFilterType.dairy,
          sortBy: CategoriesSortBy.mostProducts,
        ),
        CategoriesState(),
      ],
    );
  });
}
