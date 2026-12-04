import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/session/session_state.dart';
import 'package:remas_land/core/storage/secure_storage.dart';

class _MockSecureStorage extends Mock implements SecureStorage;

void main() {
  late _MockSecureStorage secureStorage;

  setUp(() {
    secureStorage = _MockSecureStorage();
    when(
      () => secureStorage.saveTokens(
        accessToken: any(named: 'accessToken'),
        refreshToken: any(named: 'refreshToken'),
      ),
    ).thenAnswer((_) async {});
    when(() => secureStorage.clearAll()).thenAnswer((_) async {});
  });

  group('SessionCubit', () {
    blocTest<SessionCubit, SessionState>(
      'emits authenticated when a stored access token exists',
      build: () {
        when(() => secureStorage.readAccessToken())
            .thenAnswer((_) async => 'valid_token');
        return SessionCubit(secureStorage);
      },
      act: (cubit) => cubit.checkSession(),
      expect: () => const <SessionState>[SessionState.authenticated()],
    );

    blocTest<SessionCubit, SessionState>(
      'wipes SecureStorage and emits expired on onSessionExpired (401)',
      build: () => SessionCubit(secureStorage),
      act: (cubit) => cubit.onSessionExpired(),
      expect: () => const <SessionState>[SessionState.expired()],
      verify: (_) {
        verify(() => secureStorage.clearAll()).called(1);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'wipes SecureStorage and emits unauthenticated on logout',
      build: () => SessionCubit(secureStorage),
      act: (cubit) => cubit.logout(),
      expect: () => const <SessionState>[SessionState.unauthenticated()],
      verify: (_) {
        verify(() => secureStorage.clearAll()).called(1);
      },
    );
  });
}
