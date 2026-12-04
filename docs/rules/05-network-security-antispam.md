# Unified Backend Integration, OWASP Security, Anti-Spam & Platform Services

## 1. DRY API Layer (`core/network/`)
- Route all HTTP calls through ONE `ApiClient` (`Dio`) + `safeApiCall<T>` returning `Result<T>` (`Success<T>` | `Failure<T>`).
- Keep paths in `ApiEndpoints`, envelopes in `ApiResponse<T>` / `PaginatedResponse<T>`, and error mapping in `DioErrorMapper` (`NetworkFailure`, `UnauthorizedFailure`, `ForbiddenFailure`, `ValidationFailure` with field map, `RateLimitFailure`, `ServerFailure`).
- Set explicit `connectTimeout`/`receiveTimeout`/`sendTimeout` (15s). Auto-retry ONLY idempotent `GET` requests (max 2 retries with exponential backoff + random jitter). NEVER auto-retry `POST`/`PUT`/`DELETE`; attach `Idempotency-Key` headers for sensitive writes.

## 2. OWASP Mobile Security & Auth Hardening
- **Zero Client-Side Auth Trust:** Store tokens ONLY in `flutter_secure_storage`. Never trust `SharedPreferences` flags (`isLoggedIn`, `role`) as access gates; server enforces all permissions.
- **Phase 1 `401` Handling (Mandatory From Day 1):** `AuthInterceptor` attaches the Bearer token from `flutter_secure_storage` and, on any `401 Unauthorized` (excluding `/login` & `/register`), immediately wipes `SecureStorage` + local caches and emits `SessionExpired` to `core/session/` so `GoRouter` redirects to Login cleanly.
- **`[Phase 2]` Safe Token Refresh (`QueuedInterceptor`):** Upgrade `AuthInterceptor` to a `QueuedInterceptor` so concurrent `401` responses trigger ONE refresh request and replay queued calls (skipping `/login`, `/register`, `/refresh`), falling back to wipe + `SessionExpired` if refresh fails.
- **Route Guards & Deep Links:** Enforce auth centrally in `GoRouter.redirect` bound to `core/session/`. Validate & sanitize all deep-link parameters.
- **Transport Security:** Forbid cleartext HTTP (`usesCleartextTraffic="false"`, no `NSAllowsArbitraryLoads`) in `staging`/`prod`. `[Phase 3]` Enable SPKI/certificate pinning (with backup pin) in `prod` only.
- **Zero Secret Leakage & Hardening:** Never embed private backend secrets in Dart code or assets. Disable HTTP body/header logs in `prod` (`kReleaseMode`) and redact `Authorization`, `Cookie`, `password`, `otp`, `token` in `dev`. Build releases with `--obfuscate --split-debug-info=build/symbols`. Protect OTP/wallet/card screens from screenshot/app-switcher preview leakage (`FLAG_SECURE` / iOS blur).

## 3. Request Deduplication & Server Load Protection
- **Phase 1 Baseline:** Cancel `CancelToken` on `Cubit.close()`, lock `AppButton` during `isLoading` + `500ms` tap throttle, debounce search (`400–500ms`) + `restartable`, `droppable` mutations, preserve bottom-tab state via `StatefulShellRoute.indexedStack`.
- **`[Phase 2]` Single-Flight `GET` Deduplicator:** Share the active `Future` for identical in-flight `GET` requests (`method + path + sortedQueryParams`), enforce Pull-to-Refresh cooldown (`5–10s`), support `ETag`/`304 Not Modified`, honor `Retry-After` on `429`/`503`, and pause polling timers on `AppLifecycleState.paused`.

## 4. `[Phase 3]` Permissions & Push Notifications
- **Permissions (`core/permissions/`):** Route runtime permission requests through `AppPermissionService` (branded localized rationale dialog before OS prompt + `openAppSettings()` guide on `permanentlyDenied`).
- **Push Notifications (`core/notifications/`):** Central `NotificationRouter` -> `GoRouter` covering Foreground, Background, and Terminated states. Sync FCM/APNs token on Login and **revoke/delete it on Logout**.
