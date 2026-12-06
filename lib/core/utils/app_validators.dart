import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Centralized form validators returning localized error messages.
abstract final class AppValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9]{8,15}$');

  static String? requiredField(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.validationRequired;
    }
    return null;
  }

  static String? email(String? value, AppLocalizations l10n) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.validationRequired;
    if (!_emailRegex.hasMatch(trimmed)) return l10n.validationInvalidEmail;
    return null;
  }

  static String? emailOrPhone(String? value, AppLocalizations l10n) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.validationRequired;
    final cleanPhone = trimmed.replaceAll(RegExp(r'[\s-]'), '');
    if (_emailRegex.hasMatch(trimmed) || _phoneRegex.hasMatch(cleanPhone)) {
      return null;
    }
    return l10n.validationInvalidEmailOrPhone;
  }

  static String? phone(String? value, AppLocalizations l10n) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.validationRequired;
    final cleanPhone = trimmed.replaceAll(RegExp(r'[\s-]'), '');
    if (!_phoneRegex.hasMatch(cleanPhone)) return l10n.validationInvalidPhone;
    return null;
  }

  static String? password(
    String? value,
    AppLocalizations l10n, {
    int minLength = 6,
  }) {
    if (value == null || value.isEmpty) return l10n.validationRequired;
    if (value.length < minLength) {
      return l10n.validationPasswordTooShort(minLength);
    }
    return null;
  }

  static String? confirmPassword(
    String? value,
    String original,
    AppLocalizations l10n,
  ) {
    if (value == null || value.isEmpty) return l10n.validationRequired;
    if (value != original) return l10n.validationPasswordsDoNotMatch;
    return null;
  }
}
