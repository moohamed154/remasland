import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';
import 'package:remas_land/features/profile/domain/repositories/profile_repository.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required this._repository,
    required this._sessionCubit,
    this._cartBadgeCubit,
  }) : super(const ProfileState());

  final ProfileRepository _repository;
  final SessionCubit _sessionCubit;
  final CartBadgeCubit? _cartBadgeCubit;
  CancelToken? _cancelToken;

  Future<void> loadProfile({bool forceRefresh = false}) async {
    _cancelToken?.cancel('Reloading profile');
    _cancelToken = CancelToken();
    if (forceRefresh || state.profile == null) {
      emit(state.copyWith(status: ProfileStatus.loading, clearFailure: true));
    }

    final result = await _repository.fetchProfile(
      cancelToken: _cancelToken,
      forceRefresh: forceRefresh,
    );
    if (isClosed) return;

    result.when(
      success: (profile) {
        emit(
          state.copyWith(
            status: ProfileStatus.success,
            profile: profile,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(state.copyWith(status: ProfileStatus.failure, failure: failure));
      },
    );
  }

  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? email,
    String? addressLabel,
    String? addressLine,
    String? avatarBase64,
    bool removeAvatar = false,
    String? nationality,
    ProfileGender? gender,
    String? birthDate,
  }) async {
    if (state.isSaving) return false;
    emit(state.copyWith(isSaving: true, clearFailure: true));

    final result = await _repository.updateProfile(
      name: name,
      phone: phone,
      email: email,
      addressLabel: addressLabel,
      addressLine: addressLine,
      avatarBase64: avatarBase64,
      removeAvatar: removeAvatar,
      nationality: nationality,
      gender: gender,
      birthDate: birthDate,
      cancelToken: _cancelToken,
    );
    if (isClosed) return false;

    final updated = result.when<bool>(
      success: (profile) {
        emit(
          state.copyWith(
            status: ProfileStatus.success,
            profile: profile,
            isSaving: false,
            clearFailure: true,
          ),
        );
        return true;
      },
      failure: (failure) {
        emit(state.copyWith(isSaving: false, failure: failure));
        return false;
      },
    );
    return updated;
  }

  Future<void> loadOrders() async {
    final result = await _repository.fetchMyOrders(cancelToken: _cancelToken);
    if (isClosed) return;

    result.when(
      success: (orders) {
        emit(state.copyWith(orders: orders, clearFailure: true));
      },
      failure: (failure) {
        emit(state.copyWith(failure: failure));
      },
    );
  }

  Future<void> signOut() async {
    if (state.isSigningOut) return;
    emit(state.copyWith(isSigningOut: true, clearFailure: true));

    // Best-effort server token revocation; always clear local session even offline.
    try {
      await _repository.logout();
    } finally {
      _cartBadgeCubit?.setCount(0);
      await _sessionCubit.logout();
    }
  }

  Future<void> deleteAccount() async {
    if (state.isSigningOut) return;
    emit(state.copyWith(isSigningOut: true, clearFailure: true));

    try {
      await _repository.deleteAccount();
    } finally {
      _cartBadgeCubit?.setCount(0);
      await _sessionCubit.logout();
    }
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('ProfileCubit disposed');
    return super.close();
  }
}
