import 'package:dio/dio.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/features/profile/data/models/profile_models.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';

abstract interface class ProfileRemoteDataSource {
  Future<UserProfile> fetchProfile({
    CancelToken? cancelToken,
    bool forceRefresh = false,
  });

  Future<UserProfile> updateProfile({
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
    CancelToken? cancelToken,
  });

  Future<List<ProfileOrderSummary>> fetchMyOrders({CancelToken? cancelToken});

  Future<void> logout();

  Future<void> deleteAccount();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  const ProfileRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<UserProfile> fetchProfile({
    CancelToken? cancelToken,
    bool forceRefresh = false,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.userProfile,
      cancelToken: cancelToken,
      forceRefresh: forceRefresh,
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    return ProfileModels.profileFromJson(data);
  }

  @override
  Future<UserProfile> updateProfile({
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
    CancelToken? cancelToken,
  }) async {
    final payload = <String, dynamic>{
      'name': ?name,
      'phone': ?phone,
      'email': ?email,
      'address_label': ?addressLabel,
      'address_line': ?addressLine,
      'nationality': ?nationality,
      if (gender != null) 'gender': ProfileModels.serializeGender(gender),
      'birth_date': ?birthDate,
      if (removeAvatar) 'avatar_base64': '' else 'avatar_base64': ?avatarBase64,
    };
    final response = await _apiClient.patch<Map<String, dynamic>>(
      ApiEndpoints.userProfile,
      data: payload,
      cancelToken: cancelToken,
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    return ProfileModels.profileFromJson(data);
  }

  @override
  Future<List<ProfileOrderSummary>> fetchMyOrders({
    CancelToken? cancelToken,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.orders,
      cancelToken: cancelToken,
    );
    final raw = response.data?['data'] as List<dynamic>? ?? const <dynamic>[];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ProfileModels.orderSummaryFromJson)
        .toList(growable: false);
  }

  @override
  Future<void> logout() async {
    await _apiClient.post<Map<String, dynamic>>(ApiEndpoints.logout);
  }

  @override
  Future<void> deleteAccount() async {
    await _apiClient.delete<Map<String, dynamic>>(ApiEndpoints.userProfile);
  }
}
