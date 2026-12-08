import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S08 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class HajjOverviewScreen extends StatelessWidget {
  const HajjOverviewScreen({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S08',
      title: 'Hajj: $type',
      links: const [PlaceholderLink('Step (sample)', '/step/sample_step')],
    );
  }
}
