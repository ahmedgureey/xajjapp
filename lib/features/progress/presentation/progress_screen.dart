import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/counter_controller.dart';
import '../../../core/state/guide_session_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../../counters/counter_steps.dart';
import '../../counters/presentation/counter_status_pill.dart';
import '../guide_actions.dart';
import '../ritual_progress.dart';

/// S22 Progress dashboard (Phase 14): the current guide session, other
/// open sessions, its counters, study progress (kept apart) and the
/// history of finished sessions.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppServices services = AppScope.of(context);
    return ContentBuilder(
      loading: AppScrollPage(
        screenId: 'S22',
        title: l10n.screenProgress,
        children: const [SizedBox(height: AppSpacing.xxl)],
      ),
      builder: (context, content) => ListenableBuilder(
        listenable: Listenable.merge([services.guide, services.counters]),
        builder: (context, _) => _Dashboard(content: content),
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.content});

  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final AppServices services = AppScope.of(context);
    final GuideSessionController guide = services.guide;
    final GuideSession? current = guide.session;
    final List<GuideSession> others = [
      for (final String r in GuidedRituals.all)
        if (guide.openFor(r) case final GuideSession o when o.id != current?.id)
          o,
    ];
    final List<GuideSession> history = [
      for (final GuideSession h in guide.history)
        if (h.id != current?.id) h,
    ];
    final List<String> studied = [
      for (final String r in GuidedRituals.all)
        if (guide.lessons(r).viewed.isNotEmpty) r,
    ];

    return AppScrollPage(
      screenId: 'S22',
      title: l10n.screenProgress,
      children: [
        if (guide.readOnly) ...[
          InfoNote(
            key: const ValueKey('progress-read-only'),
            text: l10n.progressReadOnly,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (current == null)
          const _EmptyCard()
        else ...[
          SectionHeader(title: l10n.progressCurrentTitle),
          _SessionCard(session: current, content: content),
          _CounterSection(ritual: current.ritual, content: content),
        ],
        if (others.isNotEmpty) ...[
          SectionHeader(title: l10n.progressOtherOpen),
          for (final GuideSession o in others) ...[
            _OtherSessionCard(session: o, content: content),
            const ListGap(),
          ],
        ],
        // Empty sections are left out instead of saying "nothing yet".
        if (studied.isNotEmpty) ...[
          SectionHeader(title: l10n.progressLearningTitle),
          for (final String r in studied) ...[
            _LearningCard(ritual: r, content: content),
            const ListGap(),
          ],
        ],
        if (history.isNotEmpty) ...[
          SectionHeader(title: l10n.progressHistoryTitle),
          for (final GuideSession h in history) ...[
            _HistoryCard(session: h, content: content),
            const ListGap(),
          ],
        ],
        const SizedBox(height: AppSpacing.lg),
        // One quiet footnote, said once.
        Row(
          key: const ValueKey('progress-no-validity'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              AppIcons.info,
              size: AppSizes.iconSm,
              color: context.palette.textSecondary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                l10n.progressNoValidity,
                style: t.bodySmall!.copyWith(
                  color: context.palette.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// No guide in use yet: one card with a short line and the way to start.
class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final AppPalette p = context.palette;
    return AppSurface(
      key: const ValueKey('progress-empty'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              AppIcons.guided,
              color: p.primaryText,
              size: AppSizes.iconLg,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.progressEmpty,
            textAlign: TextAlign.center,
            style: t.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            key: const ValueKey('progress-start'),
            label: l10n.progressStartGuide,
            icon: AppIcons.guided,
            onPressed: () => context.push(AppRoutes.guidedMode),
          ),
        ],
      ),
    );
  }
}

/// A date as yyyy-mm-dd, the same in every language.
String progressDate(DateTime d) {
  final DateTime l = d.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${l.year}-${two(l.month)}-${two(l.day)}';
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session, required this.content});

  final GuideSession session;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final AppPalette p = context.palette;
    final String locale = Localizations.localeOf(context).languageCode;
    final AppServices services = AppScope.of(context);
    final RitualProgress rp = RitualProgress.of(content, session);
    final bool finished = session.status == GuideStatus.completed;
    final String status = switch (session.status) {
      GuideStatus.active => l10n.progressStatusActive,
      GuideStatus.paused => l10n.progressStatusPaused,
      GuideStatus.completed => l10n.progressStatusFinished,
    };
    return AppSurface(
      key: const ValueKey('progress-current'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ProgressRing(
                key: const ValueKey('progress-ring'),
                label: l10n.progressRingLabel,
                done: rp.completed,
                total: rp.total,
                size: 112,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.ritualName(session.ritual),
                      key: const ValueKey('progress-ritual'),
                      style: t.titleLarge,
                    ),
                    Text(
                      status,
                      key: const ValueKey('progress-status'),
                      style: t.labelLarge!.copyWith(color: p.goldText),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  key: const ValueKey('progress-completed'),
                  icon: AppIcons.checkCircle,
                  label: l10n.progressCompletedLabel,
                  value: rp.completed,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _Stat(
                  key: const ValueKey('progress-remaining'),
                  icon: Icons.radio_button_unchecked_rounded,
                  label: l10n.progressRemainingLabel,
                  value: rp.remaining,
                ),
              ),
            ],
          ),
          if (rp.current case final GuideStep cur) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.progressCurrentStep(cur.title.pick(locale) ?? cur.id),
              key: const ValueKey('progress-current-step'),
              style: t.bodyLarge,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (!finished)
            AppButton(
              key: const ValueKey('progress-continue'),
              label: session.status == GuideStatus.paused
                  ? l10n.guidedResume
                  : l10n.guidedContinue,
              icon: AppIcons.guided,
              onPressed: () async {
                await services.guide.resume();
                if (context.mounted) {
                  await context.push(AppRoutes.guided(session.ritual));
                }
              },
            ),
          const SizedBox(height: AppSpacing.sm),
          AppButton.secondary(
            key: const ValueKey('progress-manage'),
            label: l10n.progressStepsTitle,
            onPressed: () => context.push(AppRoutes.progressSteps),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton.neutral(
            key: const ValueKey('progress-reset'),
            label: l10n.progressReset,
            icon: AppIcons.reset,
            onPressed: () async {
              final bool ok = await showAppConfirmDialog(
                context,
                title: l10n.progressResetTitle,
                message: l10n.progressResetBody(
                  l10n.ritualName(session.ritual),
                ),
                confirmLabel: l10n.progressResetConfirm,
              );
              if (ok) await services.guide.delete(session.id);
            },
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: AppRadius.mdAll,
      ),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: p.goldText, size: AppSizes.iconMd),
                const SizedBox(width: AppSpacing.xs),
                Text(value.toString(), style: t.titleLarge),
              ],
            ),
            Text(label, style: t.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// The counted steps of the current ritual and their counts. Counter
/// progress is shown apart from step completion.
class _CounterSection extends StatelessWidget {
  const _CounterSection({required this.ritual, required this.content});

  final String ritual;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    final CounterController counters = AppScope.of(context).counters;
    final List<Widget> rows = [];
    for (final CounterType type in CounterType.values) {
      for (final GuideStep st in CounterSteps.stepsOf(content, ritual, type)) {
        final CounterRef ref = CounterRef(type, ritual: ritual, stepId: st.id);
        final CounterSession s = counters.session(ref);
        rows
          ..add(
            AppListCard(
              key: ValueKey('progress-counter-${st.id}'),
              leading: SvgIconBadge(
                type == CounterType.tawaf ? 'tawaf_counter' : 'sai_counter',
              ),
              title: st.title.pick(locale) ?? st.id,
              badge: CounterStatusPill.of(s),
              onTap: () => context.push(CounterSteps.routeFor(ref)),
            ),
          )
          ..add(const ListGap());
      }
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.progressCountersTitle),
        ...rows,
      ],
    );
  }
}

class _OtherSessionCard extends StatelessWidget {
  const _OtherSessionCard({required this.session, required this.content});

  final GuideSession session;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppServices services = AppScope.of(context);
    final RitualProgress rp = RitualProgress.of(content, session);
    return AppListCard(
      key: ValueKey('progress-open-${session.ritual}'),
      leading: SvgIconBadge(session.ritual == 'umrah' ? 'umrah' : 'hajj'),
      title: l10n.ritualName(session.ritual),
      subtitle: l10n.percentValue(rp.percent),
      description: l10n.guidedProgress(rp.completed, rp.total),
      onTap: () async {
        await GuideActions.start(services, session.ritual, session.stepId);
        if (context.mounted) {
          await context.push(AppRoutes.guided(session.ritual));
        }
      },
    );
  }
}

class _LearningCard extends StatelessWidget {
  const _LearningCard({required this.ritual, required this.content});

  final String ritual;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    final GuideSessionController guide = AppScope.of(context).guide;
    final LearningProgress lp = LearningProgress.of(
      content,
      ritual,
      guide.lessons(ritual),
    );
    final LearningPosition? last = guide.learning?.ritual == ritual
        ? guide.learning
        : null;
    final GuideStep? lastStep = last == null
        ? null
        : content.step(last.stepId)?.$2;
    final String? target =
        last?.stepId ?? content.stepsOf(ritual).firstOrNull?.id;
    return AppListCard(
      key: ValueKey('progress-learning-$ritual'),
      leading: const SvgIconBadge('guide'),
      title: l10n.ritualName(ritual),
      subtitle: l10n.progressLearningCounts(lp.studied, lp.total, lp.viewed),
      description: lastStep == null
          ? null
          : l10n.progressLastStudied(
              lastStep.title.pick(locale) ?? lastStep.id,
            ),
      onTap: target == null ? null : () => context.push(AppRoutes.step(target)),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.session, required this.content});

  final GuideSession session;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final GuideSessionController guide = AppScope.of(context).guide;
    final RitualProgress rp = RitualProgress.of(content, session);
    final int counted = session.counters.values.where((c) => c > 0).length;
    return AppListCard(
      key: ValueKey('progress-history-${session.id}'),
      leading: SvgIconBadge(session.ritual == 'umrah' ? 'umrah' : 'hajj'),
      title: l10n.ritualName(session.ritual),
      subtitle: l10n.progressFinishedOn(
        progressDate(session.finishedAt ?? session.updatedAt),
      ),
      description: [
        l10n.guidedProgress(rp.completed, rp.total),
        if (counted > 0) l10n.progressCountersKept(counted),
      ].join(' · '),
      showChevron: false,
      trailing: IconButton(
        key: ValueKey('progress-delete-${session.id}'),
        tooltip: l10n.progressDelete,
        icon: const Icon(Icons.delete_outline_rounded),
        onPressed: () async {
          final bool ok = await showAppConfirmDialog(
            context,
            title: l10n.progressDeleteTitle,
            message: l10n.progressDeleteBody(l10n.ritualName(session.ritual)),
            confirmLabel: l10n.progressDelete,
          );
          if (ok) await guide.delete(session.id);
        },
      ),
    );
  }
}
