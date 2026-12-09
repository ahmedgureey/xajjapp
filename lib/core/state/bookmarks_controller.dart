import 'package:flutter/foundation.dart';

import '../constants/storage_keys.dart';
import '../storage/preferences_store.dart';

/// Saved items, stored locally as keys such as `dua:<id>` or
/// `topic:<id>` (Phase 11). The newest bookmark comes first.
class BookmarksController extends ChangeNotifier {
  BookmarksController(this._store);

  final PreferencesStore _store;
  static const int version = 1;
  List<String> _keys = const [];

  List<String> get keys => _keys;

  bool contains(String key) => _keys.contains(key);

  /// Keys with [prefix] (for example `dua:`), without the prefix.
  List<String> idsWith(String prefix) => [
    for (final String k in _keys)
      if (k.startsWith(prefix)) k.substring(prefix.length),
  ];

  /// Reads the stored list; anything unreadable counts as empty.
  void load() {
    final Map<String, Object?>? json = _store.readJson(StorageKeys.bookmarks);
    final Object? items = json?['items'];
    _keys = items is List
        ? List.unmodifiable(items.whereType<String>().toSet())
        : const [];
    notifyListeners();
  }

  Future<void> toggle(String key) async {
    _keys = List.unmodifiable(
      contains(key) ? _keys.where((k) => k != key) : [key, ..._keys],
    );
    notifyListeners();
    await _store.writeJson(StorageKeys.bookmarks, {
      'version': version,
      'items': _keys,
    });
  }
}
