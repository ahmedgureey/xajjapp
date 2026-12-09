import 'package:flutter/material.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/guide_session_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../ritual_progress.dart';

/// S22b: mark and unmark the steps of the current session by hand, and
/// leave out optional or conditional steps (Phase 14). Only steps the
/// content marks as optional or conditional can be left out.
class ProgressStepsScreen extends StatelessWidget {
  const ProgressStepsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final GuideSessionController guide = AppScope.of(context).guide;
    return ContentBuilder(
      loading: AppScrollPage(
        screenId: 'S22b',
        title: l10n.progressStepsTitle,
        children: const [SizedBox(height: AppSpacing.xxl)],
      ),
      builder: (context, content) => ListenableBuilder(
        listenable: guide,
        builder: (context, _) {
          final GuideSession? s = guide.session;
          if (s == null) {
            return AppScrollPage(
              screenId: 'S22b',
              title: l10n.progressStepsTitle,
              children: [
                InfoNote(
                  key: const ValueKey('progress-empty'),
                  text: l10n.progressEmpty,
                ),
              ],
            );
          }
          return _StepList(session: s, content: content);
        },
      ),
    );
  }
}

class _StepList extends StatelessWidget {
  const _StepList({required this.session, required this.content});

  final GuideSession session;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final AppPalette p = context.palette;
    final String locale = Localizations.localeOf(context).languageCode;
    final RitualProgress rp = RitualProgress.of(content, session);
    final Guide? g = content.guide(session.ritual);
    final List<Widget> rows = [];
    String? lastSection;
    for (final StepProgress sp in rp.steps) {
      if (sp.step.sectionId != lastSection) {
        lastSection = sp.step.sectionId;
        final String? label = g?.section(sp.step.sectionId)?.title.pick(locale);
        if (label != null) {
          rows.add(
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: AppSpacing.md,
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
      rows.add(_StepRow(sp: sp, current: sp.step.id == session.stepId));
    }
    return AppScrollPage(
      screenId: 'S22b',
      title: l10n.progressStepsTitle,
      overline: l10n.ritualName(session.ritual),
      children: [
        Text(l10n.progressStepsIntro, style: t.bodyLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.progressStepsLine(rp.completed, rp.total),
          key: const ValueKey('progress-counts'),
          style: t.titleMedium,
        ),
        ...rows,
        const SizedBox(height: AppSpacing.md),
        InfoNote(text: l10n.progressNoValidity),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.sp, required this.current});

  final StepProgress sp;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final String locale = Localizations.localeOf(context).languageCode;
    final GuideSessionController guide = AppScope.of(context).guide;
    final String id = sp.step.id;
    final String? need = switch (sp.need) {
      StepNeed.optional => l10n.progressNeedOptional,
      StepNeed.conditional => l10n.progressNeedConditional,
      _ => null,
    };
    final String? state = sp.excluded
        ? l10n.progressExcluded
        : sp.done
        ? l10n.stepDone
        : null;
    final String subtitle = [
      ?state,
      ?need,
      if (current) l10n.progressCurrentMarker,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Material(
        color: sp.excluded ? p.surfaceMuted : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: current ? p.primary : p.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CheckboxListTile(
              key: ValueKey('progress-step-$id'),
              controlAffinity: ListTileControlAffinity.leading,
              value: sp.done,
              onChanged: sp.excluded ? null : (_) => guide.toggleCompleted(id),
              title: Text(sp.step.title.pick(locale) ?? id),
              subtitle: subtitle.isEmpty ? null : Text(subtitle),
            ),
            if (sp.canExclude)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: AppSpacing.xs,
                    bottom: AppSpacing.xs,
                  ),
                  child: TextButton(
                    key: ValueKey('progress-exclude-$id'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(AppSizes.minTouchTarget, 48),
                    ),
                    onPressed: () => guide.toggleExcluded(id),
                    child: Text(
                      sp.excluded ? l10n.progressInclude : l10n.progressExclude,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
