import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S17 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class DuaDetailScreen extends StatelessWidget {
  const DuaDetailScreen({super.key, required this.duaId});

  final String duaId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S17',
      title: context.l10n.screenDua(duaId),
      links: [],
    );
  }
}
