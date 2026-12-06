import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/storage_keys.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/core/storage/local_storage.dart';
import 'package:remas_land/features/auth/data/datasources/auth_remote_ds.dart';
import 'package:remas_land/features/auth/domain/entities/auth_session.dart';
import 'package:remas_land/features/auth/domain/repositories/auth_repository.dart';

/// Concrete [AuthRepository] wrapping datasource calls in `safeApiCall`.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource, {this.localStorage});

  final AuthRemoteDataSource _remoteDataSource;
  final LocalStorage? localStorage;

  CancelToken? _asToken(Object? token) => token is CancelToken ? token : null;

  Future<void> _clearPendingRegistrationExtras() async {
    final storage = localStorage;
    if (storage == null) return;
    await storage.remove(StorageKeys.pendingProfileEmail);
    await storage.remove(StorageKeys.pendingProfileGender);
    await storage.remove(StorageKeys.pendingProfileBirthDate);
    await storage.remove(StorageKeys.pendingProfileNationality);
    await storage.remove(StorageKeys.pendingProfilePhone);
  }

  Future<void> _persistRegistrationExtras({
    required String? rawUserId,
    required String email,
    String? phone,
    String? birthDate,
    String? nationality,
    String? gender,
  }) async {
    final storage = localStorage;
    if (storage == null) return;

    await _clearPendingRegistrationExtras();
    final userId = int.tryParse(rawUserId?.trim() ?? '');
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = phone?.trim();
    final cleanBirthDate = birthDate?.trim();
    final cleanNationality = nationality?.trim();
    final cleanGender = gender?.trim();

    if (userId != null && userId > 0) {
      if (cleanGender != null && cleanGender.isNotEmpty) {
        await storage.setString(StorageKeys.profileGender(userId), cleanGender);
      }
      if (cleanBirthDate != null && cleanBirthDate.isNotEmpty) {
        await storage.setString(
          StorageKeys.profileBirthDate(userId),
          cleanBirthDate,
        );
      }
      if (cleanNationality != null && cleanNationality.isNotEmpty) {
        await storage.setString(
          StorageKeys.profileNationality(userId),
          cleanNationality,
        );
      }
      if (cleanPhone != null && cleanPhone.isNotEmpty) {
        await storage.setString(StorageKeys.profilePhone(userId), cleanPhone);
      }
      return;
    }

    // Fallback when /register response omits a numeric user ID: store pending
    // extras keyed to this registration's email/phone until login/profile fetch.
    if (cleanEmail.isNotEmpty) {
      await storage.setString(StorageKeys.pendingProfileEmail, cleanEmail);
    }
    if (cleanGender != null && cleanGender.isNotEmpty) {
      await storage.setString(StorageKeys.pendingProfileGender, cleanGender);
    }
    if (cleanBirthDate != null && cleanBirthDate.isNotEmpty) {
      await storage.setString(
        StorageKeys.pendingProfileBirthDate,
        cleanBirthDate,
      );
    }
    if (cleanNationality != null && cleanNationality.isNotEmpty) {
      await storage.setString(
        StorageKeys.pendingProfileNationality,
        cleanNationality,
      );
    }
    if (cleanPhone != null && cleanPhone.isNotEmpty) {
      await storage.setString(StorageKeys.pendingProfilePhone, cleanPhone);
    }
  }

  Future<void> _reconcilePendingExtrasOnLogin({
    required String identifier,
    required String? rawUserId,
  }) async {
    final storage = localStorage;
    if (storage == null) return;

    final pendingEmail = storage
        .getString(StorageKeys.pendingProfileEmail)
        ?.trim()
        .toLowerCase();
    final pendingPhone = storage
        .getString(StorageKeys.pendingProfilePhone)
        ?.trim();
    final cleanIdentifier = identifier.trim().toLowerCase();

    final matchesPending =
        (pendingEmail != null &&
            pendingEmail.isNotEmpty &&
            cleanIdentifier == pendingEmail) ||
        (pendingPhone != null &&
            pendingPhone.isNotEmpty &&
            identifier.trim() == pendingPhone);

    if (!matchesPending) {
      await _clearPendingRegistrationExtras();
      return;
    }

    final userId = int.tryParse(rawUserId?.trim() ?? '');
    if (userId != null && userId > 0) {
      final gender = storage.getString(StorageKeys.pendingProfileGender);
      final birthDate = storage.getString(StorageKeys.pendingProfileBirthDate);
      final nationality = storage.getString(
        StorageKeys.pendingProfileNationality,
      );
      if (gender != null && gender.isNotEmpty) {
        await storage.setString(StorageKeys.profileGender(userId), gender);
      }
      if (birthDate != null && birthDate.isNotEmpty) {
        await storage.setString(
          StorageKeys.profileBirthDate(userId),
          birthDate,
        );
      }
      if (nationality != null && nationality.isNotEmpty) {
        await storage.setString(
          StorageKeys.profileNationality(userId),
          nationality,
        );
      }
      if (pendingPhone != null && pendingPhone.isNotEmpty) {
        await storage.setString(StorageKeys.profilePhone(userId), pendingPhone);
      }
      await _clearPendingRegistrationExtras();
    }
  }

  @override
  Future<Result<AuthSession>> login({
    required String identifier,
    required String password,
    required bool rememberMe,
    Object? cancelToken,
  }) {
    return safeApiCall<AuthSession>(() async {
      final model = await _remoteDataSource.login(
        identifier: identifier,
        password: password,
        rememberMe: rememberMe,
        cancelToken: _asToken(cancelToken),
      );
      await _reconcilePendingExtrasOnLogin(
        identifier: identifier,
        rawUserId: model.userId,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Result<AuthSession>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? birthDate,
    String? nationality,
    String? gender,
    Object? cancelToken,
  }) {
    return safeApiCall<AuthSession>(() async {
      final model = await _remoteDataSource.register(
        name: name,
        email: email,
        phone: phone,
        birthDate: birthDate,
        nationality: nationality,
        gender: gender,
        password: password,
        cancelToken: _asToken(cancelToken),
      );
      await _persistRegistrationExtras(
        rawUserId: model.userId,
        email: email,
        phone: phone,
        birthDate: birthDate,
        nationality: nationality,
        gender: gender,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Result<String>> requestPasswordReset({
    required String identifier,
    Object? cancelToken,
  }) {
    return safeApiCall<String>(
      () => _remoteDataSource.requestPasswordReset(
        identifier: identifier,
        cancelToken: _asToken(cancelToken),
      ),
    );
  }

  @override
  Future<Result<void>> resetPassword({
    required String identifier,
    required String code,
    required String newPassword,
    Object? cancelToken,
  }) {
    return safeApiCall<void>(
      () => _remoteDataSource.resetPassword(
        identifier: identifier,
        code: code,
        newPassword: newPassword,
        cancelToken: _asToken(cancelToken),
      ),
    );
  }
}
