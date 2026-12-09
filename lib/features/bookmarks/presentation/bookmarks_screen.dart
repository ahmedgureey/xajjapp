import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/bookmarks_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S27b Bookmarks. Phase 11 makes duas saveable: saved duas are listed
/// newest first under "All" and "Duas". Saving evidence and steps comes
/// with a later phase, so those filters stay empty for now. A saved dua
/// that is not shown in this build (for example not yet approved for
/// production) is left out without being deleted.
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
    final String locale = Localizations.localeOf(context).languageCode;
    final BookmarksController bookmarks = AppScope.of(context).bookmarks;
    return ContentBuilder(
      builder: (context, content) => ListenableBuilder(
        listenable: bookmarks,
        builder: (context, _) {
          final List<Dua> saved = [
            for (final String id in bookmarks.idsWith('dua:')) ?content.dua(id),
          ];
          final List<Dua> shown = _filter == 'all' || _filter == 'duas'
              ? saved
              : const [];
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
              if (shown.isEmpty)
                EmptyState(
                  key: const ValueKey('bookmarks-empty'),
                  icon: AppIcons.bookmark,
                  title: l10n.bookmarksEmptyTitle,
                  message: saved.isEmpty
                      ? l10n.bookmarksEmptyBody
                      : l10n.bookmarksFilterEmpty,
                )
              else
                for (final Dua d in shown) ...[
                  AppListCard(
                    key: ValueKey('bookmark-${d.bookmarkKey}'),
                    leading: const SvgIconBadge('duas'),
                    title: d.title.pick(locale) ?? d.id,
                    subtitle: d.categoryId == null
                        ? null
                        : l10n.duaCategory(d.categoryId!),
                    onTap: () => context.push(AppRoutes.dua(d.id)),
                  ),
                  const ListGap(),
                ],
            ],
          );
        },
      ),
    );
  }
}
