/// Centralized asset paths matching downloaded Figma assets.
/// Never hardcode raw asset strings inside UI widgets.
abstract final class AppAssets {
  // Images
  static const String logo = 'assets/images/remas_land_logo.png';

  // Brand & Background SVGs
  static const String splashUnderlineLight =
      'assets/icons/splash_underline_light.svg';
  static const String splashUnderlineDark =
      'assets/icons/splash_underline_dark.svg';
  static const String loginWaveLight = 'assets/icons/login_wave_light.svg';
  static const String loginWaveDark = 'assets/icons/login_wave_dark.svg';

  // Form & Action Icons (SVG)
  static const String icUser = 'assets/icons/ic_user.svg';
  static const String icLock = 'assets/icons/ic_lock.svg';
  static const String icEye = 'assets/icons/ic_eye.svg';
  static const String icArrowForward = 'assets/icons/ic_arrow_forward.svg';

  // Social Brand Icons (SVG)
  static const String icGoogle = 'assets/icons/ic_google.svg';
  static const String icAppleLight = 'assets/icons/ic_apple_light.svg';
  static const String icAppleDark = 'assets/icons/ic_apple_dark.svg';
  static const String icFacebook = 'assets/icons/ic_facebook.svg';
}
