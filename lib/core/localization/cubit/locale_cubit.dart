import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/storage_keys.dart';
import 'package:remas_land/core/storage/local_storage.dart';

/// Persists and manages the active application [Locale] (`en` / `ar`).
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._localStorage) : super(_readInitialLocale(_localStorage));

  final LocalStorage _localStorage;

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
  ];

  static Locale _readInitialLocale(LocalStorage storage) {
    final saved = storage.getString(StorageKeys.localeCode);
    if (saved == 'ar') return const Locale('ar');
    return const Locale('en');
  }

  Future<void> setLocale(Locale locale) async {
    if (state.languageCode == locale.languageCode) return;
    emit(locale);
    await _localStorage.setString(StorageKeys.localeCode, locale.languageCode);
  }

  Future<void> toggleLocale() async {
    final next = state.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    await setLocale(next);
  }
}
