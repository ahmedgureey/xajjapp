import 'package:flutter/material.dart';

import '../constants/app_locales.dart';
import '../constants/storage_keys.dart';
import '../storage/preferences_store.dart';

/// User preferences. Phase 02 holds language and theme only;
/// the rest of `settings.v1` is added in Phases 07 and 09.
@immutable
class AppSettings {
  const AppSettings({required this.localeCode, required this.themeMode});

  static const int version = 1;
  static const AppSettings defaults = AppSettings(
    localeCode: 'so',
    themeMode: ThemeMode.system,
  );

  final String localeCode;
  final ThemeMode themeMode;

  /// Unknown or invalid values fall back to the defaults, field by field.
  factory AppSettings.fromJson(Map<String, Object?> json) {
    final Object? locale = json['locale'];
    final Object? theme = json['theme'];
    return AppSettings(
      localeCode: locale is String && AppLocales.isSupported(locale)
          ? locale
          : defaults.localeCode,
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == theme,
        orElse: () => defaults.themeMode,
      ),
    );
  }

  Map<String, Object?> toJson() => {
    'v': version,
    'locale': localeCode,
    'theme': themeMode.name,
  };

  AppSettings copyWith({String? localeCode, ThemeMode? themeMode}) =>
      AppSettings(
        localeCode: localeCode ?? this.localeCode,
        themeMode: themeMode ?? this.themeMode,
      );
}

class SettingsController extends ChangeNotifier {
  SettingsController(this._store);

  final PreferencesStore _store;
  AppSettings _settings = AppSettings.defaults;

  AppSettings get settings => _settings;
  Locale get locale => Locale(_settings.localeCode);
  ThemeMode get themeMode => _settings.themeMode;

  /// Reads stored settings (synchronous). Call before `runApp`
  /// so the first frame already uses the right language and theme.
  void load() {
    final Map<String, Object?>? json = _store.readJson(StorageKeys.settings);
    _settings = json == null
        ? AppSettings.defaults
        : AppSettings.fromJson(json);
  }

  Future<void> setLocale(String code) async {
    if (!AppLocales.isSupported(code) || code == _settings.localeCode) return;
    await _update(_settings.copyWith(localeCode: code));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _settings.themeMode) return;
    await _update(_settings.copyWith(themeMode: mode));
  }

  Future<void> _update(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await _store.writeJson(StorageKeys.settings, next.toJson());
  }
}
