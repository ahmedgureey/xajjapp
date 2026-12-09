import '../../core/content/content_models.dart';
import '../../core/content/content_repository.dart';
import '../../core/state/counter_controller.dart';
import '../../core/state/guide_session_controller.dart';
import '../../navigation/app_routes.dart';

/// Which guide steps have a counter, and which session a counter screen
/// opens when no step is given (Phase 13).
abstract final class CounterSteps {
  /// Steps marked `tawaf_counter` (Tawaf of Umrah, arrival and Ifadah) and
  /// the farewell Tawaf are counted in circuits; `sai_counter` steps in
  /// passages. All these steps share the approved Tawaf or Sa'i diagram.
  static CounterType? typeOf(GuideStep step) => switch (step.icon) {
    'tawaf_counter' || 'farewell' => CounterType.tawaf,
    'sai_counter' => CounterType.sai,
    _ => null,
  };

  /// The visible steps of [ritual] counted with [type], in guide order.
  static List<GuideStep> stepsOf(
    ContentSnapshot content,
    String ritual,
    CounterType type,
  ) => [
    for (final GuideStep s in content.stepsOf(ritual))
      if (typeOf(s) == type) s,
  ];

  /// The session to open for [type] without a step:
  ///
  /// 1. the given [ritual], else the open guide's ritual: the first
  ///    counter step at or after the guide's current step (or the first
  ///    unfinished one);
  /// 2. otherwise the most recently changed unfinished session;
  /// 3. otherwise none, and the screen asks which step to count.
  static CounterRef? defaultRef(
    ContentSnapshot content,
    GuideSessionController guide,
    CounterController counters,
    CounterType type, {
    String? ritual,
  }) {
    final GuideSession? g = guide.hasOpenGuide ? guide.session : null;
    final String? r = ritual ?? g?.ritual;
    if (r != null) {
      final List<GuideStep> steps = stepsOf(content, r, type);
      if (steps.isNotEmpty) {
        GuideStep? pick;
        if (g != null && g.ritual == r) {
          final List<GuideStep> all = content.stepsOf(r);
          final int at = all.indexWhere((s) => s.id == g.stepId);
          pick = steps
              .where((s) => all.indexOf(s) >= at && at >= 0)
              .firstOrNull;
        }
        pick ??= steps
            .where(
              (s) => !counters
                  .session(CounterRef(type, ritual: r, stepId: s.id))
                  .isComplete,
            )
            .firstOrNull;
        pick ??= steps.first;
        return CounterRef(type, ritual: r, stepId: pick.id);
      }
    }
    for (final CounterSession s in counters.unfinished) {
      if (s.ref.type == type && content.step(s.ref.stepId!) != null) {
        return s.ref;
      }
    }
    return null;
  }

  /// The counter route for [ref].
  static String routeFor(CounterRef ref) {
    final String base = ref.type == CounterType.tawaf
        ? AppRoutes.tawafCounter
        : AppRoutes.saiCounter;
    if (ref.isPractice) return '$base?practice=1';
    return '$base?step=${ref.stepId}';
  }
}
