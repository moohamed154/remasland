import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/constants/storage_keys.dart';
import 'package:remas_land/core/storage/local_storage.dart';
import 'package:remas_land/core/theme/cubit/theme_cubit.dart';

class _MockLocalStorage extends Mock implements LocalStorage;

void main() {
  late _MockLocalStorage storage;

  setUp(() {
    storage = _MockLocalStorage();
    when(() => storage.getString(StorageKeys.themeMode)).thenReturn(null);
    when(() => storage.setString(any(), any())).thenAnswer((_) async => true);
  });

  group('ThemeCubit', () {
    test(
      'defaults to ThemeMode.system when no saved preference exists',
      () async {
        final cubit = ThemeCubit(storage);
        expect(cubit.state, ThemeMode.system);
        await cubit.close();
      },
    );

    test('restores saved dark mode from LocalStorage', () async {
      when(() => storage.getString(StorageKeys.themeMode)).thenReturn('dark');
      final cubit = ThemeCubit(storage);
      expect(cubit.state, ThemeMode.dark);
      await cubit.close();
    });

    blocTest<ThemeCubit, ThemeMode>(
      'emits and persists ThemeMode.dark when setThemeMode is called',
      build: () => ThemeCubit(storage),
      act: (cubit) => cubit.setThemeMode(ThemeMode.dark),
      expect: () => const <ThemeMode>[ThemeMode.dark],
      verify: (_) {
        verify(() => storage.setString(StorageKeys.themeMode, 'dark'))
            .called(1);
      },
    );
  });
}
