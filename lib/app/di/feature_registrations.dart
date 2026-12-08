import 'package:remas_land/core/di/injection.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/session/notification_badge_cubit.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/storage/local_storage.dart';
import 'package:remas_land/features/auth/data/datasources/auth_remote_ds.dart';
import 'package:remas_land/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:remas_land/features/auth/domain/repositories/auth_repository.dart';
import 'package:remas_land/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/login_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/register_cubit.dart';
import 'package:remas_land/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:remas_land/features/cart/domain/repositories/cart_repository.dart';
import 'package:remas_land/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:remas_land/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:remas_land/features/categories/domain/repositories/categories_repository.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:remas_land/features/categories/presentation/cubit/category_products_cubit.dart';
import 'package:remas_land/features/chatbot/data/repositories/chatbot_repository_impl.dart';
import 'package:remas_land/features/chatbot/domain/repositories/chatbot_repository.dart';
import 'package:remas_land/features/chatbot/presentation/cubit/chatbot_cubit.dart';
import 'package:remas_land/features/checkout/data/datasources/checkout_remote_ds.dart';
import 'package:remas_land/features/checkout/data/repositories/checkout_repository_impl.dart';
import 'package:remas_land/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:remas_land/features/checkout/presentation/cubit/order_success_cubit.dart';
import 'package:remas_land/features/checkout/presentation/cubit/payment_cubit.dart';
import 'package:remas_land/features/home/data/repositories/home_repository_impl.dart';
import 'package:remas_land/features/home/domain/repositories/home_repository.dart';
import 'package:remas_land/features/home/presentation/cubit/home_cubit.dart';
import 'package:remas_land/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:remas_land/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:remas_land/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:remas_land/features/product_details/data/datasources/product_details_remote_ds.dart';
import 'package:remas_land/features/product_details/data/repositories/product_details_repository_impl.dart';
import 'package:remas_land/features/product_details/domain/repositories/product_details_repository.dart';
import 'package:remas_land/features/product_details/presentation/cubit/product_details_cubit.dart';
import 'package:remas_land/features/profile/data/datasources/profile_remote_ds.dart';
import 'package:remas_land/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:remas_land/features/profile/domain/repositories/profile_repository.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:remas_land/features/wishlist/data/repositories/wishlist_repository_impl.dart';
import 'package:remas_land/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:remas_land/features/wishlist/presentation/cubit/wishlist_cubit.dart';

/// Registers feature-level dependencies in `app/` to keep `core/` strictly acyclic.
void registerFeatureDependencies() {
  sl
    // Auth
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        sl<AuthRemoteDataSource>(),
        localStorage: sl<LocalStorage>(),
      ),
    )
    ..registerFactory<LoginCubit>(
      () => LoginCubit(
        authRepository: sl<AuthRepository>(),
        sessionCubit: sl<SessionCubit>(),
      ),
    )
    ..registerFactory<RegisterCubit>(
      () => RegisterCubit(authRepository: sl<AuthRepository>()),
    )
    ..registerFactory<ForgotPasswordCubit>(
      () => ForgotPasswordCubit(sl<AuthRepository>()),
    )
    // Home
    ..registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(sl<ApiClient>()),
    )
    ..registerFactory<HomeCubit>(
      () => HomeCubit(
        sl<HomeRepository>(),
        cartBadgeCubit: sl<CartBadgeCubit>(),
        catalogSyncCubit: sl<CatalogSyncCubit>(),
      ),
    )
    // Categories & Category Products
    ..registerLazySingleton<CategoriesRepository>(
      () => CategoriesRepositoryImpl(sl<ApiClient>()),
    )
    ..registerFactory<CategoriesCubit>(
      () => CategoriesCubit(sl<CategoriesRepository>()),
    )
    ..registerFactory<CategoryProductsCubit>(
      () => CategoryProductsCubit(
        repository: sl<CategoriesRepository>(),
        cartBadgeCubit: sl<CartBadgeCubit>(),
        catalogSyncCubit: sl<CatalogSyncCubit>(),
      ),
    )
    // Product Details
    ..registerLazySingleton<ProductDetailsRemoteDataSource>(
      () => ProductDetailsRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<ProductDetailsRepository>(
      () => ProductDetailsRepositoryImpl(sl<ProductDetailsRemoteDataSource>()),
    )
    ..registerFactory<ProductDetailsCubit>(
      () => ProductDetailsCubit(
        repository: sl<ProductDetailsRepository>(),
        cartBadgeCubit: sl<CartBadgeCubit>(),
        catalogSyncCubit: sl<CatalogSyncCubit>(),
      ),
    )
    // Cart
    ..registerLazySingleton<CartRepository>(
      () => CartRepositoryImpl(sl<ApiClient>()),
    )
    ..registerFactory<CartCubit>(
      () => CartCubit(
        repository: sl<CartRepository>(),
        cartBadgeCubit: sl<CartBadgeCubit>(),
      ),
    )
    // Wishlist
    ..registerLazySingleton<WishlistRepository>(
      () => WishlistRepositoryImpl(sl<ApiClient>()),
    )
    ..registerFactory<WishlistCubit>(
      () => WishlistCubit(
        repository: sl<WishlistRepository>(),
        cartBadgeCubit: sl<CartBadgeCubit>(),
        catalogSyncCubit: sl<CatalogSyncCubit>(),
      ),
    )
    // Checkout & Order Confirmation
    ..registerLazySingleton<CheckoutRemoteDataSource>(
      () => CheckoutRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<CheckoutRepository>(
      () => CheckoutRepositoryImpl(sl<CheckoutRemoteDataSource>()),
    )
    ..registerFactory<PaymentCubit>(
      () => PaymentCubit(
        repository: sl<CheckoutRepository>(),
        cartBadgeCubit: sl<CartBadgeCubit>(),
        catalogSyncCubit: sl<CatalogSyncCubit>(),
      ),
    )
    ..registerFactory<OrderSuccessCubit>(
      () => OrderSuccessCubit(sl<CheckoutRepository>()),
    )
    // Profile
    ..registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(
        sl<ProfileRemoteDataSource>(),
        localStorage: sl<LocalStorage>(),
      ),
    )
    ..registerFactory<ProfileCubit>(
      () => ProfileCubit(
        repository: sl<ProfileRepository>(),
        sessionCubit: sl<SessionCubit>(),
        cartBadgeCubit: sl<CartBadgeCubit>(),
      ),
    )
    // Notifications
    ..registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(sl<ApiClient>()),
    )
    ..registerFactory<NotificationsCubit>(
      () => NotificationsCubit(
        repository: sl<NotificationsRepository>(),
        badgeCubit: sl<NotificationBadgeCubit>(),
      ),
    )
    // Chatbot
    ..registerLazySingleton<ChatbotRepository>(
      () => ChatbotRepositoryImpl(sl<ApiClient>()),
    )
    ..registerFactory<ChatbotCubit>(
      () => ChatbotCubit(sl<ChatbotRepository>()),
    );
}
