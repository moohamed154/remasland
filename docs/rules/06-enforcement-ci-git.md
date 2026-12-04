# Enforcement, CI Pipeline, Dependencies, Git & Testing

## 1. Tuned Static Analysis (`analysis_options.yaml`)
Uses `very_good_analysis` with noisy app-level overrides disabled so `flutter analyze --fatal-infos` stays clean and practical (`public_member_api_docs: false`, `lines_longer_than_80_chars: false`, `sort_pub_dependencies: false`).

## 2. Automated Architecture & Hardcoded-Color Enforcement (`tool/check_architecture.dart`)
Run via `dart run tool/check_architecture.dart` to enforce automatically:
1. `lib/features/*/domain/**` NEVER imports `package:flutter/*`, `package:dio/*`, `shared_preferences`, or `flutter_secure_storage`.
2. `lib/core/**` NEVER imports `lib/app/**` or `lib/features/**`.
3. `lib/features/<X>/**` NEVER imports another feature `lib/features/<Y>/{data,presentation}/**`.
4. `lib/features/**` and `lib/core/widgets/**` NEVER use hardcoded `Color(0x...)` or `Colors.*` (except `Colors.transparent` or lines explicitly annotated with `// ignore-color-check: brand-mark`).

## 3. `[Phase 2]` CI Pipeline (`.github/workflows/ci.yml`)
Run automatically on every PR and push to `main`:
1. `flutter pub get`
2. `dart format --output=none --set-exit-if-changed .`
3. `flutter analyze --fatal-infos`
4. `dart run tool/check_architecture.dart`
5. `flutter test --coverage`

## 4. Dependency Pinning & Update Policy
- **Commit `pubspec.lock`:** Always commit `pubspec.lock` in application repos for deterministic builds across machines and CI.
- **Version Constraints:** Use caret ranges (`^x.y.z`) for stable packages — NEVER use `any` or unpinned git refs.
- **Minimal Footprint:** Do not add a new third-party package when standard Flutter/Dart solves the problem cleanly.
- **Controlled Upgrades:** Upgrade packages intentionally in dedicated `chore(deps): ...` PRs after reading changelogs and running the full test suite.

## 5. Git & Commit Conventions
- **Branches:** `feat/<scope>-<short-desc>`, `fix/<scope>-<short-desc>`, `chore/<short-desc>`, `refactor/<scope>`.
- **Commits (Conventional Commits):**
  - `feat(auth): implement login screen and session handling`
  - `fix(theme): improve dark mode input field contrast`
  - `chore(deps): bump dio to 5.x`
  - `test(auth): add login cubit unit tests`
- Keep PRs small and scoped to one feature or concern.

## 6. Testing Strategy (`test/` mirrors `lib/` 1:1)
- **Tools:** `flutter_test`, `bloc_test`, `mocktail`.
- **Coverage per Feature:**
  1. Cubit/Bloc unit tests (`bloc_test`): initial, loading -> success, loading -> failure, duplicate-trigger suppression, `Equatable` equality.
  2. Repository tests: online success, error mapping, and (`[Phase 3]`) offline cache fallback.
  3. Widget tests: key screens & shared widgets verified in **Light/Dark** themes, **EN/AR (RTL)**, and `textScaler: TextScaler.linear(1.5)`.

## 7. Feature Implementation Checklist
1. Define `domain/entities/` & `domain/repositories/` contract.
2. Add endpoints to `ApiEndpoints` and implement `data/` (`datasources`, `models`, `repositories`).
3. Register dependencies in `core/di/`.
4. Add keys to BOTH `app_en.arb` and `app_ar.arb`, then run `flutter gen-l10n`.
5. Implement `presentation/cubit/` (`Cubit`/`Bloc` + `Equatable` state + `CancelToken`).
6. Build UI with `core/widgets/`, tokens, `context.l10n`, RTL widgets, a11y semantics, and native responsive layouts.
7. Register route in `app/router/`.
8. Write unit & widget tests.
9. Pass `dart format`, `flutter analyze --fatal-infos`, `dart run tool/check_architecture.dart`, `flutter test`, and verify Light/Dark, EN/AR (RTL), and Mobile/Tablet widths.
