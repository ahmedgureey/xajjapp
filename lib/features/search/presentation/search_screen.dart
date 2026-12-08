import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S26 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(screenId: 'S26', title: 'Search', links: []);
  }
}
