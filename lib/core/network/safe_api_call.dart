import 'package:dio/dio.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/dio_error_mapper.dart';

/// DRY wrapper around API calls so repositories never repeat `try/catch (DioException)`.
Future<Result<T>> safeApiCall<T>(Future<T> Function() call) async {
  try {
    final data = await call();
    return Success<T>(data);
  } on DioException catch (error) {
    return FailureResult<T>(DioErrorMapper.map(error));
  } on FormatException catch (error) {
    return FailureResult<T>(UnknownFailure(message: error.message));
  } on Exception catch (error) {
    return FailureResult<T>(UnknownFailure(message: error.toString()));
  }
}
