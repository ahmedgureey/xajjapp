import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// S23 Guidance for men and women: one section per group, pending review.
class AudienceGuidanceScreen extends StatelessWidget {
  const AudienceGuidanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S23',
      title: l10n.guidanceMenWomen,
      children: [
        const PendingNotice.content(),
        SectionHeader(title: l10n.audienceMen),
        const PendingSection(),
        SectionHeader(title: l10n.audienceWomen),
        const PendingSection(),
      ],
    );
  }
}

/// S24 Special circumstances (illness, menstruation, missed steps, …):
/// pending review.
class SpecialCircumstancesScreen extends StatelessWidget {
  const SpecialCircumstancesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScrollPage(
      screenId: 'S24',
      title: context.l10n.specialCircumstances,
      children: const [
        PendingNotice.content(),
        SizedBox(height: AppSpacing.md),
        PendingSection(),
      ],
    );
  }
}

/// S25 Common mistakes: the reference pairs "correct way" and "wrong way";
/// both stay empty until the content is reviewed.
class CommonMistakesScreen extends StatelessWidget {
  const CommonMistakesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    return AppScrollPage(
      screenId: 'S25',
      title: l10n.commonMistakes,
      children: [
        const PendingNotice.content(),
        SectionHeader(title: l10n.correctWay),
        PendingSection(icon: AppIcons.correct, text: l10n.sectionPending),
        SectionHeader(title: l10n.wrongWay),
        PendingSection(icon: AppIcons.wrong, text: l10n.sectionPending),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: AssetSvgIcon('mistakes', size: 48, color: p.textSecondary),
        ),
      ],
    );
  }
}

/// S11b Evidence list for a rite (verses and hadith). Empty until the
/// evidence pipeline delivers verified texts (Phase 06).
class EvidenceListScreen extends StatelessWidget {
  const EvidenceListScreen({super.key, required this.ritual});

  final String ritual;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S11b',
      title: l10n.evidenceFor(ritual),
      children: [
        const PendingNotice.content(),
        const SizedBox(height: AppSpacing.md),
        PendingSection(text: l10n.evidencePendingBody, icon: AppIcons.evidence),
      ],
    );
  }
}
