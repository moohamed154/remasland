// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Remas Land';

  @override
  String get splashTagline => 'Unforgettable';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonOk => 'OK';

  @override
  String get themeLight => 'Light Mode';

  @override
  String get themeDark => 'Dark Mode';

  @override
  String get themeSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get errorNetwork =>
      'No internet connection. Please check your network and try again.';

  @override
  String get errorTimeout => 'Request timed out. Please try again.';

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorForbidden =>
      'You do not have permission to perform this action.';

  @override
  String get errorNotFound => 'The requested resource was not found.';

  @override
  String get errorRateLimit =>
      'Too many requests. Please wait a moment and try again.';

  @override
  String get errorServer =>
      'Something went wrong on the server. Please try again later.';

  @override
  String get errorValidation =>
      'Please check the entered information and try again.';

  @override
  String get errorUnknown => 'An unexpected error occurred. Please try again.';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationInvalidEmail => 'Please enter a valid email address';

  @override
  String get validationInvalidPhone => 'Please enter a valid phone number';

  @override
  String get validationInvalidEmailOrPhone =>
      'Please enter a valid email or phone number';

  @override
  String validationPasswordTooShort(int minLength) {
    return 'Password must be at least $minLength characters';
  }

  @override
  String get validationPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get authWelcomeBack => 'Welcome Back!';

  @override
  String get authSignInSubtitle => 'Sign in to your account';

  @override
  String get authEmailOrPhoneHint => 'Email or Phone Number';

  @override
  String get authPasswordHint => 'Password';

  @override
  String get authRememberMe => 'Remember Me';

  @override
  String get authForgotPassword => 'Forgot Password?';

  @override
  String get authLogin => 'Login';

  @override
  String get authOrContinueWith => 'Or continue with';

  @override
  String get authDontHaveAccount => 'Don\'t have an account?';

  @override
  String get authSignUp => 'Sign Up';

  @override
  String get authTogglePasswordVisibility => 'Toggle password visibility';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authContinueWithApple => 'Continue with Apple';

  @override
  String get authContinueWithFacebook => 'Continue with Facebook';

  @override
  String get foundationReadyTitle => 'Remas Land Foundation Ready';

  @override
  String get foundationReadySubtitle =>
      'Clean Architecture, Light/Dark Theme, Arabic/English RTL, GoRouter, GetIt, and Dio are configured and ready for UI designs.';

  @override
  String get toggleTheme => 'Switch Theme';

  @override
  String get toggleLanguage => 'Switch Language';
}
