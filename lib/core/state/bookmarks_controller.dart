import 'package:flutter/foundation.dart';

import '../constants/storage_keys.dart';
import '../content/merged_topics.dart';
import '../storage/preferences_store.dart';
import 'safe_storage.dart';

/// A saved item: a stable content key such as `dua:dua_talbiyah` or
/// `step:umrah_tawaf`, never a copy of the religious text.
class Bookmark {
  const Bookmark({
    required this.id,
    required this.type,
    required this.contentId,
    required this.addedAt,
  });

  /// `type:contentId`; unique in the list.
  final String id;

  /// step, ruling, dua, evidence, topic or mistake.
  final String type;
  final String contentId;
  final DateTime addedAt;

  static Bookmark? fromKey(String key, DateTime at) {
    final int i = key.indexOf(':');
    if (i <= 0 || i == key.length - 1) return null;
    return Bookmark(
      id: key,
      type: key.substring(0, i),
      contentId: key.substring(i + 1),
      addedAt: at,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type,
    'contentId': contentId,
    'addedAt': addedAt.toUtc().toIso8601String(),
  };
}

/// Saved items, stored locally (`bookmarks.v1`, schema 2 since Phase 15).
/// The newest bookmark comes first.
///
/// Schema 1 (Phase 11: `{"version":1,"items":["dua:<id>", …]}`) is
/// migrated on load; a copy of the old value is kept once under
/// `bookmarks.v1.backup`. A value with a newer schema is read but never
/// overwritten.
class BookmarksController extends ChangeNotifier {
  BookmarksController(this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final PreferencesStore _store;
  final DateTime Function() _clock;
  static const int version = 2;

  List<Bookmark> _items = const [];
  bool _readOnly = false;

  List<Bookmark> get items => _items;

  /// Keys, newest first.
  List<String> get keys => [for (final Bookmark b in _items) b.id];

  bool contains(String key) => _items.any((b) => b.id == key);

  /// A stored value from a newer version of the app: shown, not changed.
  bool get readOnly => _readOnly;

  /// Content IDs of bookmarks of [type] (for example `dua`).
  List<String> idsOf(String type) => [
    for (final Bookmark b in _items)
      if (b.type == type) b.contentId,
  ];

  /// Keys with [prefix] (for example `dua:`), without the prefix.
  List<String> idsWith(String prefix) => [
    for (final Bookmark b in _items)
      if (b.id.startsWith(prefix)) b.id.substring(prefix.length),
  ];

  /// Reads the stored list; anything unreadable counts as empty.
  void load() {
    final Map<String, Object?>? json = _store.readJson(StorageKeys.bookmarks);
    _readOnly = false;
    final Object? v = json?['v'];
    final Object? items = json?['items'];
    if (v is int && v > version) _readOnly = true;
    if (v is int && v >= 2 && items is List) {
      _items = _readV2(items);
    } else if (items is List) {
      _items = _migrateV1(json!, items);
    } else {
      _items = const [];
    }
    notifyListeners();
  }

  List<Bookmark> _readV2(List<Object?> items) {
    final Set<String> seen = {};
    final List<Bookmark> out = [];
    for (final Object? raw in items) {
      if (raw is! Map) continue;
      final Object? id = raw['id'];
      final DateTime? at = DateTime.tryParse('${raw['addedAt']}');
      if (id is! String || at == null) continue;
      final Bookmark? b = Bookmark.fromKey(mergedBookmarkKey(id), at);
      if (b != null && seen.add(b.id)) out.add(b);
    }
    return List.unmodifiable(out);
  }

  List<Bookmark> _migrateV1(Map<String, Object?> old, List<Object?> items) {
    if (_store.readJson(StorageKeys.bookmarksBackup) == null) {
      safeWrite(_store, StorageKeys.bookmarksBackup, old);
    }
    final DateTime now = _clock();
    final Set<String> seen = {};
    final List<Bookmark> out = [
      for (final String k in items.whereType<String>().map(mergedBookmarkKey))
        if (seen.add(k)) ?Bookmark.fromKey(k, now),
    ];
    _items = List.unmodifiable(out);
    _save();
    return _items;
  }

  Future<void> toggle(String key) => contains(key) ? remove(key) : add(key);

  /// Saves [key]; nothing happens if it is already saved.
  Future<void> add(String key) async {
    if (contains(key)) return;
    final Bookmark? b = Bookmark.fromKey(key, _clock());
    if (b == null) return;
    _items = List.unmodifiable([b, ..._items]);
    notifyListeners();
    await _save();
  }

  Future<void> remove(String key) async {
    if (!contains(key)) return;
    _items = List.unmodifiable(_items.where((b) => b.id != key));
    notifyListeners();
    await _save();
  }

  /// Removes several bookmarks at once (unavailable entries).
  Future<void> removeAll(Iterable<String> keys) async {
    final Set<String> drop = keys.toSet();
    _items = List.unmodifiable(_items.where((b) => !drop.contains(b.id)));
    notifyListeners();
    await _save();
  }

  Future<void> clear() => removeAll(keys);

  Future<bool> _save() async {
    if (_readOnly) return false;
    return safeWrite(_store, StorageKeys.bookmarks, {
      'v': version,
      'items': [for (final Bookmark b in _items) b.toJson()],
    });
  }
}
