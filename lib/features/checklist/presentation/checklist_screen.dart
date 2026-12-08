import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S21 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      screenId: 'S21',
      title: 'Checklist',
      links: [],
    );
  }
}
