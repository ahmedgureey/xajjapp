import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import 'guide_links.dart';

/// S07 Hajj guide: the three types (Tamattu', Qiraan, Ifraad) with their
/// Arabic names, the overview, and links to guidance, mistakes and
/// evidence. Layout only: no ruling or step text until it is reviewed.
class HajjTypesScreen extends StatelessWidget {
  const HajjTypesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S07',
      title: l10n.hajjGuideTitle,
      children: [
        const PendingNotice.content(),
        SectionHeader(title: l10n.screenHajjTypes),
        for (final String type in AppRoutes.hajjTypes) ...[
          AppListCard(
            key: ValueKey('hajj-type-$type'),
            leading: KaabaIcon(
              size: AppSizes.iconLg,
              bandColor: context.palette.gold,
            ),
            title: l10n.hajjTypeTitle(type),
            subtitle: l10n.hajjTypeArabic(type),
            onTap: () => context.push(AppRoutes.hajjType(type)),
          ),
          const ListGap(),
        ],
        AppListCard(
          key: const ValueKey('link-compare'),
          leading: const SvgIconBadge('hajj'),
          title: l10n.hajjCompareTitle,
          subtitle: l10n.hajjCompareHint,
          onTap: () => context.push(AppRoutes.hajjCompare),
        ),
        SectionHeader(title: l10n.sectionOverview),
        const PendingSection(),
        const GuideMoreLinks(ritual: 'hajj'),
      ],
    );
  }
}
