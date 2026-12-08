import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S22 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      screenId: 'S22',
      title: 'My progress',
      links: [],
    );
  }
}
