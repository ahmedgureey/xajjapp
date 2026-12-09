import 'package:flutter/foundation.dart';

import '../constants/storage_keys.dart';
import '../storage/preferences_store.dart';

/// The two ways of using the guides (Phase 12).
enum AppMode { learning, guided }

/// Where an active guide stands.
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

/// The one guide a pilgrim is following.
@immutable
class GuideSession {
  const GuideSession({
    required this.ritual,
    required this.status,
    required this.stepId,
    required this.completed,
    required this.startedAt,
    required this.updatedAt,
  });

  /// `umrah`, `hajj_tamattu`, `hajj_qiran` or `hajj_ifrad`.
  final String ritual;
  final GuideStatus status;

  /// The step on screen (stable step ID from the guide file).
  final String stepId;

  /// Steps the pilgrim marked as completed, by hand only.
  final Set<String> completed;
  final DateTime startedAt;
  final DateTime updatedAt;

  GuideSession copyWith({
    GuideStatus? status,
    String? stepId,
    Set<String>? completed,
    DateTime? updatedAt,
  }) => GuideSession(
    ritual: ritual,
    status: status ?? this.status,
    stepId: stepId ?? this.stepId,
    completed: completed ?? this.completed,
    startedAt: startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toJson() => {
    'ritual': ritual,
    'status': status.name,
    'stepId': stepId,
    'completed': completed.toList(),
    'startedAt': startedAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  static GuideSession? fromJson(Object? json) {
    if (json is! Map) return null;
    final Object? ritual = json['ritual'];
    final Object? stepId = json['stepId'];
    final Object? done = json['completed'];
    if (ritual is! String ||
        !GuidedRituals.all.contains(ritual) ||
        stepId is! String) {
      return null;
    }
    final DateTime now = DateTime.fromMillisecondsSinceEpoch(0);
    return GuideSession(
      ritual: ritual,
      status: GuideStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => GuideStatus.paused,
      ),
      stepId: stepId,
      completed: done is List ? done.whereType<String>().toSet() : const {},
      startedAt: DateTime.tryParse('${json['startedAt']}') ?? now,
      updatedAt: DateTime.tryParse('${json['updatedAt']}') ?? now,
    );
  }
}

/// Where the reader last was in Learning Mode. Kept apart from the guide:
/// reading a step never marks it as completed.
@immutable
class LearningPosition {
  const LearningPosition(this.ritual, this.stepId);

  final String ritual;
  final String stepId;
}

/// Lightweight local session for the two modes (Phase 12), stored under
/// `guided.v1`. Completed steps are also mirrored into `progress.v1`
/// (docs/CONTENT_MODEL.md §10) for the Phase 14 progress screens.
///
/// A step becomes completed only when the pilgrim taps "Mark as
/// completed": never from visiting a screen, playing audio, time passing
/// or location (the app has no location access).
class GuideSessionController extends ChangeNotifier {
  GuideSessionController(this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final PreferencesStore _store;
  final DateTime Function() _clock;
  static const int version = 1;

  GuideSession? _session;
  AppMode _mode = AppMode.learning;
  LearningPosition? _learning;

  GuideSession? get session => _session;
  AppMode get mode => _mode;
  LearningPosition? get learning => _learning;

  /// A guide that is active or paused (not finished).
  bool get hasOpenGuide =>
      _session != null && _session!.status != GuideStatus.completed;

  bool isOpenGuideFor(String ritual) =>
      hasOpenGuide && _session!.ritual == ritual;

  void load() {
    final Map<String, Object?>? json = _store.readJson(StorageKeys.guided);
    _session = GuideSession.fromJson(json?['guide']);
    _mode = json?['mode'] == AppMode.guided.name
        ? AppMode.guided
        : AppMode.learning;
    final Object? l = json?['learning'];
    _learning =
        l is Map &&
            l['ritual'] is String &&
            GuidedRituals.all.contains(l['ritual']) &&
            l['stepId'] is String
        ? LearningPosition(l['ritual'] as String, l['stepId'] as String)
        : null;
    notifyListeners();
  }

  /// Starts [ritual] at [firstStepId], replacing any other guide. Screens
  /// ask the pilgrim to confirm before replacing an open guide.
  Future<void> start(String ritual, String firstStepId) async {
    final DateTime now = _clock();
    if (_session != null) _clearProgress(_session!.ritual);
    _session = GuideSession(
      ritual: ritual,
      status: GuideStatus.active,
      stepId: firstStepId,
      completed: const {},
      startedAt: now,
      updatedAt: now,
    );
    _mode = AppMode.guided;
    await _save();
  }

  /// Moves the guide to [stepId] (previous / next / step list). Any order
  /// is allowed: some steps may legitimately be done in another order.
  Future<void> goTo(String stepId) async {
    final GuideSession? s = _session;
    if (s == null || s.stepId == stepId) return;
    _session = s.copyWith(stepId: stepId, updatedAt: _clock());
    await _save();
  }

  Future<void> toggleCompleted(String stepId) async {
    final GuideSession? s = _session;
    if (s == null) return;
    final Set<String> done = {...s.completed};
    if (!done.remove(stepId)) done.add(stepId);
    _session = s.copyWith(
      completed: done,
      status: s.status == GuideStatus.completed ? GuideStatus.active : null,
      updatedAt: _clock(),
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
  Future<void> finish() => _setStatus(GuideStatus.completed);

  /// Deletes the guide and its completed steps (after confirmation).
  Future<void> reset() async {
    if (_session != null) _clearProgress(_session!.ritual);
    _session = null;
    _mode = AppMode.learning;
    await _save();
  }

  Future<void> setMode(AppMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    await _save();
  }

  /// Remembers the step being read in Learning Mode.
  Future<void> recordLearning(String ritual, String stepId) async {
    if (!GuidedRituals.all.contains(ritual)) return;
    final LearningPosition? l = _learning;
    if (l != null &&
        l.ritual == ritual &&
        l.stepId == stepId &&
        _mode == AppMode.learning) {
      return;
    }
    _learning = LearningPosition(ritual, stepId);
    _mode = AppMode.learning;
    await _save();
  }

  Future<void> _setStatus(GuideStatus status) async {
    final GuideSession? s = _session;
    if (s == null || s.status == status) return;
    _session = s.copyWith(status: status, updatedAt: _clock());
    await _save();
  }

  Future<void> _save() async {
    notifyListeners();
    final GuideSession? s = _session;
    final LearningPosition? l = _learning;
    await _store.writeJson(StorageKeys.guided, {
      'v': version,
      'mode': _mode.name,
      'guide': s?.toJson(),
      'learning': l == null ? null : {'ritual': l.ritual, 'stepId': l.stepId},
    });
    if (s != null) await _writeProgress(s);
  }

  /// `progress.v1`: `{v, rituals: {ritual: {stepId: "done"}}}`.
  Future<void> _writeProgress(GuideSession s) async {
    final Map<String, Object?> json =
        _store.readJson(StorageKeys.progress) ?? {};
    final Map<String, Object?> rituals = {
      ...?(json['rituals'] as Map?)?.cast<String, Object?>(),
    };
    rituals[s.ritual] = {for (final String id in s.completed) id: 'done'};
    await _store.writeJson(StorageKeys.progress, {'v': 1, 'rituals': rituals});
  }

  void _clearProgress(String ritual) {
    final Map<String, Object?>? json = _store.readJson(StorageKeys.progress);
    final Object? rituals = json?['rituals'];
    if (rituals is! Map || !rituals.containsKey(ritual)) return;
    final Map<String, Object?> next = {...rituals.cast<String, Object?>()}
      ..remove(ritual);
    _store.writeJson(StorageKeys.progress, {'v': 1, 'rituals': next});
  }
}
