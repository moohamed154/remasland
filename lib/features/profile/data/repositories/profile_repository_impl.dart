import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/storage_keys.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/core/storage/local_storage.dart';
import 'package:remas_land/features/profile/data/datasources/profile_remote_ds.dart';
import 'package:remas_land/features/profile/data/models/profile_models.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';
import 'package:remas_land/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._remoteDataSource, {this.localStorage});

  final ProfileRemoteDataSource _remoteDataSource;
  final LocalStorage? localStorage;
  int? _lastUserId;

  CancelToken? _asToken(Object? token) => token is CancelToken ? token : null;

  UserProfile _mergeLocalExtras(
    UserProfile profile, {
    ProfileGender? fallbackGender,
    String? fallbackBirthDate,
  }) {
    _lastUserId = profile.id;
    final storedGender = localStorage != null
        ? ProfileModels.parseGender(
            localStorage!.getString(StorageKeys.profileGender(profile.id)),
          )
        : null;
    final storedBirthDate = localStorage?.getString(
      StorageKeys.profileBirthDate(profile.id),
    );
    return profile.copyWith(
      gender: profile.gender ?? fallbackGender ?? storedGender,
      birthDate:
          profile.birthDate ??
          fallbackBirthDate ??
          (storedBirthDate != null && storedBirthDate.isNotEmpty
              ? storedBirthDate
              : null),
    );
  }

  Future<void> _persistLocalExtras(
    int userId, {
    ProfileGender? gender,
    String? birthDate,
  }) async {
    final storage = localStorage;
    if (storage == null) return;
    if (gender != null) {
      await storage.setString(StorageKeys.profileGender(userId), gender.name);
    }
    if (birthDate != null && birthDate.isNotEmpty) {
      await storage.setString(StorageKeys.profileBirthDate(userId), birthDate);
    }
  }

  Future<void> _clearLocalExtras() async {
    final storage = localStorage;
    final userId = _lastUserId;
    if (storage == null || userId == null) return;
    await storage.remove(StorageKeys.profileGender(userId));
    await storage.remove(StorageKeys.profileBirthDate(userId));
    _lastUserId = null;
  }

  @override
  Future<Result<UserProfile>> fetchProfile({
    Object? cancelToken,
    bool forceRefresh = false,
  }) {
    return safeApiCall(() async {
      final profile = await _remoteDataSource.fetchProfile(
        cancelToken: _asToken(cancelToken),
        forceRefresh: forceRefresh,
      );
      return _mergeLocalExtras(profile);
    });
  }

  @override
  Future<Result<UserProfile>> updateProfile({
    String? name,
    String? phone,
    String? email,
    String? addressLabel,
    String? addressLine,
    String? avatarBase64,
    bool removeAvatar = false,
    ProfileGender? gender,
    String? birthDate,
    Object? cancelToken,
  }) {
    return safeApiCall(() async {
      final profile = await _remoteDataSource.updateProfile(
        name: name,
        phone: phone,
        email: email,
        addressLabel: addressLabel,
        addressLine: addressLine,
        avatarBase64: avatarBase64,
        removeAvatar: removeAvatar,
        gender: gender,
        birthDate: birthDate,
        cancelToken: _asToken(cancelToken),
      );
      await _persistLocalExtras(
        profile.id,
        gender: profile.gender ?? gender,
        birthDate: profile.birthDate ?? birthDate,
      );
      return _mergeLocalExtras(
        profile,
        fallbackGender: gender,
        fallbackBirthDate: birthDate,
      );
    });
  }

  @override
  Future<Result<List<ProfileOrderSummary>>> fetchMyOrders({
    Object? cancelToken,
  }) {
    return safeApiCall(
      () => _remoteDataSource.fetchMyOrders(cancelToken: _asToken(cancelToken)),
    );
  }

  @override
  Future<Result<void>> logout() {
    return safeApiCall(() async {
      await _clearLocalExtras();
      await _remoteDataSource.logout();
    });
  }

  @override
  Future<Result<void>> deleteAccount() {
    return safeApiCall(() async {
      await _clearLocalExtras();
      await _remoteDataSource.deleteAccount();
    });
  }
}
