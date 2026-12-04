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
    const defaultProductionUrl = 'https://remas-land-api.vercel.app/api/v1';

    return EnvConfig(
      baseUrl: definedUrl.isNotEmpty ? definedUrl : defaultProductionUrl,
      enableLogging: !kReleaseMode,
    );
  }

  final String baseUrl;
  final bool enableLogging;
  final String appName;
}
