import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/guide_session_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S13a Guided Mode hub (Phase 12): the open guide (continue, resume or
/// reset) and the four rituals to choose from. Choosing one opens its
/// review screen before anything starts.
class GuidedModeScreen extends StatelessWidget {
  const GuidedModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final GuideSessionController guide = AppScope.of(context).guide;
    return ContentBuilder(
      builder: (context, content) => ListenableBuilder(
        listenable: guide,
        builder: (context, _) {
          final GuideSession? s = guide.session;
          return AppScrollPage(
            screenId: 'S13a',
            title: l10n.screenGuidedMode,
            children: [
              Text(
                l10n.guidedModeIntro,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              InfoNote(
                key: const ValueKey('guided-marking-note'),
                text: l10n.guidedMarkingNote,
              ),
              if (s != null) ...[
                SectionHeader(title: l10n.guidedActiveTitle),
                GuideSessionCard(session: s, content: content),
              ],
              SectionHeader(title: l10n.guidedChooseRitual),
              for (final String r in GuidedRituals.all) ...[
                AppListCard(
                  key: ValueKey('guided-$r'),
                  leading: SvgIconBadge(r == 'umrah' ? 'umrah' : 'hajj'),
                  title: l10n.ritualName(r),
                  // As in the reference "Noocyada Xajka": Arabic name and
                  // what the type means, then the number of steps.
                  subtitle: r.startsWith('hajj_')
                      ? l10n.hajjTypeArabic(r.substring(5))
                      : null,
                  description: content.stepsOf(r).isEmpty
                      ? l10n.guidedNoContent
                      : r.startsWith('hajj_')
                      ? l10n.guidedTypeSummary(
                          l10n.hajjTypeShort(r.substring(5)),
                          content.stepsOf(r).length,
                        )
                      : l10n.guidedStepCount(content.stepsOf(r).length),
                  onTap: () => context.push(AppRoutes.guidedReview(r)),
                ),
                const ListGap(),
              ],
              const SizedBox(height: AppSpacing.sm),
              AppListCard(
                key: const ValueKey('guided-to-learning'),
                leading: const SvgIconBadge('guide'),
                title: l10n.modeLearning,
                description: l10n.modeLearningHint,
                onTap: () => context.push(AppRoutes.guides),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The open guide: ritual, status, progress, current step, and continue /
/// resume / reset. Used on the hub and on Home.
class GuideSessionCard extends StatelessWidget {
  const GuideSessionCard({
    super.key,
    required this.session,
    required this.content,
  });

  final GuideSession session;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final AppPalette p = context.palette;
    final String locale = Localizations.localeOf(context).languageCode;
    final GuideSessionController guide = AppScope.of(context).guide;
    final List<GuideStep> steps = content.stepsOf(session.ritual);
    final int done = steps
        .where((x) => session.completed.contains(x.id))
        .length;
    final GuideStep? current = steps
        .where((x) => x.id == session.stepId)
        .firstOrNull;
    final String? status = switch (session.status) {
      GuideStatus.active => null,
      GuideStatus.paused => l10n.guidedPausedNote,
      GuideStatus.completed => l10n.guidedFinishedNote,
    };
    return AppSurface(
      key: const ValueKey('guided-active'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.ritualName(session.ritual), style: t.titleLarge),
          if (status != null)
            Text(
              status,
              key: const ValueKey('guided-status'),
              style: t.labelLarge!.copyWith(color: p.goldText),
            ),
          if (current != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(current.title.pick(locale) ?? current.id, style: t.bodyLarge),
          ],
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: AppRadius.pillAll,
            child: LinearProgressIndicator(
              value: steps.isEmpty ? 0 : done / steps.length,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.guidedProgress(done, steps.length),
            key: const ValueKey('guided-progress-text'),
            style: t.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            key: const ValueKey('guided-continue'),
            label: session.status == GuideStatus.paused
                ? l10n.guidedResume
                : l10n.guidedContinue,
            onPressed: () async {
              await guide.resume();
              if (context.mounted) {
                await context.push(AppRoutes.guided(session.ritual));
              }
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton.secondary(
            key: const ValueKey('guided-reset'),
            label: l10n.guidedReset,
            onPressed: () => confirmGuideReset(context, session.ritual),
          ),
        ],
      ),
    );
  }
}

/// Asks before deleting the open guide; returns true if it was reset.
Future<bool> confirmGuideReset(BuildContext context, String ritual) async {
  final AppLocalizations l10n = context.l10n;
  final bool ok = await showAppConfirmDialog(
    context,
    title: l10n.guidedResetTitle,
    message: l10n.guidedResetBody(l10n.ritualName(ritual)),
    confirmLabel: l10n.guidedResetConfirm,
  );
  if (ok && context.mounted) await AppScope.of(context).guide.reset();
  return ok;
}
