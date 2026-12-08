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
        PlaceholderLink('Umrah', AppRoutes.umrah, switchTab: true),
        PlaceholderLink('Hajj', AppRoutes.hajj, switchTab: true),
        PlaceholderLink('Tawaf counter', AppRoutes.tawafCounter),
        PlaceholderLink("Sa'i counter", AppRoutes.saiCounter),
        PlaceholderLink('Checklist', AppRoutes.checklist, switchTab: true),
        PlaceholderLink('Search', AppRoutes.search),
        PlaceholderLink('Onboarding: language', AppRoutes.onboardingLanguage),
      ],
    );
  }
}
