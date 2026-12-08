import '../constants/storage_keys.dart';
import '../storage/preferences_store.dart';

/// Read-only summary of `progress.v1` (docs/CONTENT_MODEL.md §10), used by
/// Home to decide whether to show "Continue your journey".
///
/// Nothing writes progress yet (that arrives with the guides in a later
/// phase), so on a fresh install [latest] is `null` and the card is hidden.
class ProgressSummary {
  const ProgressSummary(this.doneByRitual);

  /// Ritual id ("umrah", "hajj_tamattu", …) → number of steps marked done.
  final Map<String, int> doneByRitual;

  factory ProgressSummary.read(PreferencesStore store) {
    final Object? rituals = store.readJson(StorageKeys.progress)?['rituals'];
    final Map<String, int> done = {};
    if (rituals is Map) {
      rituals.forEach((ritual, steps) {
        if (ritual is String && steps is Map) {
          final int n = steps.values.where((v) => v == 'done').length;
          if (n > 0) done[ritual] = n;
        }
      });
    }
    return ProgressSummary(done);
  }

  /// The ritual with the most completed steps, or `null` when there is none.
  MapEntry<String, int>? get latest {
    if (doneByRitual.isEmpty) return null;
    return doneByRitual.entries.reduce((a, b) => b.value > a.value ? b : a);
  }
}
