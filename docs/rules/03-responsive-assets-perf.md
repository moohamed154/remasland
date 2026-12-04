# Responsive UI (Single Native Path), Assets & 120 FPS Performance Targets

## 1. Responsive Strategy — Single Flutter-Native Path (No `ScreenUtil`)
Use **one consistent layout model** across Mobile, Tablet, Foldable, and Desktop — standard Flutter logical pixels + Design Tokens + `LayoutBuilder` + Breakpoints:

### Breakpoints (`core/responsive/breakpoints.dart`)
- **Mobile:** `width < 600`
- **Tablet:** `600 <= width < 1024`
- **Desktop / Large Screen:** `width >= 1024`

### Layout Rules
- **Spacing & Typography:** Use logical pixels via `AppSpacing`, `AppRadius`, and `Theme.textTheme` everywhere — scales naturally with OS density and `textScaler`.
- **Constrained Forms & Reading Content:** Wrap Auth screens, forms, and dialogs in `ResponsiveCenter(maxWidth: 480)` so fields and buttons never stretch edge-to-edge on tablets or monitors.
- **Adaptive Grids & Panes:** Use `ResponsiveBuilder(mobile:, tablet:, desktop:)` or `LayoutBuilder` (`1` col mobile, `2–3` cols tablet, `3–4` cols desktop, or master-detail two-pane).
- **Adaptive Navigation:** Bottom `NavigationBar` (`< 600`), compact `NavigationRail` (`600..1023`), extended `NavigationRail` (`>= 1024`).
- **Overflow Safety:** Wrap form screens in `SafeArea` + `SingleChildScrollView`. Never hardcode fixed heights around dynamic or Arabic text.

## 2. Assets Organization (`assets/` + `AppAssets`)
```text
assets/
├── images/        # WebP preferred (smaller binary, faster decode)
├── icons/         # SVG only (dynamically tinted by theme)
├── animations/    # Lottie / Rive
└── fonts/         # Arabic & English fonts
```
- Reference assets exclusively via `core/constants/app_assets.dart` (or `flutter_gen`), never raw path strings.

## 3. Performance Guidelines (Target: 120 FPS / `8.33ms` Frame Budget)
120 FPS is a measurable engineering **target** verified in Profile Mode:
- **Main Isolate Hygiene (Thresholded):** Use `Isolate.run(...)` or Dio's `BackgroundTransformer` ONLY for heavy workloads (e.g., JSON payloads `> 50 KB`, large list sorting/filtering, image compression, crypto). Do NOT spawn isolates for small responses.
- **High Refresh Rate (Verify First):** Modern Flutter (Impeller) supports 120Hz natively on iOS ProMotion and most Android devices. Benchmark on target Android devices first; add `flutter_displaymode` only if a specific OEM caps refresh rate at 60Hz.
- **Minimal Rebuilds:** Prefer `const`, `BlocSelector`, and `BlocBuilder(buildWhen:)`; scope `context.watch` to leaf widgets; pass `child:` to `AnimatedBuilder`/`ValueListenableBuilder`.
- **Smooth Lists & Raster Hygiene:**
  - Use lazy builders (`ListView.builder`, `GridView.builder`, `SliverList.builder`).
  - Avoid `shrinkWrap: true` in nested scrollables — use `CustomScrollView` + `Slivers`.
  - Provide `itemExtent` / `prototypeItem` on uniform-height lists.
  - Wrap complex `CustomPaint`, charts, and heavy list tiles in `RepaintBoundary`.
  - Avoid `Opacity`, `BackdropFilter`, and deep `ClipPath` inside fast-scrolling lists (use color alpha instead).
- **Image Memory:** Set `memCacheWidth` / `memCacheHeight` proportional to render size in `AppImage`.
- **Verification:** Always measure frame timings in **Profile Mode** (`flutter run --profile`), never Debug Mode.
