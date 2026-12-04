# Theme, Design Tokens, UI Kit, Localization (`intl`) & Accessibility

## 1. Design Tokens (Defaults + Reasonable Exceptions)
- Use `AppSpacing` (`xs=4`, `sm=8`, `md=12`, `lg=16`, `xl=24`, `xxl=32`, `pagePadding=24`), `AppRadius` (`sm=8`, `md=12`, `lg=14`, `xl=20`, `pill=999`), `AppDurations` (`fast=150ms`, `normal=250ms`, `slow=400ms`), and `AppShadows` for layout rhythm and surfaces.
- **Explicit Exceptions:** Structural values such as `flex: 2`, `1.0` hairline borders, `strokeWidth`, animation math, and `CustomPainter` control points do NOT need artificial constants.

## 2. Light & Dark Theme (`core/theme/`)
- Use `context.colorScheme` and `context.appColors` (`ThemeExtension`) everywhere in UI.
- **Explicit Exceptions:** `Colors.transparent` and fixed third-party brand marks (Google/Apple/Facebook logos).
- Raw hex colors live ONLY in `core/theme/app_colors.dart`.
- Preload saved `ThemeMode` in `bootstrap()` before `runApp` to prevent startup flicker.
- Verify every screen and custom painter in both Light and Dark modes.

## 3. Shared UI Kit, Skeletonizer Loading & Unified Error States (`core/widgets/`)
Build lean, reusable primitives in `lib/core/widgets/` and reuse them across **every** current and future feature (zero per-feature duplication):
- **Core Controls:** `AppButton` (variants, `isLoading` lock, `>= 48dp` target, tap throttle), `AppTextField`, `AppBrandHeader`.
- **Unified Loading (`AppSkeletonizer` & `SliverAppSkeletonizer` via `package:skeletonizer`):**
  - **NEVER** draw a separate duplicated skeleton widget tree (wastes code and drifts from the real layout) and **NEVER** show a raw full-page `Center(child: CircularProgressIndicator())` for data loading.
  - Always wrap the **actual feature widget tree** in `AppSkeletonizer(enabled: isLoading, child: ...)` (or `SliverAppSkeletonizer` inside `CustomScrollView`) and supply lightweight `const` placeholder entities ONLY while `isLoading == true`.
  - Never import `package:skeletonizer` directly in `features/` for styling — always go through `AppSkeletonizer` / `SliverAppSkeletonizer` so Light & True AMOLED Dark shimmer colors and OS `disableAnimations` (reduced motion) remain 100% consistent and zero-boilerplate.
  - Inline action buttons (`AppButton(isLoading: true)` / small inline submit buttons) keep compact inline spinners.
- **Unified Error UI (`AppErrorView` & `AppFeedback`):**
  - **Every** screen/section failure MUST render `AppErrorView(failure: state.failure, onRetry: ...)` (with `compact: true` for inline sections and `SliverToBoxAdapter` inside `CustomScrollView`) so every `AppFailure` subtype (`NetworkFailure`, `TimeoutFailure`, `UnauthorizedFailure`, `ServerFailure`, `RateLimitFailure`, `NotFoundFailure`, etc.) displays a consistent icon, localized title, localized message, and `Retry` CTA without duplicating error widgets.
  - **Every** transient error/success/info snackbar MUST go through `AppFeedback.showError(...)` / `AppFeedback.showSuccess(...)` / `AppFeedback.showInfo(...)` instead of hand-rolling raw `ScaffoldMessenger` bars across screens.
- **Collision-Free Hero Animations (`core/constants/app_hero_tags.dart`):**
  - Use `Hero` transitions whenever a shared visual element (product photo, category icon badge, brand logo) persists across a pushed/popped route transition (`Home`/`Categories`/`Wishlist`/`Related` -> `ProductDetails`, `Home`/`Categories` -> `CategoryProducts`, `Login` <-> `Register`/`ForgotPassword`).
  - **NEVER** hardcode raw string literals inside `Hero(tag: '...')` in `lib/features/` (enforced by `tool/check_architecture.dart`). Define every tag helper in `AppHeroTags`.
  - **IndexedStack Safety:** Because `StatefulShellRoute.indexedStack` keeps all 5 main tabs mounted simultaneously, ALWAYS namespace Hero tags by origin surface (`AppHeroTags.homeProduct`, `AppHeroTags.categoryProduct`, `AppHeroTags.wishlistProduct`, `AppHeroTags.relatedProduct`, `AppHeroTags.categoryIcon`, `AppHeroTags.homeCategoryIcon`) and omit `Hero` on skeleton placeholder items (`isLoading ? null : ...`) so duplicate-tag exceptions can never occur.
  - **Flicker-Free Flight:** Pass typed launch args (`ProductHeroArgs` / `CategoryHeroArgs`) via `GoRouter` `extra` so the destination renders the exact tapped image immediately during flight (before the API responds), and attach `flightShuttleBuilder: AppHeroTags.roundedFlightShuttle` on rounded image Heroes.
  - **Reduced Motion:** Always respect `MediaQuery.disableAnimationsOf(context)` on custom motion choreography (e.g., splash/banner/nav animations).
- **`[Phase 2]` Splash:** `flutter_native_splash` supporting Light & Dark modes with `preserve()` during `bootstrap()` -> `remove()` when initial route is ready.

## 4. Localization (`flutter_localizations` + `intl`) & RTL
- Put every user-facing string in BOTH `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, access via `context.l10n.<key>`, and use ICU syntax for plurals/placeholders.
- Use `core/utils/app_formatters.dart` (`intl` `DateFormat`/`NumberFormat`) for locale-aware formatting and `core/utils/app_validators.dart` for shared validation.
- Data/Domain return typed `AppFailure` codes; Presentation maps them to localized strings.
- **RTL:** Default to `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`, `BorderRadiusDirectional`, `TextAlign.start`, and directional icons (`matchTextDirection: true`).
- Switch Arabic/Latin fonts automatically in `AppTheme` based on active `Locale`.

## 5. Accessibility (a11y — WCAG AA)
- **Respect System Text Scaling:** NEVER disable or clamp `MediaQuery.textScalerOf(context)` globally. Build flexible layouts (`Expanded`, `Flexible`, `Wrap`, scrollable containers) that remain usable up to `1.5x–2.0x` text scale.
- **Touch Targets:** Every interactive control MUST have at least a `48x48dp` hit area (`kMinInteractiveDimension`).
- **Semantics:** Add `tooltip` or `Semantics(label: ...)` on icon-only buttons, custom controls, and meaningful images; wrap purely decorative waves/dividers in `ExcludeSemantics`.
- **Contrast:** Maintain `>= 4.5:1` for normal text and `>= 3:1` for large text/controls in both Light and Dark themes.
- **Focus & Keyboard Order:** Configure `textInputAction` (`next` / `done`) and logical focus traversal across forms and desktop/tablet views.
