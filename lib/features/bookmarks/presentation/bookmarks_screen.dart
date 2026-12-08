import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S27b placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S27b',
      title: context.l10n.screenBookmarks,
      links: [],
    );
  }
}
