import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/core/network/dio_error_mapper.dart';

void main() {
  final requestOptions = RequestOptions(path: '/test');

  group('DioErrorMapper', () {
    test('maps connectionTimeout to TimeoutFailure', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.connectionTimeout,
      );
      expect(DioErrorMapper.map(error), const TimeoutFailure());
    });

    test('maps 401 badResponse to UnauthorizedFailure', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 401,
          data: <String, dynamic>{'message': 'Expired token'},
        ),
      );
      expect(
        DioErrorMapper.map(error),
        const UnauthorizedFailure(message: 'Expired token'),
      );
    });

    test('maps 422 badResponse to ValidationFailure with field errors', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 422,
          data: <String, dynamic>{
            'message': 'Invalid input',
            'errors': <String, dynamic>{
              'email': <String>['Email is already taken'],
            },
          },
        ),
      );
      expect(
        DioErrorMapper.map(error),
        const ValidationFailure(
          message: 'Invalid input',
          fieldErrors: <String, String>{'email': 'Email is already taken'},
        ),
      );
    });

    test('maps 429 badResponse to RateLimitFailure with Retry-After', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 429,
          headers: Headers.fromMap(<String, List<String>>{
            'retry-after': <String>['30'],
          }),
        ),
      );
      expect(
        DioErrorMapper.map(error),
        const RateLimitFailure(retryAfterSeconds: 30),
      );
    });
  });
}
