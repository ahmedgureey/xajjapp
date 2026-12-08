import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S21 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S21',
      title: context.l10n.screenChecklist,
      links: [],
    );
  }
}
