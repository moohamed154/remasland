import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';

enum CategoriesStatus { initial, loading, success, failure }

/// Immutable [Equatable] state for the Categories screen.
class CategoriesState extends Equatable {
  const CategoriesState({
    this.status = CategoriesStatus.initial,
    this.categories = const <DairyCategory>[],
    this.searchQuery = '',
    this.failure,
  });

  final CategoriesStatus status;
  final List<DairyCategory> categories;
  final String searchQuery;
  final AppFailure? failure;

  CategoriesState copyWith({
    CategoriesStatus? status,
    List<DairyCategory>? categories,
    String? searchQuery,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return CategoriesState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    categories,
    searchQuery,
    failure,
  ];
}
