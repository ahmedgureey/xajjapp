import 'package:flutter/material.dart';

import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/placeholder_screen.dart';

/// S27 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class MoreHubScreen extends StatelessWidget {
  const MoreHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      screenId: 'S27',
      title: 'More',
      links: [
        PlaceholderLink('Bookmarks', AppRoutes.bookmarks),
        PlaceholderLink('Settings', AppRoutes.settings),
        PlaceholderLink('About', AppRoutes.about),
      ],
    );
  }
}
