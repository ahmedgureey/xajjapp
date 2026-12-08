import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';
import 'arabic_text.dart';
import 'review_status_label.dart';

/// "Daliilka" card: Arabic text of the evidence, its translation and the
/// source reference, on a warm parchment background.
///
/// The text always comes from the content pipeline. Never type a verse or
/// hadith into a widget (REQUIREMENTS §7.1).
class EvidenceCard extends StatelessWidget {
  const EvidenceCard({
    super.key,
    required this.arabic,
    required this.translation,
    required this.source,
    required this.approved,
    this.title,
  });

  final String arabic;
  final String translation;

  /// e.g. "(Saxiix Muslim: 1297)" — formatted by the reference model.
  final String source;
  final bool approved;

  /// Defaults to "Daliilka" / "Evidence".
  final String? title;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: p.evidenceBackground,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: p.evidenceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(AppIcons.evidence, color: p.goldText, size: AppSizes.iconMd),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  title ?? context.l10n.evidenceTitle,
                  style: t.titleSmall,
                ),
              ),
            ],
          ),
          if (!approved) ...[
            const SizedBox(height: AppSpacing.xs),
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: ReviewStatusLabel(),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          ArabicText(arabic, size: 26),
          const SizedBox(height: AppSpacing.xs),
          Text(translation, textAlign: TextAlign.center, style: t.bodyLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(source, textAlign: TextAlign.center, style: t.bodySmall),
        ],
      ),
    );
  }
}
