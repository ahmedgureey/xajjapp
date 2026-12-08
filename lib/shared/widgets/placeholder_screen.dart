import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';

/// A link shown on a placeholder screen.
/// [switchTab] uses `go` (change tab); otherwise `push` (keep back stack).
class PlaceholderLink {
  const PlaceholderLink(this.label, this.location, {this.switchTab = false});

  final String label;
  final String location;
  final bool switchTab;
}

/// Temporary screen used in Phase 02 to test navigation.
/// Replaced feature by feature from Phase 08 onward.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.screenId,
    required this.title,
    this.links = const [],
    this.children = const [],
  });

  final String screenId;
  final String title;
  final List<PlaceholderLink> links;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              context.l10n.placeholderNotice(screenId),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
          for (final PlaceholderLink link in links)
            ListTile(
              title: Text(link.label),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => link.switchTab
                  ? context.go(link.location)
                  : context.push(link.location),
            ),
        ],
      ),
    );
  }
}
