import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import 'guide_links.dart';

/// S08 One Hajj type: meaning, intention and its own timeline of steps,
/// read from `assets/data/hajj_<type>.json`.
///
/// When the guide may not be shown (production before approval), the
/// screen keeps the pending layout and lists no steps.
class HajjOverviewScreen extends StatelessWidget {
  const HajjOverviewScreen({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S08',
      title: l10n.hajjTypeTitle(type),
      overline: l10n.hajjTypeArabic(type),
      children: [
        ContentBuilder(
          builder: (context, content) {
            final Guide? guide = content.guide('hajj_$type');
            final List<GuideStep> steps = content.stepsOf('hajj_$type');
            if (guide == null || steps.isEmpty) return const _Pending();
            return _GuideBody(guide: guide, steps: steps, content: content);
          },
        ),
        const SizedBox(height: AppSpacing.md),
        AppListCard(
          key: const ValueKey('link-compare'),
          leading: const SvgIconBadge('hajj'),
          title: l10n.hajjCompareTitle,
          subtitle: l10n.hajjCompareHint,
          onTap: () => context.push(AppRoutes.hajjCompare),
        ),
        const GuideMoreLinks(ritual: 'hajj'),
      ],
    );
  }
}

class _Pending extends StatelessWidget {
  const _Pending();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PendingNotice.content(),
        SectionHeader(title: l10n.sectionOverview),
        const PendingSection(),
        SectionHeader(title: l10n.sectionSteps),
        const PendingSection(),
      ],
    );
  }
}

class _GuideBody extends StatelessWidget {
  const _GuideBody({
    required this.guide,
    required this.steps,
    required this.content,
  });

  final Guide guide;
  final List<GuideStep> steps;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final String? intro = guide.intro.pick(locale);
    final String? intention = guide.intention.pick(locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (content.needsLabel(guide.review)) const DraftContentNotice(),
        if (intro != null) ...[
          SectionHeader(title: l10n.sectionMeaning),
          Text(intro, key: const ValueKey('guide-intro'), style: t.bodyLarge),
        ],
        if (intention != null) ...[
          SectionHeader(title: l10n.sectionIntention),
          Text(intention, style: t.bodyLarge),
        ],
        SectionHeader(title: l10n.sectionTimeline),
        Text(
          l10n.stepCount(steps.length),
          style: t.bodyMedium!.copyWith(color: context.palette.textSecondary),
        ),
        for (final GuideSection section in guide.sections)
          if (steps.any((s) => s.sectionId == section.id)) ...[
            _SectionLabel(section: section, locale: locale),
            for (final GuideStep s in steps)
              if (s.sectionId == section.id) ...[
                StepTile(
                  key: ValueKey('step-${s.id}'),
                  number: steps.indexOf(s) + 1,
                  title: s.title.pick(locale) ?? s.id,
                  onTap: () => context.push(AppRoutes.step(s.id)),
                ),
                const ListGap(),
              ],
          ],
      ],
    );
  }
}

/// Day heading in the timeline: "Maalinta Carafo — 9ka Dul-Xijjah".
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.section, required this.locale});

  final GuideSection section;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String? day = section.day.pick(locale);
    return Padding(
      key: ValueKey('section-${section.id}'),
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.md,
        bottom: AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(section.title.pick(locale) ?? section.id, style: t.titleSmall),
          if (day != null)
            Text(day, style: t.labelMedium!.copyWith(color: p.goldText)),
        ],
      ),
    );
  }
}
