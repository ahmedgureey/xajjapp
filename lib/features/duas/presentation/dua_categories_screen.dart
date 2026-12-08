import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S15 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class DuaCategoriesScreen extends StatelessWidget {
  const DuaCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S15',
      title: context.l10n.screenDuas,
      links: [PlaceholderLink(context.l10n.sampleDua, '/dua/sample_dua')],
    );
  }
}
