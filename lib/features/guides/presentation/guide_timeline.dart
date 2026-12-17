import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/content/content_types.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import 'step_repeats.dart';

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
    this.gold = false,
  });

  /// Gold intro card (Umrah, like its home tile) instead of green (Hajj).
  final bool gold;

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
      final bool repeats = StepRepeats.titleRepeats(sectionTitle, onlyTitle);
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
        if (intro != null || intention != null)
          _GuideIntroCard(intro: intro, intention: intention, gold: gold),
        _TimelineHeader(
          title: timelineTitle,
          count: l10n.stepCount(steps.length),
        ),
        ...timeline,
      ],
    );
  }
}

/// Meaning and intention in one card: the meaning with the Kaaba mark,
/// then the intention set off below a divider with its own icon, so the
/// two read as one short introduction instead of two loose paragraphs.
class _GuideIntroCard extends StatelessWidget {
  const _GuideIntroCard({
    required this.intro,
    required this.intention,
    required this.gold,
  });

  final String? intro;
  final String? intention;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final AppLocalizations l10n = context.l10n;
    final Color bg = gold ? p.goldContainer : p.primaryContainer;
    final Color fg = gold ? p.onGoldContainer : p.onPrimaryContainer;
    final Color accent = gold ? p.goldText : p.primaryText;

    Widget label(String text) => Text(
      text.toUpperCase(),
      style: t.labelMedium!.copyWith(color: accent, letterSpacing: 0.6),
    );

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: AppSurface(
        key: const ValueKey('guide-intro-card'),
        color: bg,
        borderColor: accent.withValues(alpha: 0.25),
        radius: AppRadius.xlAll,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (intro != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.surface,
                    ),
                    child: KaabaIcon(size: AppSizes.iconLg, bandColor: p.gold),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: label(l10n.sectionMeaning),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          intro!,
                          key: const ValueKey('guide-intro'),
                          style: t.bodyLarge!.copyWith(color: fg),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            if (intro != null && intention != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: accent.withValues(alpha: 0.2),
                ),
              ),
            if (intention != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 48,
                    child: Icon(
                      Icons.favorite_rounded,
                      size: AppSizes.iconMd,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: label(l10n.sectionIntention),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          intention!,
                          key: const ValueKey('guide-intention'),
                          style: t.bodyLarge!.copyWith(color: fg),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Timeline heading with the step count as a pill at its end.
class _TimelineHeader extends StatelessWidget {
  const _TimelineHeader({required this.title, required this.count});

  final String title;
  final String count;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.xl,
        bottom: AppSpacing.sm,
      ),
      // Wrap, not Row: with large text the count moves under the title
      // instead of overflowing.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          Semantics(header: true, child: Text(title, style: t.titleLarge)),
          DecoratedBox(
            decoration: BoxDecoration(
              color: p.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              child: Text(
                count,
                key: const ValueKey('guide-step-count'),
                style: t.labelMedium!.copyWith(color: p.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
