import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/placeholder_screen.dart';

/// S13 Guided session (built in a later phase).
class GuidedSessionScreen extends StatelessWidget {
  const GuidedSessionScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S13',
      title: context.l10n.screenGuidedMode,
      overline: context.l10n.ritualName(sessionId),
    );
  }
}
