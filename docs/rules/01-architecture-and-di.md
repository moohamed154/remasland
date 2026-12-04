# Architecture, Dependencies, Inter-Feature Comms, Flavors & DI

## 1. Acyclic Folder Structure (`lib/`)
`theme/` lives inside `core/theme/` so `core/extensions/` never imports upward from `app/`.

```text
lib/
├── main.dart                           # Entry point ([Phase 2]: main_dev / main_staging / main_prod)
├── bootstrap.dart                      # Global init, Error hooks, DI, Theme/Locale preload
├── l10n/
│   ├── app_en.arb                      # Template locale (English)
│   ├── app_ar.arb                      # Arabic translations
│   └── generated/                      # Auto-generated AppLocalizations
├── app/
│   ├── app.dart                        # Root MultiBlocProvider + MaterialApp.router
│   └── router/
│       ├── app_router.dart             # GoRouter, Auth guards
│       └── routes.dart                 # Route path constants
├── core/
│   ├── theme/                          # Lives in core/ (strictly acyclic!)
│   │   ├── app_theme.dart              # Light & Dark ThemeData (locale-aware fonts)
│   │   ├── app_colors.dart             # Raw brand palette (imported ONLY inside core/theme/)
│   │   ├── app_color_extension.dart    # Semantic ThemeExtension
│   │   ├── app_typography.dart         # Material 3 TextTheme
│   │   ├── tokens/                     # app_spacing.dart, app_radius.dart, app_durations.dart, app_shadows.dart
│   │   └── cubit/theme_cubit.dart      # ThemeMode persistence
│   ├── session/                        # Shared SessionCubit / SessionState (cross-feature bridge)
│   ├── config/                         # EnvConfig (baseUrl, flags)
│   ├── app_config/                     # [Phase 3] Force Update, Maintenance Mode, Feature Flags
│   ├── constants/                      # api_endpoints.dart, app_assets.dart
│   ├── di/                             # injection.dart (GetIt — optional injectable when > 10 features)
│   ├── errors/                         # sealed AppFailure, Exceptions
│   ├── extensions/                     # context_extensions.dart (l10n, colorScheme, appColors, breakpoints)
│   ├── localization/                   # LocaleCubit + persistence
│   ├── monitoring/                     # [Phase 3] Abstract AppLogger, AppAnalytics, AppCrashReporter
│   ├── network/                        # ApiClient, safeApiCall, ErrorMapper, Interceptors, [Phase 2] Deduplicator
│   ├── notifications/                  # [Phase 3] NotificationService + NotificationRouter
│   ├── pagination/                     # [Phase 2] PaginatedState<T>, AppPaginatedListView<T>
│   ├── permissions/                    # [Phase 3] AppPermissionService
│   ├── responsive/                     # AppBreakpoints, ResponsiveBuilder, ResponsiveCenter
│   ├── storage/                        # LocalStorage (Prefs), SecureStorage, [Phase 3] CacheDB
│   ├── utils/                          # AppValidators, AppFormatters, AppDebouncer
│   └── widgets/                        # Shared UI Kit (AppButton, AppTextField, etc.)
└── features/
    └── <feature_name>/
        ├── data/
        │   ├── datasources/            # <feature>_remote_ds.dart, <feature>_local_ds.dart
        │   ├── models/                 # DTOs (when API schema diverges from domain)
        │   └── repositories/           # <feature>_repository_impl.dart
        ├── domain/
        │   ├── entities/               # Pure Dart Equatable models
        │   ├── repositories/           # Abstract <feature>_repository.dart
        │   └── usecases/               # Only for complex or cross-repository logic
        └── presentation/
            ├── cubit/                  # <feature>_cubit.dart, <feature>_state.dart
            ├── screens/                # <feature>_screen.dart
            └── widgets/                # Feature-scoped widgets
```

## 2. Dependency Direction & Inter-Feature Communication
- **Strict DAG:** `app/` -> `features/` & `core/`; `features/` -> `core/`; inside a feature: `presentation/` -> `domain/` <- `data/`.
- **Pure Domain:** NEVER import `package:flutter/*`, `dio`, or storage plugins inside `domain/`.
- **Cross-Feature Communication (e.g., Auth <-> Home / Profile / Cart):**
  1. **Shared Session (`core/session/`):** Auth updates `SessionCubit` (`authenticated`, `unauthenticated`, `expired`). Other features and `GoRouter.redirect` listen to `core/session/` — never `features/auth/presentation/`.
  2. **Navigation Params:** Pass primitive IDs (e.g., `/product/:id`) via `GoRouter`, never mutable Cubits or data models.
  3. **Domain Events (when needed):** Emit typed events through a lightweight stream in `core/`.

## 3. Dependency Injection (`get_it`)
- Services, `ApiClient`, Storage, Repositories -> `registerLazySingleton`.
- Screen-scoped Cubits/Blocs -> `registerFactory`.
- Global Cubits (`ThemeCubit`, `LocaleCubit`, `SessionCubit`) -> singletons provided in `app.dart`.

## 4. Flavors, App Config & Monitoring
- **`[Phase 2]` Flavors (`dev`, `staging`, `prod`):** Separate entry points (`main_dev.dart`, `main_staging.dart`, `main_prod.dart`) with `EnvConfig` via `--dart-define-from-file=.env.<flavor>.json` (commit `.env.example.json` only) and distinct Bundle/Application IDs.
- **`[Phase 3]` App Config (`core/app_config/`):** Startup check for Force Update, Soft Update, Maintenance Mode, and Feature Flags.
- **`[Phase 3]` Monitoring (`core/monitoring/`):** Keep `AppLogger`, `AppAnalytics`, and `AppCrashReporter` behind abstract interfaces. Hook `FlutterError.onError` and `PlatformDispatcher.instance.onError` in `bootstrap.dart`. Track screen views via `GoRouter` observer; never log PII.
