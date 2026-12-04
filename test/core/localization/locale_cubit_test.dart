import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/constants/storage_keys.dart';
import 'package:remas_land/core/localization/cubit/locale_cubit.dart';
import 'package:remas_land/core/storage/local_storage.dart';

class _MockLocalStorage extends Mock implements LocalStorage;

void main() {
  late _MockLocalStorage storage;

  setUp(() {
    storage = _MockLocalStorage();
    when(() => storage.getString(StorageKeys.localeCode)).thenReturn(null);
    when(() => storage.setString(any(), any())).thenAnswer((_) async => true);
  });

  group('LocaleCubit', () {
    test(
      'defaults to English locale when no saved preference exists',
      () async {
        final cubit = LocaleCubit(storage);
        expect(cubit.state, const Locale('en'));
        await cubit.close();
      },
    );

    blocTest<LocaleCubit, Locale>(
      'toggles from en to ar and persists language code',
      build: () => LocaleCubit(storage),
      act: (cubit) => cubit.toggleLocale(),
      expect: () => const <Locale>[Locale('ar')],
      verify: (_) {
        verify(() => storage.setString(StorageKeys.localeCode, 'ar')).called(1);
      },
    );
  });
}
