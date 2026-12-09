import 'package:flutter/foundation.dart';

import '../constants/storage_keys.dart';
import '../storage/preferences_store.dart';
import 'safe_storage.dart';

/// Recent search queries (`search.v1`), newest first, on this device only.
class SearchHistoryController extends ChangeNotifier {
  SearchHistoryController(this._store);

  final PreferencesStore _store;
  static const int version = 1;
  static const int limit = 8;
  static const int maxLength = 80;

  List<String> _recent = const [];

  List<String> get recent => _recent;

  void load() {
    final Object? raw = _store.readJson(StorageKeys.search)?['recent'];
    final Set<String> seen = {};
    _recent = raw is List
        ? List.unmodifiable(
            [
              for (final String q in raw.whereType<String>())
                if (q.trim().isNotEmpty && seen.add(q.trim().toLowerCase()))
                  q.trim(),
            ].take(limit),
          )
        : const [];
    notifyListeners();
  }

  /// Remembers [query] (trimmed); the same query moves to the top.
  Future<void> add(String query) async {
    String q = query.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (q.isEmpty) return;
    if (q.length > maxLength) {
      // Never cut between the two halves of an emoji (Phase 19, BUG-012).
      int end = maxLength;
      final int last = q.codeUnitAt(end - 1);
      if (last >= 0xD800 && last <= 0xDBFF) end--;
      q = q.substring(0, end);
    }
    final String low = q.toLowerCase();
    _recent = List.unmodifiable(
      [q, ..._recent.where((r) => r.toLowerCase() != low)].take(limit),
    );
    notifyListeners();
    await _save();
  }

  Future<void> remove(String query) async {
    _recent = List.unmodifiable(_recent.where((r) => r != query));
    notifyListeners();
    await _save();
  }

  Future<void> clear() async {
    _recent = const [];
    notifyListeners();
    await _save();
  }

  Future<bool> _save() =>
      safeWrite(_store, StorageKeys.search, {'v': version, 'recent': _recent});
}
