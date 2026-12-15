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
    final List<String> warnings = [
      for (final LocalizedText x in g.warnings) ?x.pick(locale),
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
          Text(summary, style: t.titleMedium),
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
        for (final (String kind, String text) d in _details(g, locale)) ...[
          SectionHeader(
            key: ValueKey('topic-detail-${d.$1}'),
            title: l10n.guidanceDetail(d.$1),
          ),
          Text(d.$2, style: t.bodyLarge),
        ],
        if (warnings.isNotEmpty) ...[
          SectionHeader(title: l10n.sectionWarnings),
          for (final String w in warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(AppIcons.warning, color: p.error, size: AppSizes.iconMd),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: Text(w, style: t.bodyLarge)),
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
          for (final GuideStep s in steps) ...[
            AppListCard(
              key: ValueKey('topic-step-${s.id}'),
              title: s.title.pick(locale) ?? s.id,
              subtitle: l10n.ritualName(_ritualOf(s.id)),
              onTap: () => context.push(AppRoutes.step(s.id)),
            ),
            const ListGap(),
          ],
        ],
      ],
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
