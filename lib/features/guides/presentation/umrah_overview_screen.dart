import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import 'guide_links.dart';

/// S06 Umrah guide: the ordered sections (Miqat, Ihram, Talbiyah, Tawaf,
/// Sa'i, shaving or shortening), then mistakes, special circumstances and
/// evidence. Section titles only; each step screen shows that its
/// instructions are pending review.
class UmrahOverviewScreen extends StatelessWidget {
  const UmrahOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    const List<String> steps = AppRoutes.umrahSteps;
    return AppScrollPage(
      screenId: 'S06',
      title: l10n.umrahGuideTitle,
      children: [
        const PendingNotice.content(),
        SectionHeader(title: l10n.sectionSteps),
        for (int i = 0; i < steps.length; i++) ...[
          StepTile(
            key: ValueKey('umrah-step-${steps[i]}'),
            number: i + 1,
            title: l10n.stepTitle(steps[i]),
            onTap: () => context.push(AppRoutes.step(steps[i])),
          ),
          const ListGap(),
        ],
        const GuideMoreLinks(ritual: 'umrah'),
      ],
    );
  }
}
