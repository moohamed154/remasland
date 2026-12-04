import 'dart:developer' as developer;

import 'package:dio/dio.dart';

/// Development-only HTTP logger that redacts sensitive headers and body keys.
///
/// Never registered in release builds (`EnvConfig.enableLogging == false`).
class RedactedLoggingInterceptor extends Interceptor {
  static const Set<String> _sensitiveKeys = <String>{
    'authorization',
    'cookie',
    'set-cookie',
    'password',
    'confirm_password',
    'otp',
    'token',
    'access_token',
    'refresh_token',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    developer.log(
      '--> ${options.method} ${options.uri}\n'
      'Headers: ${_redactMap(options.headers)}\n'
      'Body: ${_redactDynamic(options.data)}',
      name: 'ApiClient',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    developer.log(
      '<-- ${response.statusCode} ${response.requestOptions.uri}',
      name: 'ApiClient',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      '<-- ERROR [${err.response?.statusCode}] ${err.requestOptions.uri}: ${err.message}',
      name: 'ApiClient',
    );
    handler.next(err);
  }

  Map<String, dynamic> _redactMap(Map<dynamic, dynamic> raw) {
    return raw.map((key, value) {
      final keyStr = key.toString();
      if (_sensitiveKeys.contains(keyStr.toLowerCase())) {
        return MapEntry<String, dynamic>(keyStr, '***REDACTED***');
      }
      return MapEntry<String, dynamic>(keyStr, _redactDynamic(value));
    });
  }

  dynamic _redactDynamic(dynamic data) {
    if (data is Map) return _redactMap(data);
    if (data is List) return data.map(_redactDynamic).toList();
    return data;
  }
}
