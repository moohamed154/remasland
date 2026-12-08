import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remas_land/app/router/go_router_refresh_stream.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/app/shell/main_shell_screen.dart';
import 'package:remas_land/core/constants/app_hero_tags.dart';
import 'package:remas_land/core/di/injection.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/login_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/register_cubit.dart';
import 'package:remas_land/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:remas_land/features/auth/presentation/screens/login_screen.dart';
import 'package:remas_land/features/auth/presentation/screens/register_screen.dart';
import 'package:remas_land/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:remas_land/features/cart/presentation/screens/cart_screen.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:remas_land/features/categories/presentation/cubit/category_products_cubit.dart';
import 'package:remas_land/features/categories/presentation/screens/categories_screen.dart';
import 'package:remas_land/features/categories/presentation/screens/category_products_screen.dart';
import 'package:remas_land/features/chatbot/presentation/cubit/chatbot_cubit.dart';
import 'package:remas_land/features/chatbot/presentation/screens/chatbot_screen.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';
import 'package:remas_land/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:remas_land/features/checkout/presentation/cubit/order_success_cubit.dart';
import 'package:remas_land/features/checkout/presentation/cubit/payment_cubit.dart';
import 'package:remas_land/features/checkout/presentation/screens/order_success_screen.dart';
import 'package:remas_land/features/checkout/presentation/screens/payment_screen.dart';
import 'package:remas_land/features/home/presentation/cubit/home_cubit.dart';
import 'package:remas_land/features/home/presentation/screens/home_screen.dart';
import 'package:remas_land/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:remas_land/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:remas_land/features/product_details/presentation/cubit/product_details_cubit.dart';
import 'package:remas_land/features/product_details/presentation/screens/product_details_screen.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:remas_land/features/profile/presentation/screens/delivery_addresses_screen.dart';
import 'package:remas_land/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:remas_land/features/profile/presentation/screens/help_support_screen.dart';
import 'package:remas_land/features/profile/presentation/screens/my_orders_screen.dart';
import 'package:remas_land/features/profile/presentation/screens/payment_methods_screen.dart';
import 'package:remas_land/features/profile/presentation/screens/profile_screen.dart';
import 'package:remas_land/features/splash/presentation/screens/splash_screen.dart';
import 'package:remas_land/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:remas_land/features/wishlist/presentation/screens/wishlist_screen.dart';

/// Creates the application [GoRouter] bound to [SessionCubit] with
/// `StatefulShellRoute.indexedStack` preserving all 5 main tab states.
GoRouter createAppRouter(
  SessionCubit sessionCubit, {
  String initialLocation = AppRoutes.splash,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: GoRouterRefreshStream(sessionCubit.stream),
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location == AppRoutes.splash) return null;

      final isAuthenticated = sessionCubit.state.isAuthenticated;
      final isAuthRoute =
          location == AppRoutes.login ||
          location == AppRoutes.register ||
          location == AppRoutes.forgotPassword;

      if (!isAuthenticated && !isAuthRoute) {
        return AppRoutes.login;
      }
      if (isAuthenticated && isAuthRoute) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => BlocProvider<LoginCubit>(
          create: (_) => sl<LoginCubit>(),
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => BlocProvider<RegisterCubit>(
          create: (_) => sl<RegisterCubit>(),
          child: const RegisterScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => BlocProvider<ForgotPasswordCubit>(
          create: (_) => sl<ForgotPasswordCubit>(),
          child: const ForgotPasswordScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.categoryProducts,
        builder: (context, state) {
          final categoryKey = state.pathParameters['categoryKey'] ?? 'all';
          final heroArgs = state.extra is CategoryHeroArgs
              ? state.extra! as CategoryHeroArgs
              : null;
          return BlocProvider<CategoryProductsCubit>(
            create: (_) {
              final cubit = sl<CategoryProductsCubit>();
              unawaited(cubit.loadProducts(categoryKey));
              return cubit;
            },
            child: CategoryProductsScreen(
              categoryKey: categoryKey,
              heroTag: heroArgs?.heroTag,
              iconAsset: heroArgs?.iconAsset,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.productDetails,
        builder: (context, state) {
          final productId = state.pathParameters['productId'] ?? '';
          final heroArgs = state.extra is ProductHeroArgs
              ? state.extra! as ProductHeroArgs
              : null;
          return BlocProvider<ProductDetailsCubit>(
            create: (_) {
              final cubit = sl<ProductDetailsCubit>();
              unawaited(cubit.loadProduct(productId));
              return cubit;
            },
            child: ProductDetailsScreen(
              productId: productId,
              heroTag: heroArgs?.heroTag,
              previewImageAsset: heroArgs?.previewImageAsset,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.payment,
        builder: (context, state) => BlocProvider<PaymentCubit>(
          create: (_) {
            final cubit = sl<PaymentCubit>();
            unawaited(cubit.loadCheckout());
            return cubit;
          },
          child: const PaymentScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.orderSuccess,
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          final initialOrder = state.extra is CheckoutOrder
              ? state.extra! as CheckoutOrder
              : null;
          return BlocProvider<OrderSuccessCubit>(
            create: (_) {
              final cubit = OrderSuccessCubit(
                sl<CheckoutRepository>(),
                initialOrder: initialOrder,
              );
              if (initialOrder == null && orderId.isNotEmpty) {
                unawaited(cubit.loadOrder(orderId));
              }
              return cubit;
            },
            child: OrderSuccessScreen(orderId: orderId),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) {
          final existingCubit = state.extra is ProfileCubit
              ? state.extra! as ProfileCubit
              : null;
          if (existingCubit != null) {
            return BlocProvider<ProfileCubit>.value(
              value: existingCubit,
              child: const EditProfileScreen(),
            );
          }
          return BlocProvider<ProfileCubit>(
            create: (_) {
              final cubit = sl<ProfileCubit>();
              unawaited(cubit.loadProfile());
              return cubit;
            },
            child: const EditProfileScreen(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.myOrders,
        builder: (context, state) {
          final existingCubit = state.extra is ProfileCubit
              ? state.extra! as ProfileCubit
              : null;
          if (existingCubit != null) {
            return BlocProvider<ProfileCubit>.value(
              value: existingCubit,
              child: const MyOrdersScreen(),
            );
          }
          return BlocProvider<ProfileCubit>(
            create: (_) => sl<ProfileCubit>(),
            child: const MyOrdersScreen(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.deliveryAddresses,
        builder: (context, state) {
          final existingCubit = state.extra is ProfileCubit
              ? state.extra! as ProfileCubit
              : null;
          if (existingCubit != null) {
            return BlocProvider<ProfileCubit>.value(
              value: existingCubit,
              child: const DeliveryAddressesScreen(),
            );
          }
          return BlocProvider<ProfileCubit>(
            create: (_) {
              final cubit = sl<ProfileCubit>();
              unawaited(cubit.loadProfile());
              return cubit;
            },
            child: const DeliveryAddressesScreen(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.paymentMethods,
        builder: (context, state) => const PaymentMethodsScreen(),
      ),
      GoRoute(
        path: AppRoutes.helpSupport,
        builder: (context, state) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => BlocProvider<NotificationsCubit>(
          create: (_) {
            final cubit = sl<NotificationsCubit>();
            unawaited(cubit.loadNotifications());
            return cubit;
          },
          child: const NotificationsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.wishlist,
        builder: (context, state) => BlocProvider<WishlistCubit>(
          create: (_) {
            final cubit = sl<WishlistCubit>();
            unawaited(cubit.loadWishlist());
            return cubit;
          },
          child: const WishlistScreen(),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          // Branch 0: Home
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => BlocProvider<HomeCubit>(
                  create: (_) {
                    final cubit = sl<HomeCubit>();
                    unawaited(cubit.loadHome());
                    return cubit;
                  },
                  child: const HomeScreen(),
                ),
              ),
            ],
          ),
          // Branch 1: Categories
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.categories,
                builder: (context, state) => BlocProvider<CategoriesCubit>(
                  create: (_) {
                    final cubit = sl<CategoriesCubit>();
                    unawaited(cubit.loadCategories());
                    return cubit;
                  },
                  child: const CategoriesScreen(),
                ),
              ),
            ],
          ),
          // Branch 2: Cart
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.cart,
                builder: (context, state) => BlocProvider<CartCubit>(
                  create: (_) {
                    final cubit = sl<CartCubit>();
                    unawaited(cubit.loadCart());
                    return cubit;
                  },
                  child: const CartScreen(),
                ),
              ),
            ],
          ),
          // Branch 3: Chatbot
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.chatbot,
                builder: (context, state) => BlocProvider<ChatbotCubit>(
                  create: (_) {
                    final cubit = sl<ChatbotCubit>();
                    unawaited(cubit.loadHistory());
                    return cubit;
                  },
                  child: const ChatbotScreen(),
                ),
              ),
            ],
          ),
          // Branch 4: Profile
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => BlocProvider<ProfileCubit>(
                  create: (_) {
                    final cubit = sl<ProfileCubit>();
                    unawaited(cubit.loadProfile());
                    return cubit;
                  },
                  child: const ProfileScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
