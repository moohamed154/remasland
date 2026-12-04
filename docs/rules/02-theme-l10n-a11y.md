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

## 3. Shared UI Kit & Branded States (`core/widgets/`)
Build incrementally — start lean in Phase 1 (`AppButton`, `AppTextField`) and expand in `[Phase 2]` as patterns repeat:
- `AppScaffold`, `AppButton` (variants, `isLoading` lock, `>= 48dp` target, tap throttle), `AppTextField`, `AppImage` (`CachedNetworkImage` + `memCacheWidth`, SVG, Asset, Shimmer, fallback), `AppShimmer`, `AppLoadingOverlay`, `AppEmptyState`, `AppErrorState`, `AppFeedback` (Toast/Dialog/Sheet).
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
