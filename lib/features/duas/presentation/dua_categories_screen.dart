import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S15 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class DuaCategoriesScreen extends StatelessWidget {
  const DuaCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      screenId: 'S15',
      title: 'Duas',
      links: [PlaceholderLink('Dua (sample)', '/dua/sample_dua')],
    );
  }
}
