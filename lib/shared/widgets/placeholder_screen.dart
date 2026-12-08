import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_list_card.dart';
import 'app_scroll_page.dart';
import 'pending_notice.dart';

/// A link shown on a placeholder screen. Always pushes, so Back works.
class PlaceholderLink {
  const PlaceholderLink(this.label, this.location, {this.leading});

  final String label;
  final String location;
  final Widget? leading;
}

/// Screen for a feature built in a later phase (counters, checklist,
/// progress, guided session, …). It says so plainly with
/// [PendingNotice.feature], and keeps working links so navigation can be
/// tested end to end. Scaffold key: `screen-<screenId>`.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.screenId,
    required this.title,
    this.overline,
    this.links = const [],
    this.children = const [],
  });

  final String screenId;
  final String title;
  final String? overline;
  final List<PlaceholderLink> links;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppScrollPage(
      screenId: screenId,
      title: title,
      overline: overline,
      children: [
        const PendingNotice.feature(),
        const ListGap(),
        ...children,
        for (final PlaceholderLink link in links)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppListCard(
              title: link.label,
              leading: link.leading,
              onTap: () => context.push(link.location),
            ),
          ),
      ],
    );
  }
}
