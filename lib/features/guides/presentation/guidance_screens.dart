import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import 'mistake_card.dart';

/// S23 Guidance for men and women: links to the two lists, plus the
/// prohibitions and fidya lists that concern both.
class AudienceGuidanceScreen extends StatelessWidget {
  const AudienceGuidanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final List<(String, IconData, String, String)> links = [
      ('men', AppIcons.audience, l10n.guidanceMen, AppRoutes.menGuidance),
      ('women', AppIcons.audience, l10n.guidanceWomen, AppRoutes.womenGuidance),
      (
        'prohibitions',
        AppIcons.warning,
        l10n.ihramProhibitions,
        AppRoutes.prohibitions,
      ),
      ('fidya', AppIcons.info, l10n.fidyaDamHady, AppRoutes.fidya),
    ];
    return AppScrollPage(
      screenId: 'S23',
      title: l10n.guidanceMenWomen,
      children: [
        InfoNote(text: l10n.guidanceIntro),
        const SizedBox(height: AppSpacing.md),
        for (final (String id, IconData icon, String title, String route)
            in links) ...[
          AppListCard(
            key: ValueKey('audience-$id'),
            leading: Icon(icon),
            title: title,
            onTap: () => context.push(route),
          ),
          const ListGap(),
        ],
      ],
    );
  }
}

/// Screen ID and title of each guidance list.
(String, String) _sectionInfo(AppLocalizations l10n, GuidanceSection s) =>
    switch (s) {
      GuidanceSection.men => ('S23m', l10n.guidanceMen),
      GuidanceSection.women => ('S23w', l10n.guidanceWomen),
      GuidanceSection.prohibitions => ('S24p', l10n.ihramProhibitions),
      GuidanceSection.special => ('S24', l10n.specialCircumstances),
      GuidanceSection.fidya => ('S24f', l10n.fidyaDamHady),
    };

/// S23m, S23w, S24, S24p, S24f: the visible topics of one guidance
/// section, each opening its detail screen (S24b).
class GuidanceListScreen extends StatelessWidget {
  const GuidanceListScreen({super.key, required this.section});

  final GuidanceSection section;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final (String screenId, String title) = _sectionInfo(l10n, section);
    return ContentBuilder(
      builder: (context, content) {
        final String locale = Localizations.localeOf(context).languageCode;
        final List<GuidanceTopic> topics = content.topicsOf(section);
        return AppScrollPage(
          screenId: screenId,
          title: title,
          children: [
            InfoNote(text: l10n.guidanceIntro),
            const SizedBox(height: AppSpacing.md),
            if (topics.isEmpty)
              const PendingSection(key: ValueKey('guidance-pending'))
            else
              for (final GuidanceTopic t in topics) ...[
                AppListCard(
                  key: ValueKey('topic-${t.id}'),
                  title: t.title.pick(locale) ?? t.id,
                  description: t.summary.pick(locale),
                  badge: content.needsLabel(t.review)
                      ? const ReviewStatusLabel()
                      : null,
                  onTap: () => context.push(AppRoutes.topic(t.id)),
                ),
                const ListGap(),
              ],
          ],
        );
      },
    );
  }
}

/// S24 Special circumstances.
class SpecialCircumstancesScreen extends StatelessWidget {
  const SpecialCircumstancesScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const GuidanceListScreen(section: GuidanceSection.special);
}

/// S25 Common mistakes, grouped by category (miqat … hair). Each card
/// pairs the incorrect and the correct practice with the explanation,
/// rites, illustration and evidence.
class CommonMistakesScreen extends StatelessWidget {
  const CommonMistakesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return ContentBuilder(
      builder: (context, content) {
        final List<Widget> groups = [
          for (final String c in MistakeCategory.all)
            if (content.mistakes(category: c) case final List<Mistake> ms
                when ms.isNotEmpty) ...[
              SectionHeader(
                key: ValueKey('mistakes-$c'),
                title: l10n.mistakeCategory(c),
              ),
              for (final Mistake m in ms) ...[
                MistakeCard(mistake: m, content: content),
                const ListGap(),
              ],
            ],
        ];
        return AppScrollPage(
          screenId: 'S25',
          title: l10n.commonMistakes,
          children: [
            InfoNote(text: l10n.mistakesIntro),
            if (groups.isEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const PendingSection(key: ValueKey('mistakes-pending')),
            ] else
              ...groups,
          ],
        );
      },
    );
  }
}

/// S11b Evidence list for a rite (verses and hadith), from the content
/// repository. Shows the pending state until evidence is linked to steps.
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
        EvidenceSection(ritual: ritual),
      ],
    );
  }
}
