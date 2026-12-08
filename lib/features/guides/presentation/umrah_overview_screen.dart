import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S06 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class UmrahOverviewScreen extends StatelessWidget {
  const UmrahOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      screenId: 'S06',
      title: 'Umrah',
      links: [
        PlaceholderLink('Step (sample)', '/step/sample_step'),
        PlaceholderLink('Guided session (sample)', '/guided/sample_session'),
      ],
    );
  }
}
