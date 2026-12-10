import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/content/content_types.dart';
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
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [PendingNotice.content()],
    );
  }
}

/// Meaning, intention and the timeline of numbered steps grouped by
/// section (day or place), shared by the Umrah and Hajj overviews.
///
/// Timeline design (owner's reference): a rail with numbered circles on
/// the start side, one card per step with its ruling badge from
/// `rulings.json`; pillars are gold. Text that only repeats is left out:
/// a section heading whose only step already carries its name shows just
/// the day.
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

  /// Badge order: what matters most first. Other categories (mubah,
  /// makruh, haram) describe a prohibition or a choice, not the step
  /// itself, so they get no badge.
  static const List<RulingCategory> _badgeOrder = [
    RulingCategory.rukn,
    RulingCategory.wajib,
    RulingCategory.shart,
    RulingCategory.sunnah,
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final String? intro = guide.intro.pick(locale);
    final String? intention = guide.intention.pick(locale);

    String classLabel(RulingCategory c) =>
        content.bundle.classifications
            .where((i) => i.id == c.wire)
            .firstOrNull
            ?.label
            .pick(locale) ??
        c.wire;

    final List<Widget> timeline = [];
    for (final GuideSection section in guide.sections) {
      final List<GuideStep> own = [
        for (final GuideStep s in steps)
          if (s.sectionId == section.id) s,
      ];
      if (own.isEmpty) continue;
      final String? sectionTitle = section.title.pick(locale);
      final String? onlyTitle = own.length == 1
          ? own.first.title.pick(locale)
          : null;
      final bool repeats =
          sectionTitle != null &&
          onlyTitle != null &&
          (_norm(onlyTitle).contains(_norm(sectionTitle)) ||
              _norm(sectionTitle).contains(_norm(onlyTitle)));
      timeline.add(
        TimelineSectionLabel(
          key: ValueKey('section-${section.id}'),
          title: repeats ? null : (sectionTitle ?? section.id),
          day: section.day.pick(locale),
          first: timeline.isEmpty,
        ),
      );
      for (final GuideStep s in own) {
        final StepRuling? ruling = content.rulingForStep(s.id);
        final Set<RulingCategory> cats = {
          for (final RulingPosition pos in ruling?.positions ?? const [])
            ?pos.category,
        };
        final List<RulingCategory> shown = [
          for (final RulingCategory c in _badgeOrder)
            if (cats.contains(c)) c,
        ];
        timeline.add(
          TimelineStepTile(
            key: ValueKey('step-${s.id}'),
            number: steps.indexOf(s) + 1,
            title: s.title.pick(locale) ?? s.id,
            badge: shown.isEmpty ? null : shown.map(classLabel).join(' / '),
            highlight: cats.contains(RulingCategory.rukn),
            last: identical(s, steps.last),
            onTap: () => context.push(AppRoutes.step(s.id)),
          ),
        );
      }
    }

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
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Text(
            l10n.stepCount(steps.length),
            style: t.bodyMedium!.copyWith(color: context.palette.textSecondary),
          ),
        ),
        ...timeline,
      ],
    );
  }

  static String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[\s\-‑]+'), ' ').trim();
}
