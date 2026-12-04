import 'package:dio/dio.dart';
import 'package:remas_land/core/localization/cubit/locale_cubit.dart';

/// Automatically syncs the active UI locale (`ar` / `en`) via `Accept-Language`.
class LanguageInterceptor extends Interceptor {
  LanguageInterceptor(this._localeCubit);

  final LocaleCubit _localeCubit;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = _localeCubit.state.languageCode;
    handler.next(options);
  }
}
