import 'package:flutter/foundation.dart';

import '../../core/state/safe_storage.dart';
import '../../core/storage/preferences_store.dart';
import 'places_models.dart';

/// The pilgrim's saved accommodation. Kept on the device only.
@immutable
class SavedHotel {
  const SavedHotel({
    required this.name,
    required this.point,
    required this.savedAt,
    this.note = '',
    this.fromGps = false,
  });

  final String name;
  final GeoPoint point;
  final DateTime savedAt;
  final String note;

  /// True when the coordinates came from the device GPS.
  final bool fromGps;

  Map<String, Object?> toJson() => {
    'name': name,
    'lat': point.lat,
    'lng': point.lng,
    'note': note,
    'fromGps': fromGps,
    'savedAt': savedAt.toUtc().toIso8601String(),
  };

  static SavedHotel? fromJson(Object? raw) {
    if (raw is! Map<String, Object?>) return null;
    final double? lat = (raw['lat'] as num?)?.toDouble();
    final double? lng = (raw['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
    return SavedHotel(
      name: (raw['name'] as String?) ?? '',
      point: GeoPoint(lat, lng),
      note: (raw['note'] as String?) ?? '',
      fromGps: raw['fromGps'] == true,
      savedAt:
          DateTime.tryParse((raw['savedAt'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

/// Saved places, the personal "to visit" list, visited places and the
/// saved hotel (`places.v1`). Visiting a place never touches Hajj or
/// Umrah progress.
class PlacesController extends ChangeNotifier {
  PlacesController(this._store);

  static const String storageKey = 'places.v1';
  static const int version = 1;

  final PreferencesStore _store;
  Set<String> _saved = {};
  Set<String> _plan = {};
  Set<String> _visited = {};
  SavedHotel? _hotel;

  Set<String> get saved => Set.unmodifiable(_saved);
  Set<String> get plan => Set.unmodifiable(_plan);
  Set<String> get visited => Set.unmodifiable(_visited);
  SavedHotel? get hotel => _hotel;

  bool isSaved(String id) => _saved.contains(id);
  bool isPlanned(String id) => _plan.contains(id);
  bool isVisited(String id) => _visited.contains(id);

  void load() {
    Map<String, Object?>? m;
    try {
      m = _store.readJson(storageKey);
    } on Object {
      m = null;
    }
    if (m == null) return;
    Set<String> ids(Object? v) => {
      for (final Object? x in (v is List ? v : const []))
        if (x is String && x.isNotEmpty) x,
    };
    _saved = ids(m['saved']);
    _plan = ids(m['plan']);
    _visited = ids(m['visited']);
    _hotel = SavedHotel.fromJson(m['hotel']);
  }

  Future<void> _persist() async {
    notifyListeners();
    await safeWrite(_store, storageKey, {
      'v': version,
      'saved': _saved.toList(),
      'plan': _plan.toList(),
      'visited': _visited.toList(),
      if (_hotel != null) 'hotel': _hotel!.toJson(),
    });
  }

  Future<void> toggleSaved(String id) {
    _saved.contains(id) ? _saved.remove(id) : _saved.add(id);
    return _persist();
  }

  Future<void> togglePlan(String id) {
    _plan.contains(id) ? _plan.remove(id) : _plan.add(id);
    return _persist();
  }

  Future<void> toggleVisited(String id) {
    _visited.contains(id) ? _visited.remove(id) : _visited.add(id);
    return _persist();
  }

  Future<void> saveHotel(SavedHotel hotel) {
    _hotel = hotel;
    return _persist();
  }

  Future<void> removeHotel() {
    _hotel = null;
    return _persist();
  }
}
