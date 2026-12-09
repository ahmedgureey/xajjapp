import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Small key-value store holding one JSON object per key.
///
/// Damaged or non-object values read as `null`, so callers fall back
/// to defaults instead of crashing (REQUIREMENTS NFR-DATA-01).
abstract interface class PreferencesStore {
  Map<String, Object?>? readJson(String key);
  Future<void> writeJson(String key, Map<String, Object?> value);
  Future<void> remove(String key);
  Future<void> clear();
}

Map<String, Object?>? decodeJsonObject(String? raw) {
  if (raw == null) return null;
  try {
    final Object? decoded = jsonDecode(raw);
    return decoded is Map<String, Object?> ? decoded : null;
  } on FormatException {
    return null;
  }
}

/// Production store backed by `shared_preferences`.
class SharedPreferencesStore implements PreferencesStore {
  SharedPreferencesStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<SharedPreferencesStore> create() async =>
      SharedPreferencesStore(await SharedPreferences.getInstance());

  @override
  Map<String, Object?>? readJson(String key) {
    // A value of another type under our key reads as missing instead of
    // throwing in bootstrap (Phase 19, BUG-010).
    try {
      return decodeJsonObject(_prefs.getString(key));
    } on Object {
      return null;
    }
  }

  @override
  Future<void> writeJson(String key, Map<String, Object?> value) =>
      _prefs.setString(key, jsonEncode(value));

  @override
  Future<void> remove(String key) => _prefs.remove(key);

  @override
  Future<void> clear() => _prefs.clear();
}

/// In-memory store for tests and previews.
class InMemoryPreferencesStore implements PreferencesStore {
  InMemoryPreferencesStore([Map<String, String>? initial])
    : _data = {...?initial};

  final Map<String, String> _data;

  @override
  Map<String, Object?>? readJson(String key) => decodeJsonObject(_data[key]);

  @override
  Future<void> writeJson(String key, Map<String, Object?> value) async =>
      _data[key] = jsonEncode(value);

  @override
  Future<void> remove(String key) async => _data.remove(key);

  @override
  Future<void> clear() async => _data.clear();

  String? rawValue(String key) => _data[key];
}
