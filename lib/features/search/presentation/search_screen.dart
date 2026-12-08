import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S26 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(screenId: 'S26', title: context.l10n.screenSearch);
  }
}
