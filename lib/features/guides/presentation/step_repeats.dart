import '../../../core/content/content_models.dart';
import '../../../core/content/content_types.dart';

/// Display rules that keep a guide from saying the same thing twice
/// (owner's request after Phase 07). They only decide what is shown; the
/// content files keep every text.
abstract final class StepRepeats {
  static String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[\s\-‑]+'), ' ').trim();

  /// Whether a section heading only repeats a step title: "Muzdalifa" over
  /// "Habeen-joogga Muzdalifa", "Diyaargarowga" over "Diyaargarowga Xajka".
  static bool titleRepeats(String? sectionTitle, String? stepTitle) {
    if (sectionTitle == null || stepTitle == null) return false;
    final String a = _norm(sectionTitle), b = _norm(stepTitle);
    return b.contains(a) || a.contains(b);
  }

  /// The step before [step] in the same section (same day or place).
  static GuideStep? _previousInSection(GuideStep step, List<GuideStep> steps) {
    final int i = steps.indexWhere((s) => s.id == step.id);
    if (i <= 0) return null;
    final GuideStep prev = steps[i - 1];
    return prev.sectionId == step.sectionId ? prev : null;
  }

  /// Warnings of [step] that the step before it, on the same day, already
  /// showed word for word. A warning is shown on the first step of the day
  /// that has it and not again on the steps right after it.
  static List<String> newWarnings(
    GuideStep step,
    List<GuideStep> steps,
    String locale,
  ) {
    final GuideStep? prev = _previousInSection(step, steps);
    final Set<String> before = {
      for (final LocalizedText w in prev?.warnings ?? const []) ?w.pick(locale),
    };
    return [
      for (final LocalizedText w in step.warnings)
        if (w.pick(locale) case final String text when !before.contains(text))
          text,
    ];
  }

  /// The order note of [step], unless the step before it on the same day
  /// showed the same note.
  static String? newOrderNote(
    GuideStep step,
    List<GuideStep> steps,
    String locale,
  ) {
    final String? note = step.orderNote.pick(locale);
    if (note == null) return null;
    final GuideStep? prev = _previousInSection(step, steps);
    return prev?.orderNote.pick(locale) == note ? null : note;
  }
}
