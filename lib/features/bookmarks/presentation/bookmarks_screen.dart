import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_types.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/bookmarks_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../search/presentation/search_result_card.dart';
import '../../search/search_index.dart';
import '../../search/search_preview.dart';

/// S27b Saved items (Phase 15): steps, rulings, duas, evidence, guidance
/// topics and common mistakes, by stable content ID.
///
/// Count, category filters, search within saved items, sort by recently
/// saved or title, remove, clear all (after confirmation). A saved item
/// whose content this build cannot show (removed, changed, or not
/// approved) is hidden, counted, and can be removed safely.
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  static const List<String> filters = SearchCategory.filters;

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  String _filter = SearchCategory.all;
  String _sort = 'recent';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    final BookmarksController bookmarks = AppScope.of(context).bookmarks;
    return ContentBuilder(
      builder: (context, content) => ListenableBuilder(
        listenable: bookmarks,
        builder: (context, _) {
          final SearchIndex index = SearchIndex.of(content);
          final List<SearchDoc> saved = [];
          final List<String> unavailable = [];
          for (final Bookmark b in bookmarks.items) {
            final SearchDoc? d = index.doc(b.id);
            if (d == null) {
              unavailable.add(b.id);
            } else {
              saved.add(d);
            }
          }
          final List<SearchDoc> inFilter = [
            for (final SearchDoc d in saved)
              if (_filter == SearchCategory.all ||
                  d.categories.contains(_filter))
                d,
          ];
          final String q = _query.trim();
          final Map<String, Set<String>> terms = {};
          List<SearchDoc> shown = inFilter;
          if (q.isNotEmpty) {
            final List<SearchHit> hits = index.search(q, within: inFilter);
            terms.addAll({for (final SearchHit h in hits) h.doc.key: h.terms});
            shown = [
              for (final SearchDoc d in inFilter)
                if (terms.containsKey(d.key)) d,
            ];
          }
          if (_sort == 'title') {
            String title(SearchDoc d) =>
                (d.title.pick(locale) ?? d.id).toLowerCase();
            shown = [...shown]..sort((a, b) => title(a).compareTo(title(b)));
          }

          return AppScrollPage(
            screenId: 'S27b',
            title: l10n.screenBookmarks,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        l10n.bookmarksCount(saved.length),
                        key: const ValueKey('bookmarks-count'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                  if (bookmarks.items.isNotEmpty)
                    TextButton(
                      key: const ValueKey('bookmarks-clear'),
                      onPressed: () async {
                        final bool ok = await showAppConfirmDialog(
                          context,
                          title: l10n.bookmarksClearTitle,
                          message: l10n.bookmarksClearBody(
                            bookmarks.items.length,
                          ),
                          confirmLabel: l10n.bookmarksClearAll,
                        );
                        if (ok) await bookmarks.clear();
                      },
                      child: Text(l10n.bookmarksClearAll),
                    ),
                ],
              ),
              if (unavailable.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                AppSurface(
                  key: const ValueKey('bookmarks-unavailable'),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Row(
                    children: [
                      const Icon(AppIcons.info),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          l10n.bookmarksUnavailable(unavailable.length),
                        ),
                      ),
                      TextButton(
                        key: const ValueKey('bookmarks-remove-unavailable'),
                        onPressed: () => bookmarks.removeAll(unavailable),
                        child: Text(l10n.bookmarksRemoveUnavailable),
                      ),
                    ],
                  ),
                ),
              ],
              if (saved.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                AppSearchField(
                  key: const ValueKey('bookmarks-search'),
                  hint: l10n.bookmarksSearchHint,
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: AppSpacing.sm),
                FilterChips(
                  keyPrefix: 'bookmark-filter',
                  ids: BookmarksScreen.filters,
                  selected: _filter,
                  labelOf: l10n.searchFilter,
                  onSelected: (id) => setState(() => _filter = id),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    Text(
                      l10n.bookmarksSortLabel,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    for (final String s in const ['recent', 'title'])
                      ChoiceChip(
                        key: ValueKey('bookmarks-sort-$s'),
                        label: Text(l10n.bookmarksSort(s)),
                        selected: _sort == s,
                        onSelected: (_) => setState(() => _sort = s),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              if (saved.isEmpty)
                EmptyState(
                  key: const ValueKey('bookmarks-empty'),
                  icon: AppIcons.bookmark,
                  title: l10n.bookmarksEmptyTitle,
                  message: l10n.bookmarksEmptyBody,
                )
              else if (shown.isEmpty)
                EmptyState(
                  key: const ValueKey('bookmarks-empty'),
                  icon: AppIcons.bookmark,
                  title: l10n.bookmarksEmptyTitle,
                  message: q.isEmpty
                      ? l10n.bookmarksFilterEmpty
                      : l10n.bookmarksNoMatch,
                )
              else
                for (final SearchDoc d in shown) ...[
                  SearchResultCard(
                    key: ValueKey('bookmark-${d.key}'),
                    doc: d,
                    title: SearchPreview.title(
                      d,
                      locale,
                      terms[d.key] ?? const {},
                    ),
                    preview: SearchPreview.preview(
                      d,
                      locale,
                      terms[d.key] ?? const {},
                    ),
                    draft: d.draft && content.channel == PublicationChannel.dev,
                    onTap: () => context.push(d.route),
                    trailing: IconButton(
                      key: ValueKey('bookmark-remove-${d.key}'),
                      tooltip: l10n.bookmarkRemove,
                      icon: Icon(
                        AppIcons.bookmarkSelected,
                        color: context.palette.goldText,
                      ),
                      onPressed: () => bookmarks.remove(d.key),
                    ),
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
