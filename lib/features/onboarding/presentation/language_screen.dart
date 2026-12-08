import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S02 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      screenId: 'S02',
      title: 'Language',
      links: [],
    );
  }
}
