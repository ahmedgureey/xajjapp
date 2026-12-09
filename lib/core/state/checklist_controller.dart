import 'package:flutter/foundation.dart';

import '../constants/storage_keys.dart';
import '../content/content_types.dart';
import '../data/asset_json_loader.dart';
import '../storage/preferences_store.dart';
import 'safe_storage.dart';

/// What a checklist item is (Phase 14). None is a religious obligation.
enum ChecklistKind {
  /// A practical recommendation.
  practical,

  /// Depends on official rules that change (visa, health): verify them.
  official,

  /// Related to Ihram: the guide has the details; the list states no
  /// ruling itself.
  ihram,
}

@immutable
class ChecklistCategory {
  const ChecklistCategory(this.id, this.title);

  final String id;
  final LocalizedText title;
}

@immutable
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.category,
    required this.kind,
    required this.title,
    this.note = LocalizedText.empty,
  });

  final String id;
  final String category;
  final ChecklistKind kind;
  final LocalizedText title;
  final LocalizedText note;
}

/// The bundled list, `assets/data/checklist.json`.
@immutable
class ChecklistCatalog {
  const ChecklistCatalog(this.categories, this.items);

  static const String asset = 'assets/data/checklist.json';

  final List<ChecklistCategory> categories;
  final List<ChecklistItem> items;

  static Future<ChecklistCatalog> load(AssetJsonLoader loader) async =>
      parse(await loader.loadObject(asset));

  /// Reads the catalog; malformed entries are skipped.
  static ChecklistCatalog parse(Map<String, Object?> json) {
    LocalizedText text(Object? v) => LocalizedText({
      if (v is Map)
        for (final MapEntry<Object?, Object?> e in v.entries)
          if (e.key is String && e.value is String)
            e.key! as String: e.value! as String,
    });
    final List<ChecklistCategory> cats = [
      for (final Object? c in (json['categories'] as List?) ?? const [])
        if (c is Map && c['id'] is String)
          ChecklistCategory(c['id'] as String, text(c['title'])),
    ];
    final Set<String> catIds = {for (final ChecklistCategory c in cats) c.id};
    final Set<String> seen = {};
    final List<ChecklistItem> items = [
      for (final Object? i in (json['items'] as List?) ?? const [])
        if (i is Map &&
            i['id'] is String &&
            catIds.contains(i['category']) &&
            seen.add(i['id'] as String))
          ChecklistItem(
            id: i['id'] as String,
            category: i['category'] as String,
            kind: ChecklistKind.values.firstWhere(
              (k) => k.name == i['kind'],
              orElse: () => ChecklistKind.practical,
            ),
            title: text(i['title']),
            note: text(i['note']),
          ),
    ];
    return ChecklistCatalog(cats, items);
  }
}

/// An item the pilgrim added.
@immutable
class CustomChecklistItem {
  const CustomChecklistItem({
    required this.id,
    required this.category,
    required this.text,
    required this.checked,
  });

  final String id;
  final String category;
  final String text;
  final bool checked;

  Map<String, Object?> toJson() => {
    'id': id,
    'category': category,
    'text': text,
    'checked': checked,
  };

  static CustomChecklistItem? fromJson(Object? j) {
    if (j is! Map) return null;
    final Object? id = j['id'];
    final Object? cat = j['category'];
    final Object? text = j['text'];
    if (id is! String || id.isEmpty || cat is! String || text is! String) {
      return null;
    }
    if (text.trim().isEmpty) return null;
    return CustomChecklistItem(
      id: id,
      category: cat,
      text: text,
      checked: j['checked'] == true,
    );
  }
}

/// Checklist state, `checklist.v1`:
/// `{v: 1, checked: [itemId], custom: [{id, category, text, checked}],
///   hideCompleted: bool}`. Saved after every change.
class ChecklistController extends ChangeNotifier {
  ChecklistController(this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final PreferencesStore _store;
  final DateTime Function() _clock;
  static const int version = 1;

  /// Longest custom item text.
  static const int maxTextLength = 120;

  final Set<String> _checked = {};
  final List<CustomChecklistItem> _custom = [];
  bool _hideCompleted = false;
  int _seq = 0;

  Set<String> get checked => Set.unmodifiable(_checked);
  List<CustomChecklistItem> get custom => List.unmodifiable(_custom);
  bool get hideCompleted => _hideCompleted;

  bool isChecked(String itemId) => _checked.contains(itemId);

  void load() {
    _checked.clear();
    _custom.clear();
    _hideCompleted = false;
    final Map<String, Object?>? json = _store.readJson(StorageKeys.checklist);
    if (json != null && (json['v'] == null || json['v'] == version)) {
      final Object? c = json['checked'];
      if (c is List) _checked.addAll(c.whereType<String>());
      final Set<String> ids = {};
      // A damaged value of the wrong type is ignored, never cast: a cast
      // here used to throw in bootstrap and stop the app at the splash
      // (Phase 19, BUG-002).
      final Object? cu = json['custom'];
      for (final Object? raw in cu is List ? cu : const <Object?>[]) {
        final CustomChecklistItem? i = CustomChecklistItem.fromJson(raw);
        if (i != null && ids.add(i.id)) _custom.add(i);
      }
      _hideCompleted = json['hideCompleted'] == true;
    }
    notifyListeners();
  }

  /// Done / total over the bundled [catalog] items and the custom ones.
  ({int done, int total}) countIn(ChecklistCatalog catalog) {
    final int done =
        catalog.items.where((i) => _checked.contains(i.id)).length +
        _custom.where((i) => i.checked).length;
    return (done: done, total: catalog.items.length + _custom.length);
  }

  Future<void> toggle(String itemId) async {
    final int i = _custom.indexWhere((c) => c.id == itemId);
    if (i >= 0) {
      final CustomChecklistItem c = _custom[i];
      _custom[i] = CustomChecklistItem(
        id: c.id,
        category: c.category,
        text: c.text,
        checked: !c.checked,
      );
    } else if (!_checked.remove(itemId)) {
      _checked.add(itemId);
    }
    await _save();
  }

  /// Adds a custom item; returns its id, or null for empty text.
  Future<String?> add(String category, String text) async {
    final String t = _clean(text);
    if (t.isEmpty) return null;
    String id;
    do {
      id = 'custom_${_clock().microsecondsSinceEpoch.toRadixString(36)}_$_seq';
      _seq++;
    } while (_custom.any((c) => c.id == id));
    _custom.add(
      CustomChecklistItem(id: id, category: category, text: t, checked: false),
    );
    await _save();
    return id;
  }

  Future<bool> edit(String id, String text, {String? category}) async {
    final String t = _clean(text);
    final int i = _custom.indexWhere((c) => c.id == id);
    if (i < 0 || t.isEmpty) return false;
    final CustomChecklistItem c = _custom[i];
    _custom[i] = CustomChecklistItem(
      id: id,
      category: category ?? c.category,
      text: t,
      checked: c.checked,
    );
    await _save();
    return true;
  }

  Future<void> delete(String id) async {
    final int before = _custom.length;
    _custom.removeWhere((c) => c.id == id);
    if (_custom.length != before) await _save();
  }

  Future<void> setHideCompleted(bool value) async {
    if (_hideCompleted == value) return;
    _hideCompleted = value;
    await _save();
  }

  /// Unchecks every item (after confirmation). Custom items stay.
  Future<void> reset() async {
    _checked.clear();
    for (int i = 0; i < _custom.length; i++) {
      final CustomChecklistItem c = _custom[i];
      _custom[i] = CustomChecklistItem(
        id: c.id,
        category: c.category,
        text: c.text,
        checked: false,
      );
    }
    await _save();
  }

  static String _clean(String text) {
    final String t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    return t.length > maxTextLength ? t.substring(0, maxTextLength) : t;
  }

  Future<void> _save() async {
    notifyListeners();
    await safeWrite(_store, StorageKeys.checklist, {
      'v': version,
      'checked': _checked.toList(),
      'custom': [for (final CustomChecklistItem c in _custom) c.toJson()],
      'hideCompleted': _hideCompleted,
    });
  }
}
