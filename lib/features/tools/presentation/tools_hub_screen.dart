import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/placeholder_screen.dart';

/// S18 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class ToolsHubScreen extends StatelessWidget {
  const ToolsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S18',
      title: context.l10n.screenTools,
      links: [
        PlaceholderLink(
          context.l10n.screenTawafCounter,
          AppRoutes.tawafCounter,
        ),
        PlaceholderLink(context.l10n.screenSaiCounter, AppRoutes.saiCounter),
        PlaceholderLink(context.l10n.screenChecklist, AppRoutes.checklist),
        PlaceholderLink(context.l10n.screenProgress, AppRoutes.progress),
      ],
    );
  }
}
