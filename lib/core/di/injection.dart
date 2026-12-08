import 'package:get_it/get_it.dart';
import 'package:remas_land/core/cache/api_cache_store.dart';
import 'package:remas_land/core/config/env_config.dart';
import 'package:remas_land/core/localization/cubit/locale_cubit.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/session/notification_badge_cubit.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/storage/local_storage.dart';
import 'package:remas_land/core/storage/secure_storage.dart';
import 'package:remas_land/core/theme/cubit/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Global service locator instance.
final GetIt sl = GetIt.instance;

/// Registers Phase 1 core dependencies in topological order.
Future<void> initDependencies(EnvConfig config) async {
  final prefs = await SharedPreferences.getInstance();

  sl
    ..registerSingleton<EnvConfig>(config)
    ..registerLazySingleton<LocalStorage>(() => SharedPrefsLocalStorage(prefs))
    ..registerLazySingleton<SecureStorage>(FlutterSecureStorageImpl.new)
    ..registerSingleton<ApiCacheStore>(
      ApiCacheStore(localStorage: sl<LocalStorage>()),
    )
    ..registerSingleton<ThemeCubit>(ThemeCubit(sl<LocalStorage>()))
    ..registerSingleton<LocaleCubit>(LocaleCubit(sl<LocalStorage>()))
    ..registerSingleton<SessionCubit>(
      SessionCubit(sl<SecureStorage>(), cacheStore: sl<ApiCacheStore>()),
    )
    ..registerSingleton<CartBadgeCubit>(CartBadgeCubit())
    ..registerSingleton<NotificationBadgeCubit>(NotificationBadgeCubit())
    ..registerSingleton<CatalogSyncCubit>(CatalogSyncCubit())
    ..registerLazySingleton<ApiClient>(
      () => ApiClient(
        config: sl<EnvConfig>(),
        secureStorage: sl<SecureStorage>(),
        sessionCubit: sl<SessionCubit>(),
        localeCubit: sl<LocaleCubit>(),
        cacheStore: sl<ApiCacheStore>(),
      ),
    );
}
