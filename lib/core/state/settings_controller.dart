import 'package:flutter/material.dart';

import '../constants/app_locales.dart';
import '../constants/storage_keys.dart';
import '../storage/preferences_store.dart';
import 'safe_storage.dart';

/// User preferences (stored under `settings.v1`, schema 2 since Phase 16).
///
/// Older versions also stored text size and audio preferences; those keys
/// are now ignored.
@immutable
class AppSettings {
  const AppSettings({
    required this.localeCode,
    required this.themeMode,
    this.onboarded = false,
    this.highContrast = false,
    this.reduceMotion = false,
    this.readable = false,
    this.sepia = false,
  });

  static const int version = 2;
  static const AppSettings defaults = AppSettings(
    localeCode: 'so',
    themeMode: ThemeMode.system,
  );

  final String localeCode;
  final ThemeMode themeMode;

  /// True once the user has finished the first-launch language screen.
  final bool onboarded;

  /// Stronger text, border and button colours.
  final bool highContrast;

  /// Turns off page transitions and other non-essential motion. The
  /// system "remove animations" setting has the same effect.
  final bool reduceMotion;

  /// Enhanced readability: more line spacing and darker secondary text.
  final bool readable;

  /// "Bunni": warm sepia colours. Used with the light theme only.
  final bool sepia;

  /// Unknown or invalid values fall back to the defaults, field by field,
  /// so schema 1 (locale, theme, onboarded) reads without loss.
  factory AppSettings.fromJson(Map<String, Object?> json) {
    final Object? locale = json['locale'];
    final Object? theme = json['theme'];
    bool flag(String key) => json[key] == true;
    return AppSettings(
      localeCode: locale is String && AppLocales.isSupported(locale)
          ? locale
          : defaults.localeCode,
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == theme,
        orElse: () => defaults.themeMode,
      ),
      onboarded: flag('onboarded'),
      highContrast: flag('highContrast'),
      reduceMotion: flag('reduceMotion'),
      readable: flag('readable'),
      sepia: flag('sepia'),
    );
  }

  Map<String, Object?> toJson() => {
    'v': version,
    'locale': localeCode,
    'theme': themeMode.name,
    'onboarded': onboarded,
    'highContrast': highContrast,
    'reduceMotion': reduceMotion,
    'readable': readable,
    'sepia': sepia,
  };

  AppSettings copyWith({
    String? localeCode,
    ThemeMode? themeMode,
    bool? onboarded,
    bool? highContrast,
    bool? reduceMotion,
    bool? readable,
    bool? sepia,
  }) => AppSettings(
    localeCode: localeCode ?? this.localeCode,
    themeMode: themeMode ?? this.themeMode,
    onboarded: onboarded ?? this.onboarded,
    highContrast: highContrast ?? this.highContrast,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    readable: readable ?? this.readable,
    sepia: sepia ?? this.sepia,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings && _key(other).toString() == _key(this).toString();

  @override
  int get hashCode => _key(this).toString().hashCode;

  static Map<String, Object?> _key(AppSettings s) => s.toJson();
}

class SettingsController extends ChangeNotifier {
  SettingsController(this._store);

  final PreferencesStore _store;
  AppSettings _settings = AppSettings.defaults;

  /// Stored data came from a newer app version: used, never overwritten.
  bool _readOnly = false;

  AppSettings get settings => _settings;
  Locale get locale => Locale(_settings.localeCode);
  ThemeMode get themeMode => _settings.themeMode;
  bool get onboarded => _settings.onboarded;
  bool get highContrast => _settings.highContrast;
  bool get reduceMotion => _settings.reduceMotion;
  bool get readable => _settings.readable;
  bool get sepia => _settings.sepia;
  bool get readOnly => _readOnly;

  /// Reads stored settings (synchronous). Call before `runApp`
  /// so the first frame already uses the right language and theme.
  void load() {
    final Map<String, Object?>? json = _store.readJson(StorageKeys.settings);
    final Object? v = json?['v'];
    _readOnly = v is int && v > AppSettings.version;
    _settings = json == null
        ? AppSettings.defaults
        : AppSettings.fromJson(json);
  }

  Future<void> setLocale(String code) async {
    if (!AppLocales.isSupported(code)) return;
    await _update(_settings.copyWith(localeCode: code));
  }

  /// Light or dark; turns sepia off.
  Future<void> setThemeMode(ThemeMode mode) =>
      _update(_settings.copyWith(themeMode: mode, sepia: false));

  /// "Bunni": the light theme in sepia colours.
  Future<void> setSepia() =>
      _update(_settings.copyWith(themeMode: ThemeMode.light, sepia: true));

  Future<void> setHighContrast(bool on) =>
      _update(_settings.copyWith(highContrast: on));

  Future<void> setReduceMotion(bool on) =>
      _update(_settings.copyWith(reduceMotion: on));

  Future<void> setReadable(bool on) =>
      _update(_settings.copyWith(readable: on));

  Future<void> completeOnboarding() async {
    if (_settings.onboarded) return;
    await _update(_settings.copyWith(onboarded: true));
  }

  /// Appearance and accessibility back to their defaults. The
  /// language and first-launch state are kept, and no other data
  /// (bookmarks, progress, counters, checklist) is touched.
  Future<void> restoreDefaults() => _update(
    AppSettings.defaults.copyWith(
      localeCode: _settings.localeCode,
      onboarded: _settings.onboarded,
    ),
  );

  Future<void> _update(AppSettings next) async {
    if (next == _settings) return;
    _settings = next;
    notifyListeners();
    if (_readOnly) return;
    // A storage failure keeps the in-memory value and never throws into
    // the UI (Phase 19, BUG-009: onboarding used to stop on a failed write).
    await safeWrite(_store, StorageKeys.settings, next.toJson());
  }
}
