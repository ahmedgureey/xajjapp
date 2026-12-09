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
import '../../progress/guide_actions.dart';

/// S13b Review before starting (Phase 12): the chosen ritual's own step
/// sequence, read from its guide file and grouped by its sections (days),
/// then "Start guide". Layout follows the reference "Tallaabooyinka Xajka"
/// screen: progress header, numbered rows, a check on marked steps.
///
/// Replacing an open guide of another ritual needs confirmation. A row
/// opens the step: in the guide when this ritual's guide is open,
/// otherwise in Learning Mode (reading only).
class GuidedReviewScreen extends StatelessWidget {
  const GuidedReviewScreen({super.key, required this.ritual});

  final String ritual;

  @override
  Widget build(BuildContext context) {
    final GuideSessionController guide = AppScope.of(context).guide;
    return ContentBuilder(
      builder: (context, content) => ListenableBuilder(
        listenable: guide,
        builder: (context, _) => _build(context, content, guide),
      ),
    );
  }

  Widget _build(
    BuildContext context,
    ContentSnapshot content,
    GuideSessionController guide,
  ) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final AppPalette p = context.palette;
    final String locale = Localizations.localeOf(context).languageCode;
    final List<GuideStep> steps = content.stepsOf(ritual);
    final Guide? g = content.guide(ritual);
    final bool sameOpen = guide.isOpenGuideFor(ritual);
    final Set<String> marked = sameOpen
        ? guide.session!.completed
        : const <String>{};
    final int done = steps.where((s) => marked.contains(s.id)).length;

    Future<void> start() async {
      final AppServices services = AppScope.of(context);
      final GuideSession? open = guide.session;
      if (sameOpen) {
        await guide.resume();
      } else {
        if (guide.hasOpenGuide && open!.ritual != ritual) {
          final bool ok = await showAppConfirmDialog(
            context,
            title: l10n.guidedChangeTitle,
            message: l10n.guidedChangeBody(
              l10n.ritualName(open.ritual),
              l10n.ritualName(ritual),
            ),
            confirmLabel: l10n.guidedChangeConfirm,
          );
          if (!ok) return;
        }
        await GuideActions.start(services, ritual, steps.first.id);
      }
      if (context.mounted) {
        context.pushReplacement(AppRoutes.guided(ritual));
      }
    }

    Future<void> openStep(GuideStep s) async {
      if (sameOpen) {
        await guide.goTo(s.id);
        await guide.resume();
        if (context.mounted) {
          context.pushReplacement(AppRoutes.guided(ritual));
        }
      } else {
        await context.push(AppRoutes.step(s.id));
      }
    }

    final List<Widget> rows = [];
    String? lastSection;
    for (int i = 0; i < steps.length; i++) {
      final GuideStep s = steps[i];
      if (s.sectionId != lastSection) {
        lastSection = s.sectionId;
        final String? label = g?.section(s.sectionId)?.title.pick(locale);
        if (label != null) {
          rows.add(
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.xs,
              ),
              child: Text(
                label,
                style: t.titleSmall!.copyWith(color: p.goldText),
              ),
            ),
          );
        }
      }
      rows
        ..add(
          StepTile(
            key: ValueKey('guided-review-${s.id}'),
            number: i + 1,
            title: s.title.pick(locale) ?? s.id,
            status: marked.contains(s.id)
                ? StepStatus.done
                : StepStatus.pending,
            onTap: () => openStep(s),
          ),
        )
        ..add(const ListGap());
    }

    return AppScrollPage(
      screenId: 'S13b',
      title: l10n.ritualName(ritual),
      overline: l10n.screenGuidedMode,
      bottomBar: steps.isEmpty
          ? null
          : _BottomButton(
              child: AppButton(
                key: const ValueKey('guided-start'),
                label: sameOpen ? l10n.guidedContinue : l10n.guidedStart,
                onPressed: start,
              ),
            ),
      children: [
        if (steps.isEmpty)
          InfoNote(
            key: const ValueKey('guided-no-content'),
            text: l10n.guidedNoContent,
          )
        else ...[
          if (sameOpen) ...[
            Text(
              l10n.progressLabel(
                done,
                steps.length,
                (done * 100 / steps.length).round(),
              ),
              key: const ValueKey('guided-review-progress'),
              style: t.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            ClipRRect(
              borderRadius: AppRadius.pillAll,
              child: LinearProgressIndicator(
                minHeight: 8,
                value: done / steps.length,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (content.needsLabel(g!.review)) ...[
            const DraftContentNotice(),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(l10n.guidedReviewIntro(l10n.ritualName(ritual))),
          SectionHeader(title: l10n.guidedStepCount(steps.length)),
          ...rows,
        ],
      ],
    );
  }
}

/// A fixed, padded area for the main action at the bottom of the screen.
class _BottomButton extends StatelessWidget {
  const _BottomButton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    elevation: 6,
    color: Theme.of(context).colorScheme.surface,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: child,
      ),
    ),
  );
}
