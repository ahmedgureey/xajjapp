import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S19 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class TawafCounterScreen extends StatelessWidget {
  const TawafCounterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S19',
      title: context.l10n.screenTawafCounter,
      links: [],
    );
  }
}
