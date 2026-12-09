import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/content/content_types.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/guide_session_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../navigation/home_based_navigation.dart';
import '../../../shared/widgets/widgets.dart';
import '../../progress/guide_actions.dart';
import 'guided_counter_slot.dart';
import 'guided_dua_audio.dart';
import 'guided_mode_screen.dart' show confirmGuideReset;
import 'guided_review_screen.dart';

/// S13 Guided step (Phase 12): one step of the open guide, made for use
/// during the rites. It shows the ritual, step number, day and place, the
/// illustration, short actions, conditions, warnings, the order note and
/// the step's supplications. The full explanation and the evidence are
/// collapsed below. A fixed bar holds "Mark as completed", previous and
/// next.
///
/// The step comes from the same guide file as Learning Mode; nothing is
/// rewritten here. Completion is only ever set by the pilgrim's tap.
class GuidedSessionScreen extends StatefulWidget {
  const GuidedSessionScreen({super.key, required this.ritual});

  final String ritual;

  @override
  State<GuidedSessionScreen> createState() => _GuidedSessionScreenState();
}

class _GuidedSessionScreenState extends State<GuidedSessionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final GuideSessionController g = AppScope.of(context).guide;
      // Opening the guide screen resumes a paused guide of this ritual.
      if (g.session?.ritual == widget.ritual) {
        if (g.session!.status == GuideStatus.paused) g.resume();
        g.setMode(AppMode.guided);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final GuideSessionController guide = AppScope.of(context).guide;
    return ContentBuilder(
      builder: (context, content) => ListenableBuilder(
        listenable: guide,
        builder: (context, _) {
          final GuideSession? s = guide.session;
          final List<GuideStep> steps = content.stepsOf(widget.ritual);
          // No guide of this ritual (or no content): show the review.
          if (s == null || s.ritual != widget.ritual || steps.isEmpty) {
            return GuidedReviewScreen(ritual: widget.ritual);
          }
          final int index = steps.indexWhere((x) => x.id == s.stepId);
          return _GuidedStepPage(
            ritual: widget.ritual,
            session: s,
            steps: steps,
            index: index < 0 ? 0 : index,
            content: content,
          );
        },
      ),
    );
  }
}

class _GuidedStepPage extends StatelessWidget {
  const _GuidedStepPage({
    required this.ritual,
    required this.session,
    required this.steps,
    required this.index,
    required this.content,
  });

  final String ritual;
  final GuideSession session;
  final List<GuideStep> steps;
  final int index;
  final ContentSnapshot content;

  GuideStep get step => steps[index];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final GuideSessionController guide = AppScope.of(context).guide;
    final Guide? g = content.guide(ritual);
    final String title = step.title.pick(locale) ?? step.id;
    final String? day = g?.section(step.sectionId)?.day.pick(locale);
    final String? location = step.location.pick(locale);
    final String? condition = step.condition.pick(locale);
    final String? orderNote = step.orderNote.pick(locale);
    List<String> pick(List<LocalizedText> l) => [
      for (final LocalizedText x in l) ?x.pick(locale),
    ];
    final List<String> actions = pick(step.actions);
    final List<String> instructions = pick(step.instructions);
    final List<String> warnings = pick(step.warnings);
    final List<Illustration> illustrations = content.illustrationsForStep(
      step.id,
    );
    final List<Dua> duas = [
      for (final String id in step.duaIds) ?content.dua(id),
    ]..sort((a, b) => (a.isRitual ? 0 : 1).compareTo(b.isRitual ? 0 : 1));
    final StepRuling? ruling = content.rulingForStep(step.id);
    final List<Evidence> evidence = content.evidenceForStep(step.id);
    final int done = steps
        .where((x) => session.completed.contains(x.id))
        .length;
    final bool isDone = session.completed.contains(step.id);
    final bool last = index == steps.length - 1;
    // Larger text for reading while walking or outdoors.
    final TextStyle big = t.titleMedium!.copyWith(height: 1.45);

    Future<void> openLearning() async {
      await context.push(AppRoutes.step(step.id));
      await guide.setMode(AppMode.guided);
    }

    Future<void> finish() async {
      await GuideActions.finish(AppScope.of(context));
      if (context.mounted) await context.push(AppRoutes.guidedComplete(ritual));
    }

    return GuidedStepAudioScope(
      stepId: step.id,
      duaIds: [for (final Dua d in duas) d.id],
      child: AppScrollPage(
        screenId: 'S13',
        title: title,
        overline: l10n.ritualName(ritual),
        actions: [
          // Saving a step never changes the guide's progress.
          BookmarkButton(
            key: const ValueKey('guided-bookmark'),
            bookmarkKey: 'step:${step.id}',
          ),
          IconButton(
            key: const ValueKey('guided-steps'),
            tooltip: l10n.guidedSteps,
            onPressed: () => _showSteps(context),
            icon: const Icon(Icons.format_list_numbered_rounded),
          ),
          PopupMenuButton<String>(
            key: const ValueKey('guided-menu'),
            tooltip: l10n.guidedMenu,
            onSelected: (v) async {
              switch (v) {
                case 'learn':
                  await openLearning();
                case 'pause':
                  await guide.pause();
                  if (context.mounted) context.goViaHome(AppRoutes.guidedMode);
                case 'exit':
                  context.go(AppRoutes.home);
                case 'reset':
                  if (await confirmGuideReset(context, ritual) &&
                      context.mounted) {
                    context.goViaHome(AppRoutes.guidedMode);
                  }
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                key: const ValueKey('guided-menu-learn'),
                value: 'learn',
                child: Text(l10n.guidedOpenLearning),
              ),
              PopupMenuItem(
                key: const ValueKey('guided-menu-pause'),
                value: 'pause',
                child: Text(l10n.guidedPause),
              ),
              PopupMenuItem(
                key: const ValueKey('guided-menu-exit'),
                value: 'exit',
                child: Text(l10n.guidedExit),
              ),
              PopupMenuItem(
                key: const ValueKey('guided-menu-reset'),
                value: 'reset',
                child: Text(l10n.guidedReset),
              ),
            ],
          ),
        ],
        bottomBar: _GuidedBar(
          isDone: isDone,
          onToggle: () => guide.toggleCompleted(step.id),
          onPrevious: index > 0 ? () => guide.goTo(steps[index - 1].id) : null,
          onNext: last ? finish : () => guide.goTo(steps[index + 1].id),
          last: last,
        ),
        children: [
          // Position and overall progress.
          Text(
            l10n.stepOfTotal(index + 1, steps.length),
            key: const ValueKey('guided-step-number'),
            style: t.titleMedium!.copyWith(color: p.primary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Semantics(
            label: l10n.guidedProgress(done, steps.length),
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: AppRadius.pillAll,
              child: LinearProgressIndicator(
                key: const ValueKey('guided-progress'),
                minHeight: 8,
                value: done / steps.length,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.guidedProgress(done, steps.length), style: t.bodyMedium),
          if (content.needsLabel(step.review)) ...[
            const SizedBox(height: AppSpacing.sm),
            const DraftContentNotice(),
          ],
          if (day != null || location != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              key: const ValueKey('guided-day-location'),
              children: [
                if (step.icon != null) ...[
                  SvgIconBadge(step.icon!),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(
                  child: Text(
                    [?day, ?location].join(' · '),
                    style: big.copyWith(color: p.goldText),
                  ),
                ),
              ],
            ),
          ],
          if (condition != null) ...[
            const SizedBox(height: AppSpacing.sm),
            InfoNote(key: const ValueKey('guided-condition'), text: condition),
          ],
          // Ritual directions are not mirrored in Arabic.
          if (illustrations.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            IllustrationView(
              illustration: illustrations.first,
              content: content,
              title: title,
            ),
          ],
          SectionHeader(title: l10n.stepWhatToDo),
          if (actions.isNotEmpty)
            InstructionCard(
              key: const ValueKey('guided-actions'),
              title: l10n.stepWhatToDo,
              items: actions,
            )
          else if (instructions.isNotEmpty)
            Text(
              instructions.first,
              key: const ValueKey('guided-actions'),
              style: big,
            )
          else
            const PendingSection(),
          GuidedCounterSlot(ritual: ritual, step: step),
          if (warnings.isNotEmpty) ...[
            SectionHeader(title: l10n.sectionWarnings),
            for (final String w in warnings)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  key: const ValueKey('guided-warning'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(AppIcons.warning, color: p.error),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(child: Text(w, style: big)),
                  ],
                ),
              ),
          ],
          if (orderNote != null) ...[
            SectionHeader(title: l10n.sectionOrderNote),
            InfoNote(key: const ValueKey('guided-order-note'), text: orderNote),
          ],
          if (duas.isNotEmpty) ...[
            SectionHeader(title: l10n.sectionDuas),
            for (final Dua d in duas) ...[
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: ValueKey('guided-dua-${d.id}'),
                  borderRadius: AppRadius.lgAll,
                  onTap: () => context.push(AppRoutes.dua(d.id)),
                  child: AppSurface(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    d.title.pick(locale) ?? d.id,
                                    style: t.titleMedium,
                                  ),
                                  Text(
                                    l10n.duaKind(d.kind ?? ''),
                                    style: t.bodySmall!.copyWith(
                                      color: p.goldText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (content.audioFor(d) case final AudioRecord r
                                when r.path != null) ...[
                              const SizedBox(width: AppSpacing.sm),
                              GuidedDuaAudioButton(dua: d, record: r),
                            ],
                          ],
                        ),
                        if (d.arabic != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          ArabicText(d.arabic!, size: 24),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const ListGap(),
            ],
          ],
          const SizedBox(height: AppSpacing.sm),
          // Detail stays one tap away, without crowding the step.
          _Expandable(
            key: const ValueKey('guided-details'),
            icon: AppIcons.learn,
            title: l10n.guidedDetails,
            children: [
              for (final String i in instructions)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(i, style: t.bodyLarge),
                ),
            ],
          ),
          _Expandable(
            key: const ValueKey('guided-evidence'),
            icon: AppIcons.evidence,
            title: l10n.guidedEvidence,
            children: [
              if (ruling != null)
                for (final RulingPosition pos in ruling.positions)
                  RulingPositionLine(position: pos, content: content),
              for (final Evidence e in evidence) ...[
                const SizedBox(height: AppSpacing.sm),
                EvidenceView(evidence: e, content: content),
              ],
              if (ruling == null && evidence.isEmpty)
                PendingSection(text: l10n.rulingPendingReview),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton.secondary(
            key: const ValueKey('guided-open-learning'),
            label: l10n.guidedOpenLearning,
            icon: AppIcons.learn,
            onPressed: openLearning,
          ),
        ],
      ),
    );
  }

  Future<void> _showSteps(BuildContext context) {
    final String locale = Localizations.localeOf(context).languageCode;
    final GuideSessionController guide = AppScope.of(context).guide;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * 0.8,
          ),
          child: ListView(
            key: const ValueKey('guided-steps-sheet'),
            shrinkWrap: true,
            children: [
              for (int i = 0; i < steps.length; i++)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  child: StepTile(
                    key: ValueKey('guided-goto-${steps[i].id}'),
                    number: i + 1,
                    title: steps[i].title.pick(locale) ?? steps[i].id,
                    status: session.completed.contains(steps[i].id)
                        ? StepStatus.done
                        : StepStatus.pending,
                    onTap: () {
                      guide.goTo(steps[i].id);
                      Navigator.of(sheet).pop();
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Collapsed section with a large tap target.
class _Expandable extends StatelessWidget {
  const _Expandable({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ExpansionTile(
      tilePadding: EdgeInsets.zero,
      minTileHeight: 56,
      childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      leading: Icon(icon, color: context.palette.goldText),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      children: children,
    ),
  );
}

/// Fixed bar: "Mark as completed" (a toggle) above previous / next. Big
/// buttons within thumb reach, no animation.
class _GuidedBar extends StatelessWidget {
  const _GuidedBar({
    required this.isDone,
    required this.onToggle,
    required this.onPrevious,
    required this.onNext,
    required this.last,
  });

  final bool isDone;
  final VoidCallback onToggle;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    const Size big = Size.fromHeight(56);
    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                toggled: isDone,
                hint: isDone ? l10n.guidedUndoHint : null,
                child: SizedBox(
                  width: double.infinity,
                  child: isDone
                      ? FilledButton.icon(
                          key: const ValueKey('guided-complete'),
                          style: FilledButton.styleFrom(
                            minimumSize: big,
                            backgroundColor: p.success,
                            foregroundColor: p.onSuccess,
                          ),
                          onPressed: onToggle,
                          icon: const Icon(AppIcons.checkCircle),
                          label: Text(l10n.guidedCompleted),
                        )
                      : OutlinedButton.icon(
                          key: const ValueKey('guided-complete'),
                          style: OutlinedButton.styleFrom(minimumSize: big),
                          onPressed: onToggle,
                          icon: const Icon(AppIcons.check),
                          label: Text(l10n.guidedMarkComplete),
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('guided-previous'),
                      style: OutlinedButton.styleFrom(minimumSize: big),
                      onPressed: onPrevious,
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: Text(
                        l10n.guidedPrevShort,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton.icon(
                      key: ValueKey(last ? 'guided-finish' : 'guided-next'),
                      style: FilledButton.styleFrom(minimumSize: big),
                      onPressed: onNext,
                      icon: Icon(
                        last ? AppIcons.check : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        last ? l10n.guidedFinish : l10n.guidedNextShort,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
