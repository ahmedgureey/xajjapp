import 'package:flutter/foundation.dart';

import '../constants/storage_keys.dart';
import '../storage/preferences_store.dart';
import 'safe_storage.dart';

/// The two ways of using the guides (Phase 12).
enum AppMode { learning, guided }

/// Where a guide session stands.
enum GuideStatus { active, paused, completed }

/// The rituals Guided Mode can follow, in the order they are offered.
/// Each is one guide file; their step sequences are never mixed.
abstract final class GuidedRituals {
  static const List<String> all = [
    'hajj_tamattu',
    'hajj_qiran',
    'hajj_ifrad',
    'umrah',
  ];
}

/// One use of one guide (Phase 12; sessions and history since Phase 14).
///
/// A pilgrim may come back for another Hajj or Umrah: each time is a new
/// session with its own [id]. Finished sessions are kept as history.
@immutable
class GuideSession {
  const GuideSession({
    required this.id,
    required this.ritual,
    required this.status,
    required this.stepId,
    required this.completed,
    required this.startedAt,
    required this.updatedAt,
    this.excluded = const {},
    this.finishedAt,
    this.counters = const {},
  });

  /// Unique and stable, e.g. `umrah-lq8x3k0`.
  final String id;

  /// `umrah`, `hajj_tamattu`, `hajj_qiran` or `hajj_ifrad`.
  final String ritual;
  final GuideStatus status;

  /// The last step visited in this session (stable step ID).
  final String stepId;

  /// Steps the pilgrim marked as completed, by hand only.
  final Set<String> completed;

  /// Optional or conditional steps the pilgrim said they will not do.
  /// Only steps the content marks as optional or conditional can be here
  /// (see `RitualProgress`).
  final Set<String> excluded;
  final DateTime startedAt;
  final DateTime updatedAt;
  final DateTime? finishedAt;

  /// Counter id → count, copied when the session was finished, so the
  /// history keeps what was counted after the live counters are reused.
  final Map<String, int> counters;

  GuideSession copyWith({
    GuideStatus? status,
    String? stepId,
    Set<String>? completed,
    Set<String>? excluded,
    DateTime? updatedAt,
    DateTime? finishedAt,
    Map<String, int>? counters,
    bool clearFinished = false,
  }) => GuideSession(
    id: id,
    ritual: ritual,
    status: status ?? this.status,
    stepId: stepId ?? this.stepId,
    completed: completed ?? this.completed,
    excluded: excluded ?? this.excluded,
    startedAt: startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    finishedAt: clearFinished ? null : finishedAt ?? this.finishedAt,
    counters: counters ?? this.counters,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'ritual': ritual,
    'status': status.name,
    'stepId': stepId,
    'completed': completed.toList(),
    'excluded': excluded.toList(),
    'startedAt': startedAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'finishedAt': finishedAt?.toIso8601String(),
    'counters': counters,
  };

  /// Reads a stored session; null when it is not usable. [fallbackId] is
  /// used for Phase 12 data, which had no id.
  static GuideSession? fromJson(Object? json, {String? fallbackId}) {
    if (json is! Map) return null;
    final Object? ritual = json['ritual'];
    final Object? stepId = json['stepId'];
    final Object? id = json['id'] ?? fallbackId;
    if (ritual is! String ||
        !GuidedRituals.all.contains(ritual) ||
        stepId is! String ||
        stepId.isEmpty ||
        id is! String ||
        id.isEmpty) {
      return null;
    }
    final DateTime epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    final Object? counters = json['counters'];
    return GuideSession(
      id: id,
      ritual: ritual,
      status: GuideStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => GuideStatus.paused,
      ),
      stepId: stepId,
      completed: readIds(json['completed']),
      excluded: readIds(json['excluded']),
      startedAt: DateTime.tryParse('${json['startedAt']}') ?? epoch,
      updatedAt: DateTime.tryParse('${json['updatedAt']}') ?? epoch,
      finishedAt: DateTime.tryParse('${json['finishedAt']}'),
      counters: {
        if (counters is Map)
          for (final MapEntry<Object?, Object?> e in counters.entries)
            if (e.key is String && e.value is int && (e.value! as int) >= 0)
              e.key! as String: e.value! as int,
      },
    );
  }

  /// A set of non-empty strings from stored JSON; anything else is dropped.
  static Set<String> readIds(Object? v) => v is List
      ? v.whereType<String>().where((s) => s.isNotEmpty).toSet()
      : <String>{};
}

/// Where the reader last was in Learning Mode. Kept apart from the guide:
/// reading a step never marks it as completed.
@immutable
class LearningPosition {
  const LearningPosition(this.ritual, this.stepId);

  final String ritual;
  final String stepId;
}

/// What was studied in Learning Mode for one ritual (Phase 14). This is
/// study progress only and never counts as performing a rite.
@immutable
class LessonProgress {
  const LessonProgress({this.viewed = const {}, this.studied = const {}});

  /// Steps opened in Learning Mode.
  final Set<String> viewed;

  /// Steps the reader marked "I have studied this".
  final Set<String> studied;
}

/// Local sessions for the two modes, stored under `guided.v1`.
///
/// Schema v2 (Phase 14):
/// ```
/// { v: 2, mode, currentId,
///   sessions: [GuideSession…],          // open and finished, any ritual
///   learning: {ritual, stepId},          // last step read
///   lessons: {ritual: {viewed: [], studied: []}} }
/// ```
/// Phase 12 data (v1, one `guide`) is migrated on load and a copy of it is
/// kept under [StorageKeys.guidedBackup]. Completed steps of open
/// sessions are also mirrored into `progress.v1` (CONTENT_MODEL.md §10).
///
/// A step becomes completed only when the pilgrim taps "Mark as
/// completed": never from visiting a screen, playing audio, a counter
/// reaching 7, time passing or location (the app has no location access).
class GuideSessionController extends ChangeNotifier {
  GuideSessionController(this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final PreferencesStore _store;
  final DateTime Function() _clock;
  static const int version = 2;

  /// At most this many finished sessions are kept.
  static const int historyLimit = 50;

  final List<GuideSession> _sessions = [];
  String? _currentId;
  AppMode _mode = AppMode.learning;
  LearningPosition? _learning;
  final Map<String, LessonProgress> _lessons = {};
  int _idSeq = 0;

  /// Stored data was written by a newer app version: it is kept as it is
  /// and this version does not overwrite it.
  bool _readOnly = false;

  /// The session the pilgrim is on (open or just finished), or null.
  GuideSession? get session =>
      _sessions.where((s) => s.id == _currentId).firstOrNull;

  /// All sessions, newest first.
  List<GuideSession> get sessions =>
      [..._sessions]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  /// Finished sessions, latest finish first.
  List<GuideSession> get history => [
    for (final GuideSession s in _sessions)
      if (s.status == GuideStatus.completed) s,
  ]..sort((a, b) => _finish(b).compareTo(_finish(a)));

  static DateTime _finish(GuideSession s) => s.finishedAt ?? s.updatedAt;

  /// The unfinished session of [ritual], if any (one per ritual).
  GuideSession? openFor(String ritual) => _sessions
      .where((s) => s.ritual == ritual && s.status != GuideStatus.completed)
      .firstOrNull;

  /// When [ritual] was last finished, or null.
  DateTime? lastFinished(String ritual) =>
      history.where((s) => s.ritual == ritual).map(_finish).firstOrNull;

  AppMode get mode => _mode;
  LearningPosition? get learning => _learning;
  bool get readOnly => _readOnly;

  LessonProgress lessons(String ritual) =>
      _lessons[ritual] ?? const LessonProgress();

  /// The current session is active or paused (not finished).
  bool get hasOpenGuide {
    final GuideSession? s = session;
    return s != null && s.status != GuideStatus.completed;
  }

  bool isOpenGuideFor(String ritual) =>
      hasOpenGuide && session!.ritual == ritual;

  void load() {
    _sessions.clear();
    _lessons.clear();
    _currentId = null;
    _learning = null;
    _mode = AppMode.learning;
    _readOnly = false;
    final Map<String, Object?>? json = _store.readJson(StorageKeys.guided);
    final Object? v = json?['v'];
    if (json != null && v is int && v > version) _readOnly = true;
    if (json != null && (v == null || v == 1)) {
      _migrateV1(json);
    } else if (json != null) {
      _readV2(json);
    }
    notifyListeners();
  }

  void _migrateV1(Map<String, Object?> json) {
    // Keep the Phase 12 data as it was, once, before it is rewritten.
    if (_store.readJson(StorageKeys.guidedBackup) == null) {
      safeWrite(_store, StorageKeys.guidedBackup, json).ignore();
    }
    final Object? g = json['guide'];
    final GuideSession? s = GuideSession.fromJson(
      g,
      fallbackId: g is Map ? _newId('${g['ritual']}') : null,
    );
    if (s != null) {
      _sessions.add(
        s.status == GuideStatus.completed
            ? s.copyWith(finishedAt: s.updatedAt)
            : s,
      );
      _currentId = s.id;
    }
    _readCommon(json);
  }

  void _readV2(Map<String, Object?> json) {
    final Object? list = json['sessions'];
    final Set<String> seenIds = {};
    final Set<String> openRituals = {};
    if (list is List) {
      for (final Object? raw in list) {
        final GuideSession? s = GuideSession.fromJson(raw);
        if (s == null || !seenIds.add(s.id)) continue;
        // One open session per ritual: an extra one is kept as history
        // rather than dropped.
        if (s.status != GuideStatus.completed && !openRituals.add(s.ritual)) {
          _sessions.add(
            s.copyWith(status: GuideStatus.completed, finishedAt: s.updatedAt),
          );
          continue;
        }
        _sessions.add(s);
      }
    }
    final Object? cur = json['currentId'];
    if (cur is String && seenIds.contains(cur)) _currentId = cur;
    final Object? lessons = json['lessons'];
    if (lessons is Map) {
      lessons.forEach((r, l) {
        if (r is String && GuidedRituals.all.contains(r) && l is Map) {
          _lessons[r] = LessonProgress(
            viewed: GuideSession.readIds(l['viewed']),
            studied: GuideSession.readIds(l['studied']),
          );
        }
      });
    }
    _readCommon(json);
  }

  void _readCommon(Map<String, Object?> json) {
    _mode = json['mode'] == AppMode.guided.name
        ? AppMode.guided
        : AppMode.learning;
    final Object? l = json['learning'];
    _learning =
        l is Map &&
            l['ritual'] is String &&
            GuidedRituals.all.contains(l['ritual']) &&
            l['stepId'] is String
        ? LearningPosition(l['ritual'] as String, l['stepId'] as String)
        : null;
  }

  String _newId(String ritual) {
    final String t = _clock().microsecondsSinceEpoch.toRadixString(36);
    String id;
    do {
      id = '$ritual-$t${_idSeq == 0 ? '' : '-$_idSeq'}';
      _idSeq++;
    } while (_sessions.any((s) => s.id == id));
    return id;
  }

  void _replace(GuideSession s) {
    final int i = _sessions.indexWhere((x) => x.id == s.id);
    if (i >= 0) {
      _sessions[i] = s;
    } else {
      _sessions.add(s);
    }
  }

  /// Opens [ritual] in Guided Mode.
  ///
  /// If [ritual] already has an unfinished session it is resumed, never
  /// replaced. Otherwise a new session starts at [firstStepId]. Another
  /// ritual's open session is paused and kept.
  ///
  /// Returns the new session when one was created (null when resumed).
  Future<GuideSession?> start(String ritual, String firstStepId) async {
    final DateTime now = _clock();
    final GuideSession? current = session;
    if (current != null &&
        current.ritual != ritual &&
        current.status == GuideStatus.active) {
      _replace(current.copyWith(status: GuideStatus.paused, updatedAt: now));
    }
    final GuideSession? open = openFor(ritual);
    _mode = AppMode.guided;
    if (open != null) {
      _currentId = open.id;
      _replace(open.copyWith(status: GuideStatus.active, updatedAt: now));
      await _save();
      return null;
    }
    final GuideSession s = GuideSession(
      id: _newId(ritual),
      ritual: ritual,
      status: GuideStatus.active,
      stepId: firstStepId,
      completed: const {},
      startedAt: now,
      updatedAt: now,
    );
    _sessions.add(s);
    _currentId = s.id;
    await _save();
    return s;
  }

  /// Moves the guide to [stepId] (previous / next / step list). Any order
  /// is allowed: some steps may legitimately be done in another order.
  Future<void> goTo(String stepId) async {
    final GuideSession? s = session;
    if (s == null || s.stepId == stepId) return;
    _replace(s.copyWith(stepId: stepId, updatedAt: _clock()));
    await _save();
  }

  /// Marks or unmarks a step of the current session.
  Future<void> toggleCompleted(String stepId) async {
    final GuideSession? s = session;
    if (s == null) return;
    final bool reopen = s.status == GuideStatus.completed;
    // A finished session reopens only if its ritual has no other open one.
    if (reopen && openFor(s.ritual) != null) return;
    final Set<String> done = {...s.completed};
    if (!done.remove(stepId)) done.add(stepId);
    _replace(
      s.copyWith(
        completed: done,
        excluded: {...s.excluded}..remove(stepId),
        status: reopen ? GuideStatus.active : null,
        clearFinished: reopen,
        updatedAt: _clock(),
      ),
    );
    await _save();
  }

  /// Marks an optional or conditional step as "I will not do this" (or
  /// undoes it). Callers check that the content allows it.
  Future<void> toggleExcluded(String stepId) async {
    final GuideSession? s = session;
    if (s == null || s.status == GuideStatus.completed) return;
    final Set<String> out = {...s.excluded};
    if (!out.remove(stepId)) out.add(stepId);
    _replace(
      s.copyWith(
        excluded: out,
        completed: {...s.completed}..remove(stepId),
        updatedAt: _clock(),
      ),
    );
    await _save();
  }

  Future<void> pause() => _setStatus(GuideStatus.paused);

  Future<void> resume() async {
    await _setStatus(GuideStatus.active);
    await setMode(AppMode.guided);
  }

  /// The pilgrim chose "Finish guide". This records only that the guide
  /// was closed; it says nothing about the validity of the rites.
  /// [counters] is the count of each counted step, kept in the history.
  Future<void> finish({Map<String, int> counters = const {}}) async {
    final GuideSession? s = session;
    if (s == null || s.status == GuideStatus.completed) return;
    final DateTime now = _clock();
    _replace(
      s.copyWith(
        status: GuideStatus.completed,
        updatedAt: now,
        finishedAt: now,
        counters: counters,
      ),
    );
    _trimHistory();
    await _save();
  }

  /// Deletes the current session and its completed steps (after
  /// confirmation). History and other rituals' sessions are kept.
  Future<void> reset() async {
    final GuideSession? s = session;
    if (s != null) _sessions.removeWhere((x) => x.id == s.id);
    _currentId = null;
    _mode = AppMode.learning;
    await _save();
  }

  /// Deletes one session, open or finished (after confirmation).
  Future<void> delete(String id) async {
    final int before = _sessions.length;
    _sessions.removeWhere((x) => x.id == id);
    if (_sessions.length == before) return;
    if (_currentId == id) _currentId = null;
    await _save();
  }

  Future<void> setMode(AppMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    await _save();
  }

  /// Remembers the step being read in Learning Mode and that it was
  /// viewed. Viewing is not studying and never completes a rite.
  Future<void> recordLearning(String ritual, String stepId) async {
    if (!GuidedRituals.all.contains(ritual)) return;
    final LearningPosition? l = _learning;
    final LessonProgress p = lessons(ritual);
    if (l != null &&
        l.ritual == ritual &&
        l.stepId == stepId &&
        _mode == AppMode.learning &&
        p.viewed.contains(stepId)) {
      return;
    }
    _learning = LearningPosition(ritual, stepId);
    _mode = AppMode.learning;
    _lessons[ritual] = LessonProgress(
      viewed: {...p.viewed, stepId},
      studied: p.studied,
    );
    await _save();
  }

  /// "I have studied this step" (Learning Mode), or undo.
  Future<void> toggleStudied(String ritual, String stepId) async {
    if (!GuidedRituals.all.contains(ritual)) return;
    final LessonProgress p = lessons(ritual);
    final Set<String> studied = {...p.studied};
    if (!studied.remove(stepId)) studied.add(stepId);
    _lessons[ritual] = LessonProgress(
      viewed: {...p.viewed, stepId},
      studied: studied,
    );
    await _save();
  }

  /// Clears what was studied for [ritual] (after confirmation).
  Future<void> resetLessons(String ritual) async {
    if (_lessons.remove(ritual) == null) return;
    await _save();
  }

  /// Settings → Data: deletes every guide session, open or finished, and
  /// the record of finished rites. Learning progress is kept.
  Future<void> resetAllSessions() async {
    if (_sessions.isEmpty && _currentId == null) return;
    _sessions.clear();
    _currentId = null;
    if (_mode == AppMode.guided) _mode = AppMode.learning;
    await _save();
  }

  /// Settings → Data: clears what was viewed and studied in Learning
  /// Mode for every rite, and the remembered reading position.
  Future<void> resetAllLessons() async {
    if (_lessons.isEmpty && _learning == null) return;
    _lessons.clear();
    _learning = null;
    await _save();
  }

  void _trimHistory() {
    for (final GuideSession old in history.skip(historyLimit)) {
      _sessions.removeWhere((s) => s.id == old.id);
    }
  }

  Future<void> _setStatus(GuideStatus status) async {
    final GuideSession? s = session;
    if (s == null || s.status == status) return;
    final bool reopen = s.status == GuideStatus.completed;
    // A finished session can be reopened (the end screen leads back to
    // unmarked steps) unless its ritual already has another open one.
    if (reopen && (status != GuideStatus.active || openFor(s.ritual) != null)) {
      return;
    }
    _replace(
      s.copyWith(status: status, clearFinished: reopen, updatedAt: _clock()),
    );
    await _save();
  }

  Future<void> _save() async {
    notifyListeners();
    if (_readOnly) return;
    final LearningPosition? l = _learning;
    await safeWrite(_store, StorageKeys.guided, {
      'v': version,
      'mode': _mode.name,
      'currentId': _currentId,
      'sessions': [for (final GuideSession s in _sessions) s.toJson()],
      'learning': l == null ? null : {'ritual': l.ritual, 'stepId': l.stepId},
      'lessons': {
        for (final MapEntry<String, LessonProgress> e in _lessons.entries)
          e.key: {
            'viewed': e.value.viewed.toList(),
            'studied': e.value.studied.toList(),
          },
      },
    });
    await _writeProgress();
  }

  /// `progress.v1`: `{v, rituals: {ritual: {stepId: "done"}}}` for each
  /// ritual's open session (kept for older readers, CONTENT_MODEL §10).
  Future<void> _writeProgress() async {
    final Map<String, Object?> rituals = {
      for (final GuideSession s in _sessions)
        if (s.status != GuideStatus.completed)
          s.ritual: {for (final String id in s.completed) id: 'done'},
    };
    if (rituals.isEmpty && _store.readJson(StorageKeys.progress) == null) {
      return;
    }
    await safeWrite(_store, StorageKeys.progress, {'v': 1, 'rituals': rituals});
  }
}
