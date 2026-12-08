import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S06 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class UmrahOverviewScreen extends StatelessWidget {
  const UmrahOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S06',
      title: context.l10n.screenUmrah,
      links: [
        PlaceholderLink(context.l10n.sampleStep, '/step/sample_step'),
        PlaceholderLink(
          context.l10n.sampleGuidedSession,
          '/guided/sample_session',
        ),
      ],
    );
  }
}
