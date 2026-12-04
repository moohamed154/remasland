import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/cache/api_cache_store.dart';
import 'package:remas_land/core/session/session_state.dart';
import 'package:remas_land/core/storage/secure_storage.dart';

/// Cross-feature session controller backed ONLY by [SecureStorage].
///
/// Never uses plain `SharedPreferences` flags as an authentication gate.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._secureStorage, {this._cacheStore})
    : super(const SessionState.unknown());

  final SecureStorage _secureStorage;
  final ApiCacheStore? _cacheStore;

  Future<void> checkSession() async {
    final token = await _secureStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      emit(const SessionState.authenticated());
    } else {
      emit(const SessionState.unauthenticated());
    }
  }

  Future<void> onAuthenticated({
    required String accessToken,
    String? refreshToken,
    String? userId,
  }) async {
    await _cacheStore?.clearAll();
    await _secureStorage.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    emit(SessionState.authenticated(userId: userId));
  }

  Future<void> logout() async {
    await _cacheStore?.clearAll();
    await _secureStorage.clearAll();
    emit(const SessionState.unauthenticated());
  }

  /// Called by `AuthInterceptor` on HTTP 401 to wipe tokens and trigger login redirect.
  Future<void> onSessionExpired() async {
    await _cacheStore?.clearAll();
    await _secureStorage.clearAll();
    emit(const SessionState.expired());
  }
}
