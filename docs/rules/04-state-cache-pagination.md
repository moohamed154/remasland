# State Management (`BLoC/Cubit` + `Equatable`), Pragmatic Models, Caching & Pagination

## 1. BLoC / Cubit & `Equatable`
- Default to `Cubit`; use `Bloc` + `bloc_concurrency` when event transformers (`debounce`, `restartable`, `droppable`) are needed.
- Extend `Equatable` on States and Domain Entities, listing every UI-relevant field in `props`.
- Never hold or pass `BuildContext` inside a Cubit/Bloc. Use `BlocListener` for navigation/toasts/dialogs and `BlocBuilder`/`BlocSelector` for rendering.
- Cancel `CancelToken`s, `StreamSubscription`s, and timers inside `Cubit.close()`.

## 2. Pragmatic Models vs Entities (Avoid Needless Boilerplate)
- Separate `data/models/` (DTO) and `domain/entities/` when the backend JSON shape diverges from Domain/UI needs (nested envelopes, legacy keys, merged endpoints). Avoid pointless 1:1 manual clones when schemas match cleanly.
- Start with manual `Equatable` for fast Phase 1 iteration; adopt `json_serializable` or `freezed` if model/state count grows large.

## 3. Caching & Offline Strategy (`core/cache/`)
- **Storage Split:**
  - `flutter_secure_storage`: Auth tokens and secrets ONLY.
  - `ApiCacheStore` (`lib/core/cache/api_cache_store.dart`): 2-tier response cache — **L1 in-memory LRU** (64 entries, sub-ms) + **L2 persistent disk** via `LocalStorage` for offline resilience across restarts.
  - `shared_preferences` (`LocalStorage`): ThemeMode, Locale, and non-sensitive API cache payloads (`<= 240 KB`).
- **Centralized Per-Endpoint Policies (`lib/core/cache/cache_policy.dart` + `CacheInterceptor`):**
  - `CachePolicy.cacheFirst` with TTL: semi-static catalog browsing (`/categories` 15m, `/categories/:key/products` 5m, `/products/:id` 5m).
  - `CachePolicy.staleWhileRevalidate` with TTL: dynamic feeds & user lists (`/home/featured` 3m, `/cart` 2m, `/wishlist` 2m, `/profile` 5m, `/orders` 2m) — renders cached data immediately, silently revalidates in background, and falls back to stale cache when offline.
  - `CachePolicy.networkOnly`: auth, OTP, coupon validation, checkout mutations, and live order tracking (`/orders/:id`).
- **Automatic Invalidation & Force Refresh:**
  - Successful `POST`/`PATCH`/`PUT`/`DELETE` mutations automatically invalidate affected cache prefixes via `ApiCacheConfig.invalidationPrefixesFor(...)`.
  - Pull-to-refresh passes `forceRefresh: true` to `ApiClient.get(...)` to bypass cache and fetch fresh server state.
- **Security Wipe:** `SessionCubit` calls `ApiCacheStore.clearAll()` immediately on Logout, `401` session expiration, and account switch (`onAuthenticated`).

## 4. `[Phase 2]` Unified Pagination (`core/pagination/`)
- Centralize infinite scrolling in `PaginatedState<T>` + `AppPaginatedListView<T>` (Shimmer initial load, 120 FPS lazy list, pull-to-refresh cooldown, duplicate-page lock, inline bottom `Retry` on failure, `AppEmptyState`).
