import 'package:flutter/material.dart';

import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/placeholder_screen.dart';

/// S18 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class ToolsHubScreen extends StatelessWidget {
  const ToolsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      screenId: 'S18',
      title: 'Tools',
      links: [
        PlaceholderLink('Tawaf counter', AppRoutes.tawafCounter),
        PlaceholderLink("Sa'i counter", AppRoutes.saiCounter),
        PlaceholderLink('Checklist', AppRoutes.checklist),
        PlaceholderLink('My progress', AppRoutes.progress),
      ],
    );
  }
}
