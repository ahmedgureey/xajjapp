import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S13 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class GuidedSessionScreen extends StatelessWidget {
  const GuidedSessionScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S13',
      title: context.l10n.screenGuidedSession(sessionId),
      links: [],
    );
  }
}
