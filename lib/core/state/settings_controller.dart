import 'package:flutter/material.dart';

import '../constants/app_locales.dart';
import '../constants/storage_keys.dart';
import '../storage/preferences_store.dart';
import 'safe_storage.dart';

/// Text size chosen in Settings. It multiplies the system text scale, so
/// the phone's own accessibility size is always kept.
enum TextSizeOption {
  small(0.9),
  normal(1.0),
  large(1.15),
  extraLarge(1.3);

  const TextSizeOption(this.factor);
  final double factor;
}

/// User preferences (stored under `settings.v1`, schema 2 since Phase 16).
///
/// Counter sound and vibration stay with the counters (`counters.v1`),
/// where Phase 13 stored them; Settings edits them there.
@immutable
class AppSettings {
  const AppSettings({
    required this.localeCode,
    required this.themeMode,
    this.onboarded = false,
    this.textSize = TextSizeOption.normal,
    this.highContrast = false,
    this.reduceMotion = false,
    this.readable = false,
    this.audioSpeed = 1.0,
    this.audioRepeat = false,
    this.audioVolume = 1.0,
  });

  static const int version = 2;
  static const List<double> audioSpeeds = [0.75, 1.0, 1.25, 1.5];
  static const AppSettings defaults = AppSettings(
    localeCode: 'so',
    themeMode: ThemeMode.system,
  );

  final String localeCode;
  final ThemeMode themeMode;

  /// True once the user has finished the first-launch language screen.
  final bool onboarded;
  final TextSizeOption textSize;

  /// Stronger text, border and button colours.
  final bool highContrast;

  /// Turns off page transitions and other non-essential motion. The
  /// system "remove animations" setting has the same effect.
  final bool reduceMotion;

  /// Enhanced readability: more line spacing and darker secondary text.
  final bool readable;

  /// Default speed, repeat and volume for dua recordings. Recordings
  /// never start without a tap.
  final double audioSpeed;
  final bool audioRepeat;
  final double audioVolume;

  /// Unknown or invalid values fall back to the defaults, field by field,
  /// so schema 1 (locale, theme, onboarded) reads without loss.
  factory AppSettings.fromJson(Map<String, Object?> json) {
    final Object? locale = json['locale'];
    final Object? theme = json['theme'];
    final Object? size = json['textSize'];
    final Object? speed = json['audioSpeed'];
    final Object? volume = json['audioVolume'];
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
      textSize: TextSizeOption.values.firstWhere(
        (t) => t.name == size,
        orElse: () => defaults.textSize,
      ),
      highContrast: flag('highContrast'),
      reduceMotion: flag('reduceMotion'),
      readable: flag('readable'),
      audioSpeed: speed is num && audioSpeeds.contains(speed.toDouble())
          ? speed.toDouble()
          : defaults.audioSpeed,
      audioRepeat: flag('audioRepeat'),
      audioVolume: volume is num && volume >= 0 && volume <= 1
          ? volume.toDouble()
          : defaults.audioVolume,
    );
  }

  Map<String, Object?> toJson() => {
    'v': version,
    'locale': localeCode,
    'theme': themeMode.name,
    'onboarded': onboarded,
    'textSize': textSize.name,
    'highContrast': highContrast,
    'reduceMotion': reduceMotion,
    'readable': readable,
    'audioSpeed': audioSpeed,
    'audioRepeat': audioRepeat,
    'audioVolume': audioVolume,
  };

  AppSettings copyWith({
    String? localeCode,
    ThemeMode? themeMode,
    bool? onboarded,
    TextSizeOption? textSize,
    bool? highContrast,
    bool? reduceMotion,
    bool? readable,
    double? audioSpeed,
    bool? audioRepeat,
    double? audioVolume,
  }) => AppSettings(
    localeCode: localeCode ?? this.localeCode,
    themeMode: themeMode ?? this.themeMode,
    onboarded: onboarded ?? this.onboarded,
    textSize: textSize ?? this.textSize,
    highContrast: highContrast ?? this.highContrast,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    readable: readable ?? this.readable,
    audioSpeed: audioSpeed ?? this.audioSpeed,
    audioRepeat: audioRepeat ?? this.audioRepeat,
    audioVolume: audioVolume ?? this.audioVolume,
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
  TextSizeOption get textSize => _settings.textSize;
  bool get highContrast => _settings.highContrast;
  bool get reduceMotion => _settings.reduceMotion;
  bool get readable => _settings.readable;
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

  Future<void> setThemeMode(ThemeMode mode) =>
      _update(_settings.copyWith(themeMode: mode));

  Future<void> setTextSize(TextSizeOption size) =>
      _update(_settings.copyWith(textSize: size));

  Future<void> setHighContrast(bool on) =>
      _update(_settings.copyWith(highContrast: on));

  Future<void> setReduceMotion(bool on) =>
      _update(_settings.copyWith(reduceMotion: on));

  Future<void> setReadable(bool on) =>
      _update(_settings.copyWith(readable: on));

  Future<void> setAudioSpeed(double speed) async {
    if (!AppSettings.audioSpeeds.contains(speed)) return;
    await _update(_settings.copyWith(audioSpeed: speed));
  }

  Future<void> setAudioRepeat(bool on) =>
      _update(_settings.copyWith(audioRepeat: on));

  Future<void> setAudioVolume(double volume) =>
      _update(_settings.copyWith(audioVolume: volume.clamp(0.0, 1.0)));

  Future<void> completeOnboarding() async {
    if (_settings.onboarded) return;
    await _update(_settings.copyWith(onboarded: true));
  }

  /// Appearance, accessibility and audio back to their defaults. The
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
