# Remas Land — Dairy E-Commerce Flutter App

![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)
![Architecture](https://img.shields.io/badge/Architecture-Clean%20%2B%20Cubit-4CAF50)
![Localization](https://img.shields.io/badge/i18n-AR%20(RTL)%20%7C%20EN%20(LTR)-FF9800)
![Tests](https://img.shields.io/badge/Tests-59%20Passing-2EA44F)

**Remas Land** is a production-grade bilingual (Arabic RTL & English LTR) dairy e-commerce mobile application built with Flutter, Clean Architecture, and BLoC/Cubit, connected to a live Express 5 + Turso Cloud SQLite REST API hosted on Vercel.

- **Backend Repository:** [moohamed154/remas_land_api](https://github.com/moohamed154/remas_land_api)
- **Live Production API:** `https://remas-land-api.vercel.app/api/v1`

---

## Features

### Shopping & Catalog Experience
- **Animated Splash & Full Auth Flow:** Choreographed brand reveal splash screen, Login (email or phone), Sign Up, and 2-step Forgot Password (OTP reset), backed by JWT + `flutter_secure_storage` with automatic 401 session expiry handling.
- **Home Screen:** Auto-playing 4-slide promotional Hero Carousel, Quick Action tiles, Product Categories strip, Chilled Delivery banner, and Featured Dairy Products grid.
- **Categories & Products:** 6 main dairy categories (180+ seeded products — 30 per category) with a server-backed **Filter & Sort Bottom Sheet** (category type + sort order).
- **Product Details:** Full-screen product view with shared-element Hero image, freshness guarantees, quantity stepper, live wishlist toggle, and related dairy products.
- **Cart & Checkout:** Section-grouped cart, free-shipping progress bar, coupon validation (`REMAS10`, `FRESH20`), payment method selector (`Card`, `Wallet`, `Cash on Delivery`), and Order Success confirmation.
- **Wishlist & Cross-Tab Live Sync:** Instant add/remove wishlist synchronization across Home, Categories, Product Details, and Wishlist via `CatalogSyncCubit`, plus one-tap **Move All to Cart**.
- **Profile & Preferences:** Profile photo upload/edit/remove (`image_picker`), inline `عربي | EN` language switcher, Dark/Light theme toggle, and editable delivery details.

### Engineering & UX Polish
- **Server-Side Search with Request Hygiene:** All search bars (Home, Categories, Category Products) query the backend with `400ms` debounce (`AppDebouncer`), duplicate-query suppression, in-flight `CancelToken` cancellation, and monotonic request-sequence guards.
- **2-Tier L1/L2 API Caching:** In-memory LRU + persistent disk cache (`ApiCacheStore` + `CacheInterceptor` + per-endpoint `CachePolicy`) with automatic cache invalidation on mutations and complete wipe on logout/401.
- **Parabolic Fly-to-Cart Animation:** Every Add-to-Cart action launches a smooth Bezier overlay thumbnail flying into the active Cart icon (`FlyToCartAnimation` + `CartBounceTarget`) with haptic feedback.
- **Collision-Free Hero Transitions:** Centralized origin-namespaced `AppHeroTags` enforced by automated architecture checks.
- **Adaptive & Accessible UI:** Responsive breakpoints (Mobile floating bottom nav bubble, Tablet/Desktop `NavigationRail`), theme-aware `AppSkeletonizer` loading states, unified `AppErrorView` & `AppFeedback`, and verified 1.5× text scaling in Light/Dark & AR/EN.

---

## Tech Stack

| Layer | Technologies |
|---|---|
| **Framework & UI** | Flutter `3.50.1`, Dart `3.14`, `material_ui`, `flutter_svg`, `skeletonizer` |
| **State Management** | `flutter_bloc` (Cubit), `equatable` |
| **Navigation & DI** | `go_router`, `get_it` |
| **Networking & Cache** | `dio`, custom L1/L2 `ApiCacheStore` + `CacheInterceptor`, `shared_preferences`, `flutter_secure_storage` |
| **Localization & Media** | `flutter_localizations`, `intl` (ARB EN + AR), `image_picker` |
| **Testing & Quality** | `flutter_test`, `bloc_test`, `mocktail`, `very_good_analysis`, custom `tool/check_architecture.dart` |

---

## Project Structure

```text
lib/
├── app/                   # App root widget, GoRouter configuration, route constants
├── core/
│   ├── cache/             # 2-tier L1/L2 ApiCacheStore & CachePolicy
│   ├── config/            # EnvConfig (defaults to live Vercel API)
│   ├── constants/         # ApiEndpoints, AppAssets, AppHeroTags
│   ├── di/                # get_it service locator setup
│   ├── errors/            # Typed AppFailure hierarchy
│   ├── localization/      # LocaleCubit (AR / EN)
│   ├── network/           # ApiClient (Dio), interceptors (Auth, Cache, Error)
│   ├── responsive/        # Breakpoints & ResponsiveCenter
│   ├── session/           # SessionCubit, CartBadgeCubit, CatalogSyncCubit
│   ├── storage/           # LocalStorage & SecureStorage abstractions
│   ├── theme/             # Light/Dark themes & design tokens (colors, spacing, radius)
│   ├── utils/             # AppDebouncer, validators, formatters
│   └── widgets/           # Shared UI (AppSkeletonizer, AppErrorView, AppFeedback, FlyToCartAnimation)
├── features/              # Clean Architecture slices (domain / data / presentation)
│   ├── auth/
│   ├── cart/
│   ├── categories/
│   ├── checkout/
│   ├── home/
│   ├── product_details/
│   ├── profile/
│   ├── shell/
│   ├── splash/
│   └── wishlist/
└── l10n/                  # ARB files (app_en.arb, app_ar.arb) & generated localizations
tool/
└── check_architecture.dart # Static enforcement of layer boundaries, theme tokens, Hero tags, & rules
```

---

## Getting Started

### Prerequisites
- Flutter SDK `3.50.1` (`stable` channel, Dart `3.14.0`)
- Android Studio / Xcode (for mobile emulators/simulators)

### Installation & Run
```bash
flutter pub get
flutter gen-l10n
flutter run
```

By default, the app connects directly to the live Vercel API (`https://remas-land-api.vercel.app/api/v1`). To point to a local backend instead:
```bash
# Android Emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1

# iOS Simulator / Desktop
flutter run --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

### Demo Credentials
- **Email / Phone:** `demo@remasland.com` or `01012345678`
- **Password:** `123456`
- **Promo Coupons:** `REMAS10` (10% off) · `FRESH20` (20 EGP off)

---

## Quality Gate & Testing

Run the full verification suite before pushing:
```bash
dart format lib test tool
flutter analyze --fatal-infos
dart run tool/check_architecture.dart
flutter test
```

---

## CI/CD — iOS IPA Builds (GitHub Actions)

The workflow [`.github/workflows/ios-ipa.yml`](.github/workflows/ios-ipa.yml) runs on `macos-15` (Flutter `3.50.1`), executes `analyze`, `check_architecture`, and `flutter test`, and publishes a direct **`.ipa`** file to **GitHub Releases**:

- **Unsigned Release `.ipa` (default):** Works out-of-the-box with zero secrets (ready for sideloading or re-signing).
- **Signed `.ipa` (optional):** Automatically switches to signed App Store / Ad-Hoc builds when these repository secrets are added:
  - `IOS_CERTIFICATE_BASE64`
  - `IOS_CERTIFICATE_PASSWORD`
  - `IOS_PROVISION_PROFILE_BASE64`
  - `IOS_EXPORT_OPTIONS_PLIST`

---

## Branches
- `main` — Production & CI release branch
- `mostafa` — Secondary collaboration branch
