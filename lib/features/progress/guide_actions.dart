import '../../core/state/app_scope.dart';
import '../../core/state/guide_session_controller.dart';

/// Guide session actions that also touch the Tawaf and Sa'i counters
/// (Phase 14). Counters stay independent; only these two moments link
/// them to a guide session.
abstract final class GuideActions {
  /// Opens [ritual] in Guided Mode (resuming its open session if any).
  /// A new session of a ritual that was finished before starts its
  /// counters at 0; the old counts stay in that session's history.
  static Future<void> start(
    AppServices s,
    String ritual,
    String firstStepId,
  ) async {
    final GuideSession? created = await s.guide.start(ritual, firstStepId);
    if (created == null) return;
    final DateTime? last = s.guide.lastFinished(ritual);
    if (last != null) await s.counters.clearFinished(ritual, last);
  }

  /// Finishes the current session, keeping its counter counts in the
  /// history. Finishing says nothing about validity.
  static Future<void> finish(AppServices s) async {
    final GuideSession? g = s.guide.session;
    if (g == null) return;
    await s.guide.finish(counters: s.counters.countsFor(g.ritual));
  }
}
