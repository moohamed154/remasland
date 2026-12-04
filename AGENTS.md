# Remas Land — Flutter Engineering Rules

> **Current Phase: 1 (Lean MVP Core)**
> Do **NOT** build or scaffold items marked `[Phase 2]` or `[Phase 3]` unless this line is updated or the user explicitly asks for them.

**Stack:** Flutter 3.50 (`package:material_ui/material_ui.dart`) | Feature-First Clean Architecture | `flutter_bloc` (`Cubit`/`Bloc`) + `Equatable` | `go_router` | `dio` | `get_it` | Official `intl` (`.arb`, AR/EN + RTL) | Material 3 Light/Dark.

## AI Collaboration Rule
- **Ask, Don't Guess:** If any rule here conflicts with the user's request or seems impractical for the specific task, **stop and ask** instead of silently breaking the rule or inventing workarounds.

## Core Invariants (Defaults — Document Explicit Exceptions)
1. **Acyclic Dependencies:** `app/` -> `features/` & `core/`; `features/` -> `core/`; `core/` NEVER imports `app/` or `features/`; `domain/` NEVER imports Flutter, Dio, or storage.
2. **Inter-Feature Isolation:** Features communicate ONLY via `core/session/` (or shared `core/` contracts) and primitive GoRouter params — never another feature's `data/` or `presentation/`.
3. **Theme Tokens by Default:** Use `context.colorScheme` / `context.appColors` instead of hardcoded colors (exceptions: `Colors.transparent`, third-party brand marks).
4. **Design Tokens for Layout:** Use `AppSpacing`, `AppRadius`, and `AppDurations` for padding, gaps, radii, and motion (exceptions: structural values like `flex`, `1.0` hairline borders, `strokeWidth`, `CustomPainter` geometry).
5. **Localized UI & RTL:** Put all user-facing strings in `app_en.arb` + `app_ar.arb` (`context.l10n`). Default to `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`, and `BorderRadiusDirectional`.
6. **Unified Responsive & Accessible UI:** Use standard Flutter logical pixels + Design Tokens + `LayoutBuilder`/`Breakpoints`/`ConstrainedBox` (single path from phone to desktop — no `ScreenUtil`). Respect OS `textScaler` and `>= 48dp` touch targets.
7. **Target 120 FPS (8.33ms Budget):** Use `const`, `BlocSelector`/`buildWhen`, lazy builders, `RepaintBoundary` on heavy painters, `memCacheWidth` on network images, and `Isolate.run` only for heavy payloads (`> 50 KB`).
8. **Secure Auth & Unified API:** All HTTP calls go through `ApiClient` + `safeApiCall<T>` -> `Result<T>`. Tokens live ONLY in `flutter_secure_storage` (never `SharedPreferences`). Phase 1 handles `401` by wiping session & redirecting to Login; `[Phase 2]` upgrades to `QueuedInterceptor` token refresh.
9. **Server Load Protection:** Cancel `CancelToken` on `Cubit.close()`, lock `AppButton` during loading, debounce search (`400ms`), preserve tab state (`StatefulShellRoute`). `[Phase 2]` adds in-flight `GET` deduplication.
10. **Unified Skeleton Loading & Error UI:** NEVER build duplicate skeleton-only widgets or raw full-page `CircularProgressIndicator`s. Wrap the **real UI widget tree** in `AppSkeletonizer` / `SliverAppSkeletonizer` (`package:skeletonizer`) fed by lightweight `const` placeholder entities during loading. Render ALL screen/section errors via `AppErrorView` and transient error/success toasts via `AppFeedback`.
11. **Collision-Free Hero Animations (`AppHeroTags`):** Use `Hero` transitions for shared visual elements across pushed routes (product cards -> details, category icons -> category listings, brand logo across auth flows). Centralize all tags in `core/constants/app_hero_tags.dart` namespaced by origin surface (`home`, `cat`, `wishlist`, `related`) so `StatefulShellRoute.indexedStack` never throws duplicate-tag errors; pass launch args (`ProductHeroArgs` / `CategoryHeroArgs`) via GoRouter `extra` for flicker-free previews and use `AppHeroTags.roundedFlightShuttle` for rounded images.
12. **Verified Before Done:** Pass `dart format`, `flutter analyze --fatal-infos`, `dart run tool/check_architecture.dart`, and `flutter test`.

## Detailed Guides (Read On Demand)
- Architecture, Inter-Feature Comms, Flavors & DI -> `docs/rules/01-architecture-and-di.md`
- Theme, Tokens, UI Kit, `intl` L10n & Accessibility -> `docs/rules/02-theme-l10n-a11y.md`
- Responsive UI, Assets & 120 FPS Performance -> `docs/rules/03-responsive-assets-perf.md`
- BLoC/Cubit, Equatable, Caching & Pagination -> `docs/rules/04-state-cache-pagination.md`
- Networking, OWASP Security, Anti-Spam & Platform -> `docs/rules/05-network-security-antispam.md`
- Enforcement, CI, Dependencies, Git & Testing -> `docs/rules/06-enforcement-ci-git.md`
