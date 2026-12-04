import 'dart:io';

import 'package:dio/dio.dart';
import 'package:remas_land/core/errors/failures.dart';

/// Maps raw [DioException] instances into typed [AppFailure] values.
abstract final class DioErrorMapper {
  static AppFailure map(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutFailure();

      case DioExceptionType.connectionError:
        return const NetworkFailure();

      case DioExceptionType.badCertificate:
        return const ServerFailure(message: 'Untrusted SSL certificate.');

      case DioExceptionType.cancel:
        return const UnknownFailure(message: 'Request cancelled.');

      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return const NetworkFailure();
        }
        return UnknownFailure(message: error.message);

      case DioExceptionType.badResponse:
        return _mapStatusCode(error.response);
    }
  }

  static AppFailure _mapStatusCode(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;
    final backendMessage = _extractMessage(data);

    return switch (statusCode) {
      400 || 422 => ValidationFailure(
        message: backendMessage,
        fieldErrors: _extractFieldErrors(data),
      ),
      401 => UnauthorizedFailure(message: backendMessage),
      403 => ForbiddenFailure(message: backendMessage),
      404 => NotFoundFailure(message: backendMessage),
      429 => RateLimitFailure(
        message: backendMessage,
        retryAfterSeconds: _parseRetryAfter(response?.headers),
      ),
      final int code when code >= 500 => ServerFailure(
        message: backendMessage,
        statusCode: code,
      ),
      _ => UnknownFailure(message: backendMessage),
    };
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is String && msg.isNotEmpty) return msg;
    }
    return null;
  }

  static Map<String, String> _extractFieldErrors(dynamic data) {
    if (data is! Map<String, dynamic>) return const <String, String>{};
    final errors = data['errors'];
    if (errors is! Map<String, dynamic>) return const <String, String>{};

    final result = <String, String>{};
    for (final entry in errors.entries) {
      final value = entry.value;
      if (value is List && value.isNotEmpty) {
        result[entry.key] = value.first.toString();
      } else if (value is String) {
        result[entry.key] = value;
      }
    }
    return result;
  }

  static int? _parseRetryAfter(Headers? headers) {
    final raw = headers?.value('retry-after');
    return raw != null ? int.tryParse(raw) : null;
  }
}
