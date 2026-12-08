import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S11 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class ReferenceDetailScreen extends StatelessWidget {
  const ReferenceDetailScreen({super.key, required this.refId});

  final String refId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S11',
      title: context.l10n.screenReference(refId),
      links: [],
    );
  }
}
