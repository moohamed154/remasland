import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';

/// Pure Dart domain contract for Profile, Orders history, and Account lifecycle.
abstract interface class ProfileRepository {
  Future<Result<UserProfile>> fetchProfile({
    Object? cancelToken,
    bool forceRefresh = false,
  });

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
  });

  Future<Result<List<ProfileOrderSummary>>> fetchMyOrders({
    Object? cancelToken,
  });

  Future<Result<void>> logout();

  Future<Result<void>> deleteAccount();
}
