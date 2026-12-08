import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/placeholder_screen.dart';

/// S05 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class GuidesHubScreen extends StatelessWidget {
  const GuidesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S05',
      title: context.l10n.screenGuides,
      links: [
        PlaceholderLink(context.l10n.screenUmrah, AppRoutes.umrah),
        PlaceholderLink(context.l10n.screenHajj, AppRoutes.hajj),
      ],
    );
  }
}
