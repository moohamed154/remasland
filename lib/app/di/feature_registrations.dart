import 'package:remas_land/core/di/injection.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/features/auth/data/datasources/auth_remote_ds.dart';
import 'package:remas_land/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:remas_land/features/auth/domain/repositories/auth_repository.dart';
import 'package:remas_land/features/auth/presentation/cubit/login_cubit.dart';

/// Registers feature-level dependencies in `app/` to keep `core/` strictly acyclic.
void registerFeatureDependencies() {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl<AuthRemoteDataSource>()),
    )
    ..registerFactory<LoginCubit>(
      () => LoginCubit(
        authRepository: sl<AuthRepository>(),
        sessionCubit: sl<SessionCubit>(),
      ),
    );
}
