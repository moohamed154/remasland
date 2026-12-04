# State Management (`BLoC/Cubit` + `Equatable`), Pragmatic Models, Caching & Pagination

## 1. BLoC / Cubit & `Equatable`
- Default to `Cubit`; use `Bloc` + `bloc_concurrency` when event transformers (`debounce`, `restartable`, `droppable`) are needed.
- Extend `Equatable` on States and Domain Entities, listing every UI-relevant field in `props`.
- Never hold or pass `BuildContext` inside a Cubit/Bloc. Use `BlocListener` for navigation/toasts/dialogs and `BlocBuilder`/`BlocSelector` for rendering.
- Cancel `CancelToken`s, `StreamSubscription`s, and timers inside `Cubit.close()`.

## 2. Pragmatic Models vs Entities (Avoid Needless Boilerplate)
- Separate `data/models/` (DTO) and `domain/entities/` when the backend JSON shape diverges from Domain/UI needs (nested envelopes, legacy keys, merged endpoints). Avoid pointless 1:1 manual clones when schemas match cleanly.
- Start with manual `Equatable` for fast Phase 1 iteration; adopt `json_serializable` or `freezed` if model/state count grows large.

## 3. Caching & Offline Strategy
- **Storage Split:**
  - `flutter_secure_storage`: Tokens and secrets ONLY (Phase 1).
  - `shared_preferences`: ThemeMode, Locale, lightweight flags (Phase 1).
  - `[Phase 3]` Local DB (`hive_ce` or `drift`): Structured offline data & API cache with TTL.
- **`[Phase 3]` Repository-Owned Cache Policies:** Stale-While-Revalidate (feeds/home), Cache-First with TTL (static reference data), Network-Only (auth, OTP, payments).
- Wipe all user-scoped caches and secure storage immediately on Logout or `401` session expiration.

## 4. `[Phase 2]` Unified Pagination (`core/pagination/`)
- Centralize infinite scrolling in `PaginatedState<T>` + `AppPaginatedListView<T>` (Shimmer initial load, 120 FPS lazy list, pull-to-refresh cooldown, duplicate-page lock, inline bottom `Retry` on failure, `AppEmptyState`).
