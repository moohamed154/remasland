import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/features/categories/domain/repositories/categories_repository.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_state.dart';

/// Manages Categories list loading and search filtering.
class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._repository) : super(const CategoriesState());

  final CategoriesRepository _repository;
  CancelToken? _cancelToken;

  Future<void> loadCategories() async {
    if (state.status == CategoriesStatus.loading) return;

    _cancelToken = CancelToken();
    emit(state.copyWith(status: CategoriesStatus.loading, clearFailure: true));

    final result = await _repository.fetchCategories(cancelToken: _cancelToken);
    if (isClosed) return;

    result.when(
      success: (categories) => emit(
        state.copyWith(
          status: CategoriesStatus.success,
          categories: categories,
          clearFailure: true,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(status: CategoriesStatus.failure, failure: failure),
      ),
    );
  }

  void setSearchQuery(String query) {
    final normalized = query.trim();
    if (normalized == state.searchQuery) return;
    emit(state.copyWith(searchQuery: normalized));
  }

  void applyFilter({
    required CategoriesFilterType filterType,
    required CategoriesSortBy sortBy,
  }) {
    if (filterType == state.filterType && sortBy == state.sortBy) return;
    emit(state.copyWith(filterType: filterType, sortBy: sortBy));
  }

  void resetFilters() {
    if (!state.hasActiveFilter) return;
    emit(
      state.copyWith(
        filterType: CategoriesFilterType.all,
        sortBy: CategoriesSortBy.featured,
      ),
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('CategoriesCubit disposed');
    return super.close();
  }
}
