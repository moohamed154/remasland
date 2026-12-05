import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';

enum CategoriesStatus { initial, loading, success, failure }

enum CategoriesFilterType { all, dairy, offers, drinks }

enum CategoriesSortBy { featured, mostProducts, fewestProducts, alphabetical }

/// Immutable [Equatable] state for the Categories screen.
class CategoriesState extends Equatable {
  const CategoriesState({
    this.status = CategoriesStatus.initial,
    this.categories = const <DairyCategory>[],
    this.searchQuery = '',
    this.isSearching = false,
    this.filterType = CategoriesFilterType.all,
    this.sortBy = CategoriesSortBy.featured,
    this.failure,
  });

  final CategoriesStatus status;
  final List<DairyCategory> categories;
  final String searchQuery;
  final bool isSearching;
  final CategoriesFilterType filterType;
  final CategoriesSortBy sortBy;
  final AppFailure? failure;

  bool get hasActiveFilter =>
      filterType != CategoriesFilterType.all ||
      sortBy != CategoriesSortBy.featured;

  CategoriesState copyWith({
    CategoriesStatus? status,
    List<DairyCategory>? categories,
    String? searchQuery,
    bool? isSearching,
    CategoriesFilterType? filterType,
    CategoriesSortBy? sortBy,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return CategoriesState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearching: isSearching ?? this.isSearching,
      filterType: filterType ?? this.filterType,
      sortBy: sortBy ?? this.sortBy,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    categories,
    searchQuery,
    isSearching,
    filterType,
    sortBy,
    failure,
  ];
}
