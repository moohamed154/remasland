import 'package:flutter/foundation.dart';

/// Immutable environment configuration passed into `bootstrap()`.
@immutable
class EnvConfig {
  const EnvConfig({
    required this.baseUrl,
    required this.enableLogging,
    this.appName = 'Remas Land',
  });

  factory EnvConfig.fromEnvironment() {
    const definedUrl = String.fromEnvironment('API_BASE_URL');
    final defaultDevUrl =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:3000/api/v1'
        : 'http://localhost:3000/api/v1';

    return EnvConfig(
      baseUrl: definedUrl.isNotEmpty ? definedUrl : defaultDevUrl,
      enableLogging: !kReleaseMode,
    );
  }

  final String baseUrl;
  final bool enableLogging;
  final String appName;
}
