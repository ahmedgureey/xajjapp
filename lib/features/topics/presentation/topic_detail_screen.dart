import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/content/content_types.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../../guides/presentation/mistake_card.dart';

/// S24b Guidance topic (men, women, ihram prohibitions, special
/// circumstances, fidya): title, illustration, practical guidance,
/// classification per school, labelled details (who, exceptions,
/// consequence, deliberate / forgetful / ignorance / necessity,
/// differences), warnings, related mistakes, expandable evidence and
/// related steps. Bookmarking is "coming soon"; the topic's bookmark key
/// is already stable.
class TopicDetailScreen extends StatelessWidget {
  const TopicDetailScreen({super.key, required this.topicId});

  final String topicId;

  @override
  Widget build(BuildContext context) {
    return ContentBuilder(
      builder: (context, content) {
        final GuidanceTopic? topic = content.topic(topicId);
        if (topic == null) {
          return AppScrollPage(
            screenId: 'S24b',
            title: context.l10n.screenTopic(topicId),
            children: [
              InfoNote(
                key: const ValueKey('topic-unavailable'),
                text: context.l10n.topicUnavailable,
              ),
            ],
          );
        }
        return _TopicPage(topic: topic, content: content);
      },
    );
  }
}

class _TopicPage extends StatelessWidget {
  const _TopicPage({required this.topic, required this.content});

  final GuidanceTopic topic;
  final ContentSnapshot content;

  static String _ritualOf(String stepId) => switch (stepId.split('_').first) {
    'umrah' => 'umrah',
    final String type => 'hajj_$type',
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final GuidanceTopic g = topic;
    final String title = g.title.pick(locale) ?? g.id;
    final String? summary = g.summary.pick(locale);
    final List<String> points = [
      for (final LocalizedText x in g.points) ?x.pick(locale),
    ];
    final List<GuidanceTopic> merged = content.topicsMergedInto(g.id);
    // A set: the same warning is not shown twice.
    final Set<String> warnings = {
      for (final GuidanceTopic m in [g, ...merged])
        for (final LocalizedText x in m.warnings) ?x.pick(locale),
    };
    // The compensation is not part of the prohibition's own summary, so it
    // keeps a card. The other merged summaries only repeat this page.
    final List<GuidanceTopic> mergedRulings = [
      for (final GuidanceTopic m in merged)
        if (m.section == GuidanceSection.fidya) m,
    ];
    final List<Illustration> illustrations = [
      for (final String id in g.illustrationIds) ?content.illustration(id),
    ];
    final List<Evidence> evidence = [
      for (final String id in g.evidenceIds) ?content.evidence(id),
    ];
    final List<Mistake> mistakes = [
      for (final String id in g.mistakeIds)
        if (content.bundle.mistakes[id] case final Mistake m
            when content.isVisible(m.id, m.review))
          m,
    ];
    final List<GuideStep> steps = [
      for (final String id in g.relatedStepIds)
        if (content.bundle.steps[id] case final GuideStep s
            when content.isVisible(s.id, s.review))
          s,
    ];

    return AppScrollPage(
      screenId: 'S24b',
      title: title,
      actions: [
        BookmarkButton(
          key: const ValueKey('topic-bookmark'),
          bookmarkKey: g.bookmarkKey,
        ),
      ],
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (content.needsLabel(g.review)) const ReviewStatusLabel(),
            _Tag(
              key: const ValueKey('topic-tag'),
              text: g.askScholar ? l10n.tagAskScholar : l10n.tagGeneralGuidance,
              color: g.askScholar ? p.error : p.goldText,
            ),
            if (g.audience == Audience.men) _Tag(text: l10n.audienceMen),
            if (g.audience == Audience.women) _Tag(text: l10n.audienceWomen),
          ],
        ),
        if (summary != null) ...[
          const SizedBox(height: AppSpacing.sm),
          // The summary stands out as the one-line answer.
          AppSurface(
            key: const ValueKey('topic-summary'),
            color: p.primaryContainer,
            borderColor: p.primaryContainer,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              summary,
              style: t.titleMedium!.copyWith(color: p.onPrimaryContainer),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        if (illustrations.isEmpty)
          Directionality(
            textDirection: TextDirection.ltr,
            child: IllustrationContainer(
              key: const ValueKey('topic-illustration-pending'),
              semanticLabel: l10n.illustrationPlaceholderLabel(title),
              approved: false,
              placeholderText: l10n.illustrationPending,
              aspectRatio: 16 / 9,
            ),
          )
        else ...[
          IllustrationView(
            illustration: illustrations.first,
            content: content,
            title: title,
          ),
          if (illustrations.length > 1) ...[
            const SizedBox(height: AppSpacing.sm),
            IllustrationGrid(
              illustrations: illustrations.sublist(1),
              content: content,
            ),
          ],
        ],
        if (points.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          InstructionCard(
            key: const ValueKey('topic-points'),
            title: l10n.sectionPracticalGuidance,
            items: points,
          ),
        ],
        // No per-school ruling ("Xukunka") section: owner request.
        // The owner asked for no "scholarly differences" section anywhere.
        if (_details(g, locale) case final List<(String, String)> details
            when details.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          for (final (String kind, String text) d in details) ...[
            _DetailCard(
              key: ValueKey('topic-detail-${d.$1}'),
              kind: d.$1,
              title: l10n.guidanceDetail(d.$1),
              text: d.$2,
            ),
            const ListGap(),
          ],
        ],
        for (final GuidanceTopic m in mergedRulings)
          if (m.summary.pick(locale) case final String text) ...[
            _DetailCard(
              key: ValueKey('topic-merged-${m.id}'),
              kind: 'consequence',
              title: m.title.pick(locale) ?? m.id,
              text: text,
            ),
            const ListGap(),
          ],
        if (warnings.isNotEmpty) ...[
          SectionHeader(title: l10n.sectionWarnings),
          AppSurface(
            color: p.errorContainer,
            borderColor: p.error.withValues(alpha: 0.3),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (int i, String w) in warnings.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          AppIcons.warning,
                          color: p.error,
                          size: AppSizes.iconMd,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text(w, style: t.bodyLarge)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (g.askScholar) ...[
          const SizedBox(height: AppSpacing.sm),
          InfoNote(
            key: const ValueKey('topic-ask-scholar'),
            text: l10n.askScholarNote,
          ),
        ],
        if (mistakes.isNotEmpty) ...[
          SectionHeader(title: l10n.commonMistakes),
          for (final Mistake m in mistakes) ...[
            MistakeCard(mistake: m, content: content),
            const ListGap(),
          ],
        ],
        if (evidence.isNotEmpty) ...[
          SectionHeader(title: l10n.evidenceTitle),
          EvidenceExpansion(
            key: const ValueKey('topic-evidence'),
            evidence: evidence,
            content: content,
          ),
        ],
        if (steps.isNotEmpty) ...[
          SectionHeader(title: l10n.relatedStepsTitle),
          LinkGroup(
            items: [
              for (final GuideStep s in steps)
                LinkGroupItem(
                  key: ValueKey('topic-step-${s.id}'),
                  icon: Icons.format_list_numbered_rounded,
                  title: s.title.pick(locale) ?? s.id,
                  subtitle: l10n.ritualName(_ritualOf(s.id)),
                  onTap: () => context.push(AppRoutes.step(s.id)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// One detail of a topic (who it applies to, exceptions, …) as a card:
/// an icon for its kind, the heading, then the text.
class _DetailCard extends StatelessWidget {
  const _DetailCard({
    super.key,
    required this.kind,
    required this.title,
    required this.text,
  });

  final String kind;
  final String title;
  final String text;

  static IconData _icon(String kind) => switch (kind) {
    'applies_to' => Icons.people_outline_rounded,
    'conditions' => Icons.rule_rounded,
    'exceptions' => Icons.do_not_disturb_on_outlined,
    'consequence' => Icons.balance_rounded,
    'deliberate' => Icons.report_gmailerrorred_rounded,
    'forgetful' ||
    'ignorance' ||
    'forgetful_ignorance' => Icons.help_outline_rounded,
    'necessity' => Icons.medical_services_outlined,
    _ => Icons.info_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.primaryContainer,
                ),
                child: Icon(
                  _icon(kind),
                  size: AppSizes.iconSm,
                  color: p.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: t.titleMedium),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(text, style: t.bodyLarge),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({super.key, required this.text, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? context.palette.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        borderRadius: AppRadius.smAll,
        border: Border.all(color: c),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall!.copyWith(color: c),
      ),
    );
  }
}

/// The labelled details to show, in order. When "if forgotten" and "if out
/// of ignorance" say exactly the same thing, they are shown once under one
/// label (owner request: no sentence repeated on a page).
List<(String, String)> _details(GuidanceTopic g, String locale) {
  final List<(String, String)> out = [];
  for (final GuidanceDetail d in g.details) {
    if (d.kind == 'differences') continue;
    final String? text = d.text.pick(locale);
    if (text == null) continue;
    if (d.kind == 'ignorance' &&
        out.isNotEmpty &&
        out.last.$1 == 'forgetful' &&
        out.last.$2 == text) {
      out.last = ('forgetful_ignorance', text);
      continue;
    }
    out.add((d.kind, text));
  }
  return out;
}
