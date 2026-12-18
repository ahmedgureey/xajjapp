import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/content/content_types.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/counter_controller.dart';
import '../../../core/state/guide_session_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../navigation/home_based_navigation.dart';
import '../../../shared/widgets/widgets.dart';
import '../../counters/counter_steps.dart';
import 'step_repeats.dart';

/// S10 for a guide step (Umrah or one Hajj type), from the content files:
/// title and position, day and place, illustration area, instructions,
/// duas, ruling, evidence, order and timing, common mistakes, warnings,
/// previous / next. The last Umrah step leads to the completion screen.
///
/// Sections without reviewed content show their pending state. Nothing is
/// filled in by the app itself.
class GuideStepPage extends StatelessWidget {
  const GuideStepPage({
    super.key,
    required this.ritual,
    required this.step,
    required this.content,
  });

  final String ritual;
  final GuideStep step;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final List<GuideStep> steps = content.stepsOf(ritual);
    final int index = steps.indexWhere((s) => s.id == step.id);
    final String title = step.title.pick(locale) ?? step.id;
    final Guide? guide = content.guide(ritual);
    final GuideSection? section = guide?.section(step.sectionId);
    final String? day = section?.day.pick(locale);
    final String? location = step.location.pick(locale);
    final String? condition = step.condition.pick(locale);
    // A note or warning the step before (same day) already showed is not
    // repeated; the content files keep it.
    final String? orderNote = StepRepeats.newOrderNote(step, steps, locale);
    final List<String> instructions = [
      for (final LocalizedText i in step.instructions) ?i.pick(locale),
    ];
    final List<String> actions = [
      for (final LocalizedText a in step.actions) ?a.pick(locale),
    ];
    final List<String> warnings = StepRepeats.newWarnings(step, steps, locale);
    final List<Mistake> mistakes = content.mistakesForStep(step.id);
    // Counted steps offer a practice counter: Learning Mode never
    // touches a real counter session (Phase 13).
    final CounterType? counterType = CounterSteps.typeOf(step);
    final (String, String)? counter = counterType == null
        ? null
        : (
            CounterSteps.routeFor(CounterRef.practice(counterType)),
            counterType == CounterType.tawaf
                ? l10n.screenTawafCounter
                : l10n.screenSaiCounter,
          );
    // A mistake picture shows inside its mistake card below, not again in
    // the picture list (owner's request: no image twice on one page).
    final Map<String, List<Illustration>> mistakeImages = {
      for (final Mistake m in mistakes)
        m.id: [
          for (final String id in m.illustrationIds)
            if (content.illustration(id) case final Illustration i
                when i.category == 'common_mistake')
              i,
        ],
    };
    final Set<String> shownWithMistake = {
      for (final List<Illustration> l in mistakeImages.values)
        for (final Illustration i in l) i.id,
    };
    final List<Illustration> illustrations = [
      for (final Illustration i in content.illustrationsForStep(step.id))
        if (!shownWithMistake.contains(i.id)) i,
    ];
    final List<Dua> duas = [
      for (final String id in step.duaIds) ?content.dua(id),
    ];

    return AppScrollPage(
      screenId: 'S10',
      title: title,
      overline: l10n.stepOfTotal(index + 1, steps.length),
      actions: [
        BookmarkButton(
          key: const ValueKey('step-bookmark'),
          bookmarkKey: 'step:${step.id}',
        ),
      ],
      children: [
        Semantics(
          label: l10n.stepOfTotal(index + 1, steps.length),
          excludeSemantics: true,
          child: ClipRRect(
            borderRadius: AppRadius.pillAll,
            child: LinearProgressIndicator(
              value: steps.isEmpty ? 0 : (index + 1) / steps.length,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (content.needsLabel(step.review)) ...[
          const DraftContentNotice(),
          const SizedBox(height: AppSpacing.md),
        ],
        Row(
          key: const ValueKey('step-day-location'),
          children: [
            if (step.icon != null) ...[
              SvgIconBadge(step.icon!),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (section != null &&
                      !StepRepeats.titleRepeats(
                        section.title.pick(locale),
                        title,
                      ))
                    Text(
                      section.title.pick(locale) ?? section.id,
                      style: t.titleSmall,
                    ),
                  if (day != null || location != null)
                    Text(
                      l10n.stepDayLocation(day ?? '', location ?? ''),
                      style: t.bodyMedium!.copyWith(color: p.goldText),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (condition != null) ...[
          const SizedBox(height: AppSpacing.sm),
          InfoNote(key: const ValueKey('step-condition'), text: condition),
        ],
        const SizedBox(height: AppSpacing.md),
        // Not mirrored in Arabic: ritual directions must stay as they are.
        if (illustrations.isEmpty)
          Directionality(
            textDirection: TextDirection.ltr,
            child: IllustrationContainer(
              key: const ValueKey('step-illustration-pending'),
              semanticLabel: l10n.illustrationPlaceholderLabel(title),
              approved: false,
              placeholderText: l10n.illustrationPending,
              aspectRatio: 16 / 9,
            ),
          )
        else
          IllustrationView(
            illustration: illustrations.first,
            content: content,
            title: title,
          ),
        if (instructions.isNotEmpty || actions.isNotEmpty) ...[
          SectionHeader(title: l10n.howToDoIt),
          if (instructions.isNotEmpty)
            _NumberedCard(
              key: const ValueKey('step-instructions'),
              items: instructions,
            ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            InstructionCard(
              key: const ValueKey('step-actions'),
              title: l10n.stepWhatToDo,
              items: actions,
            ),
          ],
          if (counter != null) ...[
            const SizedBox(height: AppSpacing.xs),
            AppListCard(
              key: const ValueKey('step-counter'),
              leading: SvgIconBadge(
                counterType == CounterType.tawaf
                    ? 'tawaf_counter'
                    : 'sai_counter',
              ),
              title: l10n.counterPracticeOpen,
              subtitle: counter.$2,
              description: l10n.counterPractice,
              onTap: () => context.push(counter.$1),
            ),
          ],
        ],
        // Warnings sit right after the instructions (Phase 18), not at the
        // end of the page, so they are seen before the long sections.
        if (warnings.isNotEmpty) ...[
          SectionHeader(title: l10n.sectionWarnings),
          _WarningCard(items: warnings),
        ],
        if (duas.isNotEmpty) SectionHeader(title: l10n.sectionDuas),
        for (final Dua d in duas) ...[
          AppListCard(
            key: ValueKey('step-dua-${d.id}'),
            title: d.title.pick(locale) ?? d.id,
            subtitle: l10n.duaKind(d.kind ?? ''),
            leading: const SvgIconBadge('duas'),
            onTap: () => context.push(AppRoutes.dua(d.id, fromStep: true)),
          ),
          const ListGap(),
        ],
        // No per-school ruling ("Xukunka") section: owner request.
        EvidenceSection(stepId: step.id, title: l10n.evidenceTitle),
        if (orderNote != null) ...[
          SectionHeader(title: l10n.sectionOrderNote),
          InfoNote(key: const ValueKey('step-order-note'), text: orderNote),
        ],
        if (mistakes.isNotEmpty) SectionHeader(title: l10n.commonMistakes),
        for (final Mistake m in mistakes) ...[
          _MistakeCard(
            key: ValueKey('step-mistake-${m.id}'),
            mistake: m,
            locale: locale,
            illustrations: mistakeImages[m.id] ?? const [],
            content: content,
          ),
          const ListGap(),
        ],
        const SizedBox(height: AppSpacing.lg),
        _LearningModeNote(ritual: ritual, stepId: step.id),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: index > 0
                  ? AppButton.secondary(
                      key: const ValueKey('step-previous'),
                      label: l10n.previousStep,
                      onPressed: () =>
                          context.replace(AppRoutes.step(steps[index - 1].id)),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: index >= 0 && index < steps.length - 1
                  ? AppButton(
                      key: const ValueKey('step-next'),
                      label: l10n.nextStep,
                      onPressed: () =>
                          context.replace(AppRoutes.step(steps[index + 1].id)),
                    )
                  : ritual == 'umrah' && index == steps.length - 1
                  ? AppButton(
                      key: const ValueKey('step-complete'),
                      label: l10n.finishUmrah,
                      onPressed: () => context.push(AppRoutes.umrahComplete),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ],
    );
  }
}

/// Learning Mode: reading is not completing. When a guide of this ritual
/// is open, a button returns to it at the step it was on (the guide's
/// position is not moved by reading).
class _LearningModeNote extends StatelessWidget {
  const _LearningModeNote({required this.ritual, required this.stepId});

  final String ritual;
  final String stepId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final GuideSessionController guide = AppScope.of(context).guide;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Study progress (Phase 14): "I have studied this" is never a
        // record of performing the rite.
        ListenableBuilder(
          listenable: guide,
          builder: (context, _) {
            final bool studied = guide.lessons(ritual).studied.contains(stepId);
            return AppButton.secondary(
              key: const ValueKey('learning-studied'),
              label: studied ? l10n.learningStudied : l10n.learningMarkStudied,
              icon: studied ? AppIcons.checkCircle : AppIcons.check,
              onPressed: () => guide.toggleStudied(ritual, stepId),
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        if (guide.isOpenGuideFor(ritual)) ...[
          AppButton.secondary(
            key: const ValueKey('step-to-guided'),
            label: l10n.guidedInGuide,
            icon: AppIcons.guided,
            onPressed: () async {
              await guide.resume();
              if (context.mounted) context.goViaHome(AppRoutes.guided(ritual));
            },
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

/// The warnings of a step in one soft red card, each with its icon.
class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return AppSurface(
      color: p.errorContainer,
      borderColor: p.error.withValues(alpha: 0.3),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (int i, String w) in items.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(AppIcons.warning, color: p.error, size: AppSizes.iconMd),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      w,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "How to do it" paragraphs as numbered lines in one card, so the order
/// is clear at a glance.
class _NumberedCard extends StatelessWidget {
  const _NumberedCard({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppSurface(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (int i, String text) in items.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 26,
                        height: 26,
                        margin: const EdgeInsets.only(top: 2),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.primaryContainer,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: t.labelMedium!.copyWith(
                            color: p.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(text, style: t.bodyLarge)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MistakeCard extends StatelessWidget {
  const _MistakeCard({
    super.key,
    required this.mistake,
    required this.locale,
    required this.illustrations,
    required this.content,
  });

  final Mistake mistake;
  final String locale;
  final List<Illustration> illustrations;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    Widget line(IconData icon, Color color, String? text) => text == null
        ? const SizedBox.shrink()
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: AppSizes.iconMd),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(text, style: t.bodyLarge)),
            ],
          );
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          line(AppIcons.wrong, p.error, mistake.mistake.pick(locale)),
          const SizedBox(height: AppSpacing.xs),
          line(AppIcons.correct, p.success, mistake.correct.pick(locale)),
          if (illustrations.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            IllustrationGrid(illustrations: illustrations, content: content),
          ],
        ],
      ),
    );
  }
}
