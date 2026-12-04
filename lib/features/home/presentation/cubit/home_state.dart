import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/features/home/domain/entities/home_product.dart';

enum HomeStatus { initial, loading, success, failure }

/// Immutable [Equatable] state for the Home screen.
class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.products = const <HomeProduct>[],
    this.searchQuery = '',
    this.activeBannerIndex = 0,
    this.failure,
  });

  final HomeStatus status;
  final List<HomeProduct> products;
  final String searchQuery;
  final int activeBannerIndex;
  final AppFailure? failure;

  HomeState copyWith({
    HomeStatus? status,
    List<HomeProduct>? products,
    String? searchQuery,
    int? activeBannerIndex,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      products: products ?? this.products,
      searchQuery: searchQuery ?? this.searchQuery,
      activeBannerIndex: activeBannerIndex ?? this.activeBannerIndex,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    products,
    searchQuery,
    activeBannerIndex,
    failure,
  ];
}
