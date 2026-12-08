import 'package:flutter/material.dart';

import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/placeholder_screen.dart';

/// S05 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class GuidesHubScreen extends StatelessWidget {
  const GuidesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      screenId: 'S05',
      title: 'Guides',
      links: [
        PlaceholderLink('Umrah', AppRoutes.umrah),
        PlaceholderLink('Hajj', AppRoutes.hajj),
      ],
    );
  }
}
