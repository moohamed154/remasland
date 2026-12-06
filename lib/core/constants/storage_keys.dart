/// Keys for LocalStorage (non-sensitive preferences) and SecureStorage (tokens).
abstract final class StorageKeys {
  // Non-sensitive preferences (SharedPreferences)
  static const String themeMode = 'pref_theme_mode';
  static const String localeCode = 'pref_locale_code';
  static String profileGender(int userId) => 'pref_profile_gender_$userId';
  static String profileBirthDate(int userId) =>
      'pref_profile_birth_date_$userId';
  static String profileNationality(int userId) =>
      'pref_profile_nationality_$userId';
  static String profilePhone(int userId) => 'pref_profile_phone_$userId';

  // Pending profile extras captured at registration before userId is known
  static const String pendingProfileEmail = 'pref_pending_profile_email';
  static const String pendingProfileGender = 'pref_pending_profile_gender';
  static const String pendingProfileBirthDate =
      'pref_pending_profile_birth_date';
  static const String pendingProfileNationality =
      'pref_pending_profile_nationality';
  static const String pendingProfilePhone = 'pref_pending_profile_phone';

  // Sensitive secrets (FlutterSecureStorage ONLY)
  static const String accessToken = 'secure_access_token';
  static const String refreshToken = 'secure_refresh_token';
}
