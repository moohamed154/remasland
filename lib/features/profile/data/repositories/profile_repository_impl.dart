import 'package:dio/dio.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/features/profile/data/datasources/profile_remote_ds.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';
import 'package:remas_land/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remoteDataSource);

  final ProfileRemoteDataSource _remoteDataSource;

  CancelToken? _asToken(Object? token) => token is CancelToken ? token : null;

  @override
  Future<Result<UserProfile>> fetchProfile({
    Object? cancelToken,
    bool forceRefresh = false,
  }) {
    return safeApiCall(
      () => _remoteDataSource.fetchProfile(
        cancelToken: _asToken(cancelToken),
        forceRefresh: forceRefresh,
      ),
    );
  }

  @override
  Future<Result<UserProfile>> updateProfile({
    String? name,
    String? phone,
    String? addressLabel,
    String? addressLine,
    String? avatarBase64,
    bool removeAvatar = false,
    Object? cancelToken,
  }) {
    return safeApiCall(
      () => _remoteDataSource.updateProfile(
        name: name,
        phone: phone,
        addressLabel: addressLabel,
        addressLine: addressLine,
        avatarBase64: avatarBase64,
        removeAvatar: removeAvatar,
        cancelToken: _asToken(cancelToken),
      ),
    );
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
    return safeApiCall(_remoteDataSource.logout);
  }

  @override
  Future<Result<void>> deleteAccount() {
    return safeApiCall(_remoteDataSource.deleteAccount);
  }
}
