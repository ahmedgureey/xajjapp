import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// Pending layout of a guide overview, used while the guide may not be
/// shown (production before approval).
class GuidePendingBody extends StatelessWidget {
  const GuidePendingBody({super.key});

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

/// Meaning, intention and the timeline of numbered steps grouped by
/// section (day or place), shared by the Umrah and Hajj overviews.
class GuideTimelineBody extends StatelessWidget {
  const GuideTimelineBody({
    super.key,
    required this.guide,
    required this.steps,
    required this.content,
    required this.timelineTitle,
  });

  final Guide guide;
  final List<GuideStep> steps;
  final ContentSnapshot content;
  final String timelineTitle;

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
        SectionHeader(title: timelineTitle),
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

/// Section heading in the timeline: "Maalinta Carafo — 9ka Dul-Xijjah".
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
