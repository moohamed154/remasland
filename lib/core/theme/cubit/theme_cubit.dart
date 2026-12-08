import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/storage_keys.dart';
import 'package:remas_land/core/storage/local_storage.dart';

/// Persists and manages the active [ThemeMode] (`light`, `dark`, `system`).
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._localStorage) : super(_readInitialMode(_localStorage));

  final LocalStorage _localStorage;

  static ThemeMode _readInitialMode(LocalStorage storage) {
    final saved = storage.getString(StorageKeys.themeMode);
    return switch (saved) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state == mode) return;
    emit(mode);
    await _localStorage.setString(StorageKeys.themeMode, mode.name);
  }

  Future<void> toggleLightDark(Brightness platformBrightness) async {
    final isCurrentlyDark = switch (state) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => platformBrightness == Brightness.dark,
    };
    await setThemeMode(isCurrentlyDark ? ThemeMode.light : ThemeMode.dark);
  }
}
