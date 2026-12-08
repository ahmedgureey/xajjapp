import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// "More guidance" links shared by the Umrah, Hajj and Hajj-type screens:
/// men & women, common mistakes, special circumstances and evidence.
class GuideMoreLinks extends StatelessWidget {
  const GuideMoreLinks({super.key, required this.ritual});

  /// `umrah` or `hajj`: picks the evidence screen.
  final String ritual;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.sectionMore),
        AppListCard(
          key: const ValueKey('link-audience'),
          leading: const Icon(AppIcons.audience),
          title: l10n.guidanceMenWomen,
          onTap: () => context.push(AppRoutes.audience),
        ),
        const ListGap(),
        AppListCard(
          key: const ValueKey('link-mistakes'),
          leading: const SvgIconBadge('mistakes', size: 40),
          title: l10n.commonMistakes,
          onTap: () => context.push(AppRoutes.mistakes),
        ),
        const ListGap(),
        AppListCard(
          key: const ValueKey('link-special'),
          leading: const Icon(AppIcons.special),
          title: l10n.specialCircumstances,
          onTap: () => context.push(AppRoutes.special),
        ),
        const ListGap(),
        AppListCard(
          key: const ValueKey('link-evidence'),
          leading: const Icon(AppIcons.evidence),
          title: l10n.evidenceFor(ritual),
          onTap: () => context.push(AppRoutes.evidence(ritual)),
        ),
      ],
    );
  }
}
