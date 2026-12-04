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
    return const EnvConfig(
      baseUrl: String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'https://api.remasland.example.com/api/v1',
      ),
      enableLogging: !kReleaseMode,
    );
  }

  final String baseUrl;
  final bool enableLogging;
  final String appName;
}
