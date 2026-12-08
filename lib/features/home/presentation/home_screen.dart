import 'package:flutter/material.dart';

import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/placeholder_screen.dart';

/// S04 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      screenId: 'S04',
      title: 'Home',
      links: [
        PlaceholderLink('Guides', AppRoutes.guides),
        PlaceholderLink('Umrah', AppRoutes.umrah),
        PlaceholderLink('Hajj', AppRoutes.hajj),
        PlaceholderLink('Duas', AppRoutes.duas),
        PlaceholderLink('Tools', AppRoutes.tools),
        PlaceholderLink('Tawaf counter', AppRoutes.tawafCounter),
        PlaceholderLink("Sa'i counter", AppRoutes.saiCounter),
        PlaceholderLink('Checklist', AppRoutes.checklist),
        PlaceholderLink('Onboarding: language', AppRoutes.onboardingLanguage),
      ],
    );
  }
}
