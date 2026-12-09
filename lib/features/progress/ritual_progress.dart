import '../../core/content/content_models.dart';
import '../../core/content/content_repository.dart';
import '../../core/content/content_types.dart';
import '../../core/state/guide_session_controller.dart';

/// How the content describes a step, for progress only (Phase 14).
///
/// Nothing here is a new ruling: it is read from the bundled guide
/// (`condition`) and the step's ruling record (categories per school).
enum StepNeed {
  /// The guide says the step applies only in some cases (`condition`).
  conditional,

  /// Every visible school position is sunnah or mubah.
  optional,

  /// At least one visible school position is rukn, wajib, shart (or the
  /// step concerns a prohibition).
  required,

  /// No visible ruling (e.g. preparation, or production without
  /// approved rulings). Counted, and cannot be left out.
  unclassified,
}

/// One step of a session with its progress state.
class StepProgress {
  const StepProgress({
    required this.step,
    required this.need,
    required this.done,
    required this.excluded,
  });

  final GuideStep step;
  final StepNeed need;

  /// Marked as completed by the pilgrim.
  final bool done;

  /// Marked "I will not do this" by the pilgrim.
  final bool excluded;

  /// Only steps the content marks as optional or conditional may be left
  /// out. Required and unclassified steps never can.
  bool get canExclude =>
      need == StepNeed.optional || need == StepNeed.conditional;

  /// Counted in the progress: not left out, and a conditional step only
  /// once it was marked as done (it applies to this pilgrim).
  /// A stored exclusion of a required step is ignored.
  bool get applicable =>
      !(excluded && canExclude) && (need != StepNeed.conditional || done);
}

/// Progress of one guide session, calculated from the guide's current
/// steps (stable step IDs) rather than stored percentages. Completed IDs
/// that are no longer in the guide are ignored here but kept in storage.
///
/// 100% means only that every counted step was marked in this app. It is
/// never a statement that a Hajj or Umrah is valid or accepted.
class RitualProgress {
  const RitualProgress({
    required this.ritual,
    required this.steps,
    required this.current,
  });

  factory RitualProgress.of(ContentSnapshot content, GuideSession session) {
    final List<GuideStep> steps = content.stepsOf(session.ritual);
    return RitualProgress(
      ritual: session.ritual,
      steps: [
        for (final GuideStep s in steps)
          StepProgress(
            step: s,
            need: needOf(content, s),
            done: session.completed.contains(s.id),
            excluded: session.excluded.contains(s.id),
          ),
      ],
      current: steps.where((s) => s.id == session.stepId).firstOrNull,
    );
  }

  final String ritual;
  final List<StepProgress> steps;

  /// The last step visited in the session, if it is still in the guide.
  final GuideStep? current;

  /// Applicable steps (the denominator).
  int get total => steps.where((s) => s.applicable).length;

  /// Applicable steps marked as completed.
  int get completed => steps.where((s) => s.applicable && s.done).length;

  int get remaining => total - completed;

  /// Whole percent, rounded like the shared ProgressRing, but 100 only
  /// when nothing is left.
  int get percent {
    if (total == 0) return 0;
    final int p = ((completed / total) * 100).round();
    return p >= 100 && completed < total ? 99 : p;
  }

  double get fraction => total == 0 ? 0 : completed / total;

  /// The first applicable step not yet marked, in guide order.
  GuideStep? get nextOpen =>
      steps.where((s) => s.applicable && !s.done).firstOrNull?.step;

  /// What the content says about [step] (see [StepNeed]).
  static StepNeed needOf(ContentSnapshot content, GuideStep step) {
    if (step.condition.values.values.any((v) => v.trim().isNotEmpty)) {
      return StepNeed.conditional;
    }
    final StepRuling? ruling = content.rulingForStep(step.id);
    if (ruling == null) return StepNeed.unclassified;
    final List<RulingCategory> cats = [
      for (final RulingPosition p in ruling.positions)
        if (p.category != null) p.category!,
    ];
    if (cats.isEmpty) return StepNeed.unclassified;
    final bool allOptional = cats.every(
      (c) => c == RulingCategory.sunnah || c == RulingCategory.mubah,
    );
    return allOptional ? StepNeed.optional : StepNeed.required;
  }
}

/// Learning Mode progress for one ritual: what was studied, never what
/// was performed.
class LearningProgress {
  const LearningProgress({
    required this.total,
    required this.viewed,
    required this.studied,
  });

  factory LearningProgress.of(
    ContentSnapshot content,
    String ritual,
    LessonProgress lessons,
  ) {
    final Set<String> ids = {
      for (final GuideStep s in content.stepsOf(ritual)) s.id,
    };
    return LearningProgress(
      total: ids.length,
      viewed: lessons.viewed.where(ids.contains).length,
      studied: lessons.studied.where(ids.contains).length,
    );
  }

  final int total;
  final int viewed;
  final int studied;

  int get percent => total == 0 ? 0 : ((studied / total) * 100).round();
}
