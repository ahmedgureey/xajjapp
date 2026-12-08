import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// S27b Bookmarks: filters for duas, evidence, Hajj and Umrah, and the
/// empty state. Nothing can be saved until reviewed content exists, so the
/// list is always empty in Phase 05 (saving arrives in a later phase).
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  static const List<String> filters = [
    'all',
    'duas',
    'evidence',
    'hajj',
    'umrah',
  ];

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S27b',
      title: l10n.screenBookmarks,
      children: [
        FilterChips(
          keyPrefix: 'bookmark-filter',
          ids: BookmarksScreen.filters,
          selected: _filter,
          labelOf: l10n.bookmarkFilter,
          onSelected: (id) => setState(() => _filter = id),
        ),
        const SizedBox(height: AppSpacing.lg),
        EmptyState(
          key: const ValueKey('bookmarks-empty'),
          icon: AppIcons.bookmark,
          title: l10n.bookmarksEmptyTitle,
          message: l10n.bookmarksEmptyBody,
        ),
      ],
    );
  }
}
