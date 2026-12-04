import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remas_land/app/foundation_placeholder_screen.dart';
import 'package:remas_land/app/router/go_router_refresh_stream.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/di/injection.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/login_cubit.dart';
import 'package:remas_land/features/auth/presentation/screens/login_screen.dart';
import 'package:remas_land/features/splash/presentation/screens/splash_screen.dart';

/// Creates the application [GoRouter] bound to [SessionCubit] for auth guards.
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
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const FoundationPlaceholderScreen(),
      ),
    ],
  );
}
