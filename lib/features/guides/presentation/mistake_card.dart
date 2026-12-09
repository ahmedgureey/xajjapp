import 'package:flutter/material.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// A common mistake (Phase 10): the incorrect practice, the correct
/// practice, why, the rites it applies to, its illustration and its
/// evidence (expandable), with the draft label while not approved.
class MistakeCard extends StatelessWidget {
  const MistakeCard({super.key, required this.mistake, required this.content});

  final Mistake mistake;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final Mistake m = mistake;
    final String? explanation = m.explanation.pick(locale);
    final List<Illustration> illustrations = [
      for (final String id in m.illustrationIds) ?content.illustration(id),
    ];
    final List<Evidence> evidence = [
      for (final String id in m.evidenceIds) ?content.evidence(id),
    ];
    Widget line(IconData icon, Color color, String label, String? text) =>
        text == null
        ? const SizedBox.shrink()
        : Semantics(
            label: label,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color, size: AppSizes.iconMd),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: Text(text, style: t.bodyLarge)),
              ],
            ),
          );
    final String rites = m.rites.map((r) => l10n.riteName(r)).join(' · ');

    return AppSurface(
      key: ValueKey('mistake-${m.id}'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (content.needsLabel(m.review)) ...[
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: ReviewStatusLabel(),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          line(AppIcons.wrong, p.error, l10n.wrongWay, m.mistake.pick(locale)),
          const SizedBox(height: AppSpacing.xs),
          line(
            AppIcons.correct,
            p.success,
            l10n.correctWay,
            m.correct.pick(locale),
          ),
          if (explanation != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.mistakeWhy, style: t.titleSmall),
            Text(explanation, style: t.bodyMedium),
          ],
          if (rites.isNotEmpty || m.audience != Audience.all) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              [
                if (rites.isNotEmpty) l10n.mistakeAppliesTo(rites),
                if (m.audience == Audience.men) l10n.audienceMen,
                if (m.audience == Audience.women) l10n.audienceWomen,
              ].join(' · '),
              style: t.bodySmall!.copyWith(color: p.goldText),
            ),
          ],
          if (illustrations.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            IllustrationGrid(illustrations: illustrations, content: content),
          ],
          if (evidence.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            EvidenceExpansion(evidence: evidence, content: content),
          ],
        ],
      ),
    );
  }
}

/// Collapsed "Evidence (n)" that opens the evidence cards.
class EvidenceExpansion extends StatelessWidget {
  const EvidenceExpansion({
    super.key,
    required this.evidence,
    required this.content,
  });

  final List<Evidence> evidence;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
        leading: Icon(AppIcons.evidence, color: context.palette.goldText),
        title: Text(context.l10n.topicEvidenceHeader(evidence.length)),
        children: [
          for (int i = 0; i < evidence.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            EvidenceView(evidence: evidence[i], content: content),
          ],
        ],
      ),
    );
  }
}
