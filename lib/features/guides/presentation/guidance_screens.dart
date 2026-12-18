import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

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
        PageHero(icon: AppIcons.audience, text: l10n.pageHeroBody('audience')),
        LinkGroup(
          items: [
            for (final (String id, IconData icon, String title, String route)
                in links)
              LinkGroupItem(
                key: ValueKey('audience-$id'),
                icon: icon,
                title: title,
                onTap: () => context.push(route),
              ),
          ],
        ),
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
            PageHero(
              icon: switch (section) {
                GuidanceSection.men ||
                GuidanceSection.women => AppIcons.audience,
                GuidanceSection.prohibitions => AppIcons.warning,
                GuidanceSection.special => AppIcons.special,
                GuidanceSection.fidya => AppIcons.info,
              },
              text: l10n.pageHeroBody(section.name),
            ),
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
