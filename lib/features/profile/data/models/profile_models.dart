import 'package:remas_land/features/profile/domain/entities/user_profile.dart';

abstract final class ProfileModels {
  static ProfileGender? parseGender(Object? raw) {
    final value = raw?.toString().trim().toLowerCase();
    return switch (value) {
      'male' => ProfileGender.male,
      'female' => ProfileGender.female,
      'prefer_not_to_say' || 'prefernottosay' => ProfileGender.preferNotToSay,
      _ => null,
    };
  }

  static String serializeGender(ProfileGender gender) {
    return switch (gender) {
      ProfileGender.male => 'male',
      ProfileGender.female => 'female',
      ProfileGender.preferNotToSay => 'prefer_not_to_say',
    };
  }

  static UserProfile profileFromJson(Map<String, dynamic> json) {
    final rawBirthDate = (json['birth_date'] ?? json['date_of_birth'])
        ?.toString()
        .trim();
    final rawNationality = json['nationality']?.toString().trim();
    return UserProfile(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? 'Mohamed Ahmed').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      points: (json['points'] as num?)?.toInt() ?? 0,
      ordersCount: (json['orders_count'] as num?)?.toInt() ?? 0,
      wishlistCount: (json['wishlist_count'] as num?)?.toInt() ?? 0,
      addressLabel: (json['address_label'] ?? 'Home').toString(),
      addressLine: (json['address_line'] ?? '').toString(),
      avatarBase64: (json['avatar_base64'] as String?)?.trim().isEmpty ?? true
          ? null
          : (json['avatar_base64'] as String).trim(),
      nationality: rawNationality != null && rawNationality.isNotEmpty
          ? rawNationality
          : null,
      gender: parseGender(json['gender']),
      birthDate: rawBirthDate != null && rawBirthDate.isNotEmpty
          ? rawBirthDate
          : null,
    );
  }

  static ProfileOrderSummary orderSummaryFromJson(Map<String, dynamic> json) {
    final items = json['items'] as List<dynamic>? ?? const <dynamic>[];
    return ProfileOrderSummary(
      id: (json['id'] ?? '').toString(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      status: (json['status'] ?? 'preparing').toString(),
      itemCount: items.length,
      paymentLabel: (json['payment_label'] ?? '').toString(),
      createdAt: json['created_at'] as String?,
    );
  }
}
