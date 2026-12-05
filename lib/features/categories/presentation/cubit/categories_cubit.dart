import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/utils/app_debouncer.dart';
import 'package:remas_land/features/categories/domain/repositories/categories_repository.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_state.dart';

/// Manages Categories list loading and server-side search, filter, and sort
/// with debounce and in-flight request cancellation.
class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(
    this._repository, {
    Duration searchDebounce = const Duration(milliseconds: 400),
  }) : _searchDebouncer = AppDebouncer(delay: searchDebounce),
       super(const CategoriesState());

  static final RegExp _multiSpace = RegExp(r'\s+');

  final CategoriesRepository _repository;
  final AppDebouncer _searchDebouncer;

  CancelToken? _cancelToken;
  int _requestSeq = 0;
  String? _lastFetchedSignature;

  String _normalizeQuery(String raw) => raw.trim().replaceAll(_multiSpace, ' ');

  String _signatureFor(
    String query,
    CategoriesFilterType filterType,
    CategoriesSortBy sortBy,
  ) => '$query|${filterType.name}|${sortBy.name}';

  Future<void> loadCategories({bool forceRefresh = false}) async {
    _searchDebouncer.cancel();
    await _fetchCategories(
      query: state.searchQuery,
      filterType: state.filterType,
      sortBy: state.sortBy,
      isSearch: false,
      forceRefresh: forceRefresh,
    );
  }

  void setSearchQuery(String query) {
    final normalized = _normalizeQuery(query);
    if (normalized == state.searchQuery) return;
    emit(state.copyWith(searchQuery: normalized));

    _searchDebouncer.run(() {
      if (isClosed) return;
      final sig = _signatureFor(normalized, state.filterType, state.sortBy);
      if (sig == _lastFetchedSignature &&
          state.status == CategoriesStatus.success) {
        return;
      }
      unawaited(
        _fetchCategories(
          query: normalized,
          filterType: state.filterType,
          sortBy: state.sortBy,
          isSearch: true,
        ),
      );
    });
  }

  void submitSearch(String query) {
    final normalized = _normalizeQuery(query);
    _searchDebouncer.cancel();
    if (normalized != state.searchQuery) {
      emit(state.copyWith(searchQuery: normalized));
    }
    final sig = _signatureFor(normalized, state.filterType, state.sortBy);
    if (sig == _lastFetchedSignature &&
        state.status == CategoriesStatus.success &&
        !state.isSearching) {
      return;
    }
    unawaited(
      _fetchCategories(
        query: normalized,
        filterType: state.filterType,
        sortBy: state.sortBy,
        isSearch: true,
      ),
    );
  }

  void clearSearch() {
    _searchDebouncer.cancel();
    if (state.searchQuery.isEmpty) return;
    emit(state.copyWith(searchQuery: ''));
    final sig = _signatureFor('', state.filterType, state.sortBy);
    if (sig == _lastFetchedSignature &&
        state.status == CategoriesStatus.success &&
        !state.isSearching) {
      return;
    }
    unawaited(
      _fetchCategories(
        query: '',
        filterType: state.filterType,
        sortBy: state.sortBy,
        isSearch: true,
      ),
    );
  }

  void applyFilter({
    required CategoriesFilterType filterType,
    required CategoriesSortBy sortBy,
  }) {
    if (filterType == state.filterType && sortBy == state.sortBy) return;
    _searchDebouncer.cancel();
    emit(state.copyWith(filterType: filterType, sortBy: sortBy));
    unawaited(
      _fetchCategories(
        query: state.searchQuery,
        filterType: filterType,
        sortBy: sortBy,
        isSearch: true,
      ),
    );
  }

  void resetFilters() {
    if (!state.hasActiveFilter) return;
    _searchDebouncer.cancel();
    emit(
      state.copyWith(
        filterType: CategoriesFilterType.all,
        sortBy: CategoriesSortBy.featured,
      ),
    );
    unawaited(
      _fetchCategories(
        query: state.searchQuery,
        filterType: CategoriesFilterType.all,
        sortBy: CategoriesSortBy.featured,
        isSearch: true,
      ),
    );
  }

  Future<void> _fetchCategories({
    required String query,
    required CategoriesFilterType filterType,
    required CategoriesSortBy sortBy,
    required bool isSearch,
    bool forceRefresh = false,
  }) async {
    final seq = ++_requestSeq;
    _cancelToken?.cancel('Superseded by newer categories request');
    final token = CancelToken();
    _cancelToken = token;

    if (isSearch && state.status == CategoriesStatus.success) {
      emit(state.copyWith(isSearching: true, clearFailure: true));
    } else {
      emit(
        state.copyWith(
          status: CategoriesStatus.loading,
          isSearching: isSearch,
          clearFailure: true,
        ),
      );
    }

    final result = await _repository.fetchCategories(
      query: query.isEmpty ? null : query,
      type: filterType == CategoriesFilterType.all ? null : filterType.name,
      sort: sortBy == CategoriesSortBy.featured ? null : sortBy.name,
      cancelToken: token,
      forceRefresh: forceRefresh,
    );
    if (isClosed || seq != _requestSeq) return;

    result.when(
      success: (categories) {
        _lastFetchedSignature = _signatureFor(query, filterType, sortBy);
        emit(
          state.copyWith(
            status: CategoriesStatus.success,
            categories: categories,
            isSearching: false,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          status: CategoriesStatus.failure,
          isSearching: false,
          failure: failure,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _searchDebouncer.dispose();
    _cancelToken?.cancel('CategoriesCubit disposed');
    return super.close();
  }
}
