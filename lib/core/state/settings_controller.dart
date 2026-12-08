import 'package:flutter/material.dart';

import '../constants/app_locales.dart';
import '../constants/storage_keys.dart';
import '../storage/preferences_store.dart';

/// User preferences: language, theme and whether onboarding is done.
/// Text size and audio settings are added in a later phase.
@immutable
class AppSettings {
  const AppSettings({
    required this.localeCode,
    required this.themeMode,
    this.onboarded = false,
  });

  static const int version = 1;
  static const AppSettings defaults = AppSettings(
    localeCode: 'so',
    themeMode: ThemeMode.system,
  );

  final String localeCode;
  final ThemeMode themeMode;

  /// True once the user has finished the first-launch language screen.
  final bool onboarded;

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
      onboarded: json['onboarded'] == true,
    );
  }

  Map<String, Object?> toJson() => {
    'v': version,
    'locale': localeCode,
    'theme': themeMode.name,
    'onboarded': onboarded,
  };

  AppSettings copyWith({
    String? localeCode,
    ThemeMode? themeMode,
    bool? onboarded,
  }) => AppSettings(
    localeCode: localeCode ?? this.localeCode,
    themeMode: themeMode ?? this.themeMode,
    onboarded: onboarded ?? this.onboarded,
  );
}

class SettingsController extends ChangeNotifier {
  SettingsController(this._store);

  final PreferencesStore _store;
  AppSettings _settings = AppSettings.defaults;

  AppSettings get settings => _settings;
  Locale get locale => Locale(_settings.localeCode);
  ThemeMode get themeMode => _settings.themeMode;
  bool get onboarded => _settings.onboarded;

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

  Future<void> completeOnboarding() async {
    if (_settings.onboarded) return;
    await _update(_settings.copyWith(onboarded: true));
  }

  Future<void> _update(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await _store.writeJson(StorageKeys.settings, next.toJson());
  }
}
