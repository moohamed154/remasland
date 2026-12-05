/// Keys for LocalStorage (non-sensitive preferences) and SecureStorage (tokens).
abstract final class StorageKeys {
  // Non-sensitive preferences (SharedPreferences)
  static const String themeMode = 'pref_theme_mode';
  static const String localeCode = 'pref_locale_code';
  static String profileGender(int userId) => 'pref_profile_gender_$userId';
  static String profileBirthDate(int userId) =>
      'pref_profile_birth_date_$userId';

  // Sensitive secrets (FlutterSecureStorage ONLY)
  static const String accessToken = 'secure_access_token';
  static const String refreshToken = 'secure_refresh_token';
}
