import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S18 Tools hub: the counters, the travel checklist and progress.
/// Phase 20 replaced the Phase 02 placeholder (which said "not ready yet")
/// with the same four links as ordinary list cards. See docs/SCREEN_FLOW.md.
class ToolsHubScreen extends StatelessWidget {
  const ToolsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final List<(String, String, String, String)> entries = [
      (
        'tawaf',
        'tawaf_counter',
        l10n.screenTawafCounter,
        AppRoutes.tawafCounter,
      ),
      ('sai', 'sai_counter', l10n.screenSaiCounter, AppRoutes.saiCounter),
      ('checklist', 'checklist', l10n.screenChecklist, AppRoutes.checklist),
      ('progress', 'progress', l10n.screenProgress, AppRoutes.progress),
    ];
    return AppScrollPage(
      screenId: 'S18',
      title: l10n.screenTools,
      children: [
        PageHero(icon: AppIcons.tools, text: l10n.pageHeroBody('tools')),
        LinkGroup(
          items: [
            for (final (String id, String icon, String title, String route)
                in entries)
              LinkGroupItem(
                key: ValueKey('tools-$id'),
                leading: SvgIconBadge(icon),
                title: title,
                onTap: () => context.push(route),
              ),
          ],
        ),
      ],
    );
  }
}
