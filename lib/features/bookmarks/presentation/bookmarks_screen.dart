import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S27b placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      screenId: 'S27b',
      title: 'Bookmarks',
      links: [],
    );
  }
}
