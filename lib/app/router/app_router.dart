import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remas_land/app/foundation_placeholder_screen.dart';
import 'package:remas_land/app/router/go_router_refresh_stream.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/app/shell/main_shell_screen.dart';
import 'package:remas_land/core/di/injection.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/login_cubit.dart';
import 'package:remas_land/features/auth/presentation/screens/login_screen.dart';
import 'package:remas_land/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:remas_land/features/cart/presentation/screens/cart_screen.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:remas_land/features/categories/presentation/screens/categories_screen.dart';
import 'package:remas_land/features/home/presentation/cubit/home_cubit.dart';
import 'package:remas_land/features/home/presentation/screens/home_screen.dart';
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
      final isAuthRoute = location == AppRoutes.login;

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
          // Branch 3: Wishlist
          StatefulShellBranch(
            routes: <RouteBase>[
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
            ],
          ),
          // Branch 4: Profile (placeholder until Batch 4: Payment + Order Success + Profile)
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) =>
                    const FoundationPlaceholderScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
