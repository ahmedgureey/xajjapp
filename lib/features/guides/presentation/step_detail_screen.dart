import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S10 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class StepDetailScreen extends StatelessWidget {
  const StepDetailScreen({super.key, required this.stepId});

  final String stepId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S10',
      title: context.l10n.screenStep(stepId),
      links: [
        PlaceholderLink(context.l10n.sampleReference, '/ref/sample_ref'),
        PlaceholderLink(context.l10n.sampleDua, '/dua/sample_dua'),
        PlaceholderLink(context.l10n.sampleTopic, '/topic/sample_topic'),
      ],
    );
  }
}
