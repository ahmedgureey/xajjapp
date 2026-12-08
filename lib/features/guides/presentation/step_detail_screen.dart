import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S10 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class StepDetailScreen extends StatelessWidget {
  const StepDetailScreen({super.key, required this.stepId});

  final String stepId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S10',
      title: 'Step: $stepId',
      links: const [
        PlaceholderLink('Reference (sample)', '/ref/sample_ref'),
        PlaceholderLink('Dua (sample)', '/dua/sample_dua'),
        PlaceholderLink('Topic (sample)', '/topic/sample_topic'),
      ],
    );
  }
}
