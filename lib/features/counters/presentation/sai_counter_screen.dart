import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S20 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class SaiCounterScreen extends StatelessWidget {
  const SaiCounterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S20',
      title: context.l10n.screenSaiCounter,
      links: [],
    );
  }
}
