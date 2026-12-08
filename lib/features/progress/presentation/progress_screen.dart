import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S22 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S22',
      title: context.l10n.screenProgress,
      links: [],
    );
  }
}
