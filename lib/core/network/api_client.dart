import 'package:dio/dio.dart';
import 'package:remas_land/core/cache/api_cache_store.dart';
import 'package:remas_land/core/cache/cache_policy.dart';
import 'package:remas_land/core/config/env_config.dart';
import 'package:remas_land/core/localization/cubit/locale_cubit.dart';
import 'package:remas_land/core/network/interceptors/auth_interceptor.dart';
import 'package:remas_land/core/network/interceptors/cache_interceptor.dart';
import 'package:remas_land/core/network/interceptors/language_interceptor.dart';
import 'package:remas_land/core/network/interceptors/logging_interceptor.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/storage/secure_storage.dart';

/// Single centralized HTTP gateway wrapping [Dio].
///
/// Features must use [ApiClient] + `safeApiCall<T>` and never instantiate [Dio] directly.
class ApiClient {
  ApiClient({
    required EnvConfig config,
    required SecureStorage secureStorage,
    required SessionCubit sessionCubit,
    required LocaleCubit localeCubit,
    ApiCacheStore? cacheStore,
    Dio? dio,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: config.baseUrl,
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 15),
               sendTimeout: const Duration(seconds: 15),
               headers: const <String, String>{
                 'Accept': 'application/json',
                 'Content-Type': 'application/json',
               },
             ),
           ) {
    _dio.interceptors.addAll(<Interceptor>[
      LanguageInterceptor(localeCubit),
      AuthInterceptor(secureStorage, sessionCubit),
      if (cacheStore != null)
        CacheInterceptor(cacheStore: cacheStore, dio: _dio),
      if (config.enableLogging) RedactedLoggingInterceptor(),
    ]);
  }

  final Dio _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool forceRefresh = false,
  }) {
    final mergedOptions = forceRefresh
        ? (options ?? Options()).copyWith(
            extra: <String, dynamic>{
              ...?options?.extra,
              ApiCacheConfig.forceRefreshKey: true,
            },
          )
        : options;
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: mergedOptions,
      cancelToken: cancelToken,
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _dio.post<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
  );

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _dio.put<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
  );

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _dio.patch<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
  );

  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _dio.delete<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
  );
}
