import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/app_router.dart';
import 'package:remas_land/core/di/injection.dart';
import 'package:remas_land/core/localization/cubit/locale_cubit.dart';
import 'package:remas_land/core/session/cart_badge_cubit.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/session/notification_badge_cubit.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/theme/app_theme.dart';
import 'package:remas_land/core/theme/cubit/theme_cubit.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Root widget wiring global Cubits, Material 3 Light/Dark themes, `intl` l10n,
/// and declarative `GoRouter` navigation.
class RemasLandApp extends StatefulWidget {
  const RemasLandApp({super.key, this.router});

  final GoRouter? router;

  @override
  State<RemasLandApp> createState() => _RemasLandAppState();
}

class _RemasLandAppState extends State<RemasLandApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = widget.router ?? createAppRouter(sl<SessionCubit>());
  }

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ThemeCubit>.value(value: sl<ThemeCubit>()),
        BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
        BlocProvider<SessionCubit>.value(value: sl<SessionCubit>()),
        BlocProvider<CartBadgeCubit>.value(value: sl<CartBadgeCubit>()),
        BlocProvider<NotificationBadgeCubit>.value(
          value: sl<NotificationBadgeCubit>(),
        ),
        BlocProvider<CatalogSyncCubit>.value(value: sl<CatalogSyncCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              return MaterialApp.router(
                debugShowCheckedModeBanner: false,
                onGenerateTitle: (context) =>
                    AppLocalizations.of(context).appName,
                themeMode: themeMode,
                theme: AppTheme.light(locale),
                darkTheme: AppTheme.dark(locale),
                // Avoid per-frame AnimatedTheme interpolation across all 5
                // IndexedStack tabs so Dark <-> Light switching stays lag-free.
                themeAnimationDuration: Duration.zero,
                locale: locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                routerConfig: _router,
              );
            },
          );
        },
      ),
    );
  }
}
