import 'package:flutter/foundation.dart';

import '../constants/storage_keys.dart';
import '../storage/preferences_store.dart';
import 'safe_storage.dart';

/// The two counters (Phase 13).
enum CounterType { tawaf, sai }

/// Where a counter session stands.
enum CounterStatus { notStarted, inProgress, complete }

/// The two ends of the Sa'i course.
enum SaiPlace { safa, marwah }

/// Which session a counter screen works on: a real ritual step (saved), or
/// a Learning Mode practice (kept in memory only, never saved).
@immutable
class CounterRef {
  const CounterRef(this.type, {required this.ritual, required this.stepId});

  const CounterRef.practice(this.type) : ritual = null, stepId = null;

  final CounterType type;

  /// `umrah`, `hajj_tamattu`, `hajj_qiran` or `hajj_ifrad`.
  final String? ritual;

  /// Stable step ID from the guide file (e.g. `umrah_tawaf`).
  final String? stepId;

  bool get isPractice => stepId == null;

  /// One session per counter type and step: `tawaf:umrah_tawaf`.
  String get id =>
      isPractice ? 'practice:${type.name}' : '${type.name}:$stepId';

  @override
  bool operator ==(Object other) => other is CounterRef && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// One counter session.
@immutable
class CounterSession {
  const CounterSession({
    required this.ref,
    required this.count,
    required this.updatedAt,
    this.undo = const [],
  });

  final CounterRef ref;

  /// Confirmed circuits (Tawaf) or one-way passages (Sa'i), 0…7.
  final int count;
  final DateTime? updatedAt;

  /// Earlier counts, newest last, for "Undo".
  final List<int> undo;

  CounterStatus get status => count == 0
      ? CounterStatus.notStarted
      : count >= CounterController.total
      ? CounterStatus.complete
      : CounterStatus.inProgress;

  bool get isComplete => status == CounterStatus.complete;

  Map<String, Object?> toJson() => {
    'id': ref.id,
    'type': ref.type.name,
    'ritual': ref.ritual,
    'stepId': ref.stepId,
    'count': count,
    'status': status.name,
    'updatedAt': updatedAt?.toIso8601String(),
    'undo': undo,
  };

  static CounterSession? fromJson(Object? json) {
    if (json is! Map) return null;
    final CounterType? type = CounterType.values
        .where((t) => t.name == json['type'])
        .firstOrNull;
    final Object? ritual = json['ritual'];
    final Object? stepId = json['stepId'];
    final Object? count = json['count'];
    if (type == null ||
        ritual is! String ||
        stepId is! String ||
        count is! int ||
        count < 0 ||
        count > CounterController.total) {
      return null;
    }
    final Object? undo = json['undo'];
    return CounterSession(
      ref: CounterRef(type, ritual: ritual, stepId: stepId),
      count: count,
      updatedAt: DateTime.tryParse('${json['updatedAt']}'),
      undo: undo is List
          ? [
              for (final Object? v in undo)
                if (v is int && v >= 0 && v <= CounterController.total) v,
            ]
          : const [],
    );
  }
}

/// What happened to a tap on "+".
enum IncrementResult { counted, ignoredTooSoon, atMaximum }

/// The Sa'i passages in order (FR-CNT-02): odd passages go Safa → Marwah,
/// even ones Marwah → Safa; the seventh ends at Marwah. A round trip is
/// two passages, never one.
abstract final class SaiCourse {
  /// Start and end of passage [number] (1…7).
  static (SaiPlace, SaiPlace) passage(int number) => number.isOdd
      ? (SaiPlace.safa, SaiPlace.marwah)
      : (SaiPlace.marwah, SaiPlace.safa);

  /// Where the pilgrim stands after [count] confirmed passages.
  static SaiPlace positionAfter(int count) =>
      count.isEven ? SaiPlace.safa : SaiPlace.marwah;
}

/// Tawaf and Sa'i counter sessions (Phase 13), stored under `counters.v1`.
///
/// - One session per counter type and ritual step; sessions never share a
///   count, and a practice session (Learning Mode) is never saved.
/// - The count changes only through the pilgrim's taps. Nothing counts
///   from GPS, motion, time or screen visits (the app has none of these).
/// - A second "+" within [debounce] of the last counted one is ignored, so
///   a double tap cannot count twice (FR-CNT-03).
/// - Every change is saved at once (FR-CNT-05).
/// - Reaching 7 marks nothing in the guide; the screen offers that as a
///   separate, explicit action.
class CounterController extends ChangeNotifier {
  CounterController(
    this._store, {
    DateTime Function()? clock,
    this.debounce = const Duration(milliseconds: 1500),
  }) : _clock = clock ?? DateTime.now;

  static const int total = 7;
  static const int version = 1;
  static const int _undoDepth = 20;

  final PreferencesStore _store;
  final DateTime Function() _clock;
  final Duration debounce;

  final Map<String, CounterSession> _sessions = {};
  final Map<String, CounterSession> _practice = {};
  final Map<String, DateTime> _lastCounted = {};
  bool _vibrate = true;
  bool _sound = false;

  /// Haptic feedback on each counted tap (on by default).
  bool get vibrate => _vibrate;

  /// A short click on each counted tap (off by default).
  bool get sound => _sound;

  /// Saved sessions, most recently changed first.
  List<CounterSession> get sessions => _sessions.values.toList()
    ..sort((a, b) {
      final DateTime ea = a.updatedAt ?? DateTime(0);
      final DateTime eb = b.updatedAt ?? DateTime(0);
      return eb.compareTo(ea);
    });

  /// Saved sessions that were started but not finished.
  List<CounterSession> get unfinished => [
    for (final CounterSession s in sessions)
      if (s.status == CounterStatus.inProgress) s,
  ];

  void load() {
    _sessions.clear();
    final Map<String, Object?>? json = _store.readJson(StorageKeys.counters);
    final Object? list = json?['sessions'];
    if (list is Map) {
      for (final Object? v in list.values) {
        final CounterSession? s = CounterSession.fromJson(v);
        if (s != null) _sessions[s.ref.id] = s;
      }
    }
    final Object? fb = json?['feedback'];
    if (fb is Map) {
      _vibrate = fb['vibrate'] is bool ? fb['vibrate'] as bool : true;
      _sound = fb['sound'] is bool ? fb['sound'] as bool : false;
    }
    notifyListeners();
  }

  /// The session for [ref]; a fresh one at 0 if it was never started.
  CounterSession session(CounterRef ref) =>
      (ref.isPractice ? _practice[ref.id] : _sessions[ref.id]) ??
      CounterSession(ref: ref, count: 0, updatedAt: null);

  Future<IncrementResult> increment(CounterRef ref) async {
    final CounterSession s = session(ref);
    if (s.count >= total) return IncrementResult.atMaximum;
    final DateTime now = _clock();
    final DateTime? last = _lastCounted[ref.id];
    if (last != null && now.difference(last) < debounce) {
      return IncrementResult.ignoredTooSoon;
    }
    _lastCounted[ref.id] = now;
    await _put(s, s.count + 1, now);
    return IncrementResult.counted;
  }

  /// Corrects an accidental count (no debounce: corrections are rare).
  Future<void> decrement(CounterRef ref) async {
    final CounterSession s = session(ref);
    if (s.count <= 0) return;
    _lastCounted.remove(ref.id);
    await _put(s, s.count - 1, _clock());
  }

  bool canUndo(CounterRef ref) => session(ref).undo.isNotEmpty;

  /// Goes back to the count before the last change (+ or −).
  Future<void> undo(CounterRef ref) async {
    final CounterSession s = session(ref);
    if (s.undo.isEmpty) return;
    _lastCounted.remove(ref.id);
    await _store1(
      CounterSession(
        ref: ref,
        count: s.undo.last,
        updatedAt: _clock(),
        undo: s.undo.sublist(0, s.undo.length - 1),
      ),
    );
  }

  /// Back to 0 (screens ask for confirmation first).
  Future<void> reset(CounterRef ref) async {
    _lastCounted.remove(ref.id);
    await _store1(CounterSession(ref: ref, count: 0, updatedAt: _clock()));
  }

  /// Settings → Data: deletes every saved Tawaf and Sa'i count.
  /// Feedback preferences are kept.
  Future<void> resetAll() async {
    _sessions.clear();
    _practice.clear();
    _lastCounted.clear();
    await _save();
  }

  /// Settings → restore defaults: vibration on, sound off.
  Future<void> restoreFeedbackDefaults() async {
    _vibrate = true;
    _sound = false;
    await _save();
  }

  Future<void> setVibrate(bool on) async {
    _vibrate = on;
    await _save();
  }

  Future<void> setSound(bool on) async {
    _sound = on;
    await _save();
  }

  Future<void> _put(CounterSession s, int count, DateTime now) {
    final List<int> undo = [...s.undo, s.count];
    return _store1(
      CounterSession(
        ref: s.ref,
        count: count,
        updatedAt: now,
        undo: undo.length > _undoDepth
            ? undo.sublist(undo.length - _undoDepth)
            : undo,
      ),
    );
  }

  Future<void> _store1(CounterSession s) async {
    if (s.ref.isPractice) {
      _practice[s.ref.id] = s;
      notifyListeners();
      return;
    }
    _sessions[s.ref.id] = s;
    await _save();
  }

  /// Counter id → count of every saved session of [ritual] (Phase 14:
  /// kept in a finished guide session's history).
  Map<String, int> countsFor(String ritual) => {
    for (final CounterSession s in _sessions.values)
      if (s.ref.ritual == ritual) s.ref.id: s.count,
  };

  /// Removes the saved counts of [ritual] last changed at or before
  /// [before]: they belong to a guide that was already finished, so a new
  /// Hajj or Umrah starts its counters at 0. Counts changed later are
  /// kept. Returns how many were removed.
  Future<int> clearFinished(String ritual, DateTime before) async {
    final List<String> stale = [
      for (final CounterSession s in _sessions.values)
        if (s.ref.ritual == ritual &&
            s.updatedAt != null &&
            !s.updatedAt!.isAfter(before))
          s.ref.id,
    ];
    if (stale.isEmpty) return 0;
    for (final String id in stale) {
      _sessions.remove(id);
      _lastCounted.remove(id);
    }
    await _save();
    return stale.length;
  }

  Future<void> _save() async {
    notifyListeners();
    await safeWrite(_store, StorageKeys.counters, {
      'v': version,
      'feedback': {'vibrate': _vibrate, 'sound': _sound},
      'sessions': {
        for (final CounterSession s in _sessions.values) s.ref.id: s.toJson(),
      },
    });
  }
}
