import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/features/home/domain/repositories/home_repository.dart';
import 'package:remas_land/features/home/presentation/cubit/home_state.dart';

/// Manages Home screen featured products, search filter, and hero carousel index.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeState());

  final HomeRepository _repository;
  CancelToken? _cancelToken;

  Future<void> loadHome() async {
    if (state.status == HomeStatus.loading) return;

    _cancelToken = CancelToken();
    emit(state.copyWith(status: HomeStatus.loading, clearFailure: true));

    final result = await _repository.fetchFeaturedProducts(
      cancelToken: _cancelToken,
    );

    if (isClosed) return;

    result.when(
      success: (products) => emit(
        state.copyWith(
          status: HomeStatus.success,
          products: products,
          clearFailure: true,
        ),
      ),
      failure: (failure) =>
          emit(state.copyWith(status: HomeStatus.failure, failure: failure)),
    );
  }

  void setSearchQuery(String query) {
    final normalized = query.trim();
    if (normalized == state.searchQuery) return;
    emit(state.copyWith(searchQuery: normalized));
  }

  void setBannerIndex(int index) {
    if (index == state.activeBannerIndex) return;
    emit(state.copyWith(activeBannerIndex: index));
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('HomeCubit disposed');
    return super.close();
  }
}
