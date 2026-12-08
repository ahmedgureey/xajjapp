import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S08 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class HajjOverviewScreen extends StatelessWidget {
  const HajjOverviewScreen({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S08',
      title: context.l10n.hajjTypeTitle(type),
      links: [PlaceholderLink(context.l10n.sampleStep, '/step/sample_step')],
    );
  }
}
