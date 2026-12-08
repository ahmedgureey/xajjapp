import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S24b placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class TopicDetailScreen extends StatelessWidget {
  const TopicDetailScreen({super.key, required this.topicId});

  final String topicId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S24b',
      title: context.l10n.screenTopic(topicId),
      links: [],
    );
  }
}
