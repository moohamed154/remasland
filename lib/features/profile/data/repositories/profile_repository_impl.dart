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

  String? _nonEmpty(String? raw) {
    final trimmed = raw?.trim();
    return trimmed != null && trimmed.isNotEmpty ? trimmed : null;
  }

  Future<UserProfile> _mergeLocalExtras(
    UserProfile profile, {
    String? fallbackNationality,
    ProfileGender? fallbackGender,
    String? fallbackBirthDate,
  }) async {
    _lastUserId = profile.id;
    final storage = localStorage;

    final pendingGenderRaw = _nonEmpty(
      storage?.getString(StorageKeys.pendingProfileGender),
    );
    final pendingBirthDate = _nonEmpty(
      storage?.getString(StorageKeys.pendingProfileBirthDate),
    );
    final pendingNationality = _nonEmpty(
      storage?.getString(StorageKeys.pendingProfileNationality),
    );
    final pendingPhone = _nonEmpty(
      storage?.getString(StorageKeys.pendingProfilePhone),
    );

    // Migrate any pending registration extras into userId-scoped keys.
    if (storage != null &&
        profile.id > 0 &&
        (pendingGenderRaw != null ||
            pendingBirthDate != null ||
            pendingNationality != null ||
            pendingPhone != null)) {
      if (pendingGenderRaw != null) {
        await storage.setString(
          StorageKeys.profileGender(profile.id),
          pendingGenderRaw,
        );
      }
      if (pendingBirthDate != null) {
        await storage.setString(
          StorageKeys.profileBirthDate(profile.id),
          pendingBirthDate,
        );
      }
      if (pendingNationality != null) {
        await storage.setString(
          StorageKeys.profileNationality(profile.id),
          pendingNationality,
        );
      }
      if (pendingPhone != null) {
        await storage.setString(
          StorageKeys.profilePhone(profile.id),
          pendingPhone,
        );
      }
      await storage.remove(StorageKeys.pendingProfileEmail);
      await storage.remove(StorageKeys.pendingProfileEmail);
      await storage.remove(StorageKeys.pendingProfileGender);
      await storage.remove(StorageKeys.pendingProfileBirthDate);
      await storage.remove(StorageKeys.pendingProfileNationality);
      await storage.remove(StorageKeys.pendingProfilePhone);
    }

    final storedGender = storage != null
        ? ProfileModels.parseGender(
            storage.getString(StorageKeys.profileGender(profile.id)) ??
                pendingGenderRaw,
          )
        : null;
    final storedBirthDate = _nonEmpty(
      storage?.getString(StorageKeys.profileBirthDate(profile.id)) ??
          pendingBirthDate,
    );
    final storedNationality = _nonEmpty(
      storage?.getString(StorageKeys.profileNationality(profile.id)) ??
          pendingNationality,
    );
    final storedPhone = _nonEmpty(
      storage?.getString(StorageKeys.profilePhone(profile.id)) ?? pendingPhone,
    );

    return profile.copyWith(
      phone: _nonEmpty(profile.phone) ?? storedPhone ?? profile.phone,
      nationality:
          _nonEmpty(profile.nationality) ??
          _nonEmpty(fallbackNationality) ??
          storedNationality,
      gender: profile.gender ?? fallbackGender ?? storedGender,
      birthDate:
          _nonEmpty(profile.birthDate) ??
          _nonEmpty(fallbackBirthDate) ??
          storedBirthDate,
    );
  }

  Future<void> _persistLocalExtras(
    int userId, {
    String? phone,
    String? nationality,
    ProfileGender? gender,
    String? birthDate,
  }) async {
    final storage = localStorage;
    if (storage == null) return;
    if (gender != null) {
      await storage.setString(
        StorageKeys.profileGender(userId),
        ProfileModels.serializeGender(gender),
      );
    }
    final cleanBirthDate = _nonEmpty(birthDate);
    if (cleanBirthDate != null) {
      await storage.setString(
        StorageKeys.profileBirthDate(userId),
        cleanBirthDate,
      );
    }
    final cleanNationality = _nonEmpty(nationality);
    if (cleanNationality != null) {
      await storage.setString(
        StorageKeys.profileNationality(userId),
        cleanNationality,
      );
    }
    final cleanPhone = _nonEmpty(phone);
    if (cleanPhone != null) {
      await storage.setString(StorageKeys.profilePhone(userId), cleanPhone);
    }
  }

  Future<void> _clearLocalExtras() async {
    final storage = localStorage;
    if (storage == null) return;
    await storage.remove(StorageKeys.pendingProfileEmail);
    await storage.remove(StorageKeys.pendingProfileGender);
    await storage.remove(StorageKeys.pendingProfileBirthDate);
    await storage.remove(StorageKeys.pendingProfileNationality);
    await storage.remove(StorageKeys.pendingProfilePhone);
    final userId = _lastUserId;
    if (userId != null) {
      await storage.remove(StorageKeys.profileGender(userId));
      await storage.remove(StorageKeys.profileBirthDate(userId));
      await storage.remove(StorageKeys.profileNationality(userId));
      await storage.remove(StorageKeys.profilePhone(userId));
      _lastUserId = null;
    }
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
      return await _mergeLocalExtras(profile);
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
    String? nationality,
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
        nationality: nationality,
        gender: gender,
        birthDate: birthDate,
        cancelToken: _asToken(cancelToken),
      );
      await _persistLocalExtras(
        profile.id,
        phone: _nonEmpty(profile.phone) ?? phone,
        nationality: _nonEmpty(profile.nationality) ?? nationality,
        gender: profile.gender ?? gender,
        birthDate: _nonEmpty(profile.birthDate) ?? birthDate,
      );
      return await _mergeLocalExtras(
        profile,
        fallbackNationality: nationality,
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
