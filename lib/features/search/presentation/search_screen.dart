import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_types.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/search_history_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../search_index.dart';
import '../search_preview.dart';
import 'search_result_card.dart';

/// S26 Search (Phase 15): offline search over the bundled content the
/// build may show, plus the names of the app's pages.
///
/// The search runs on the device over [SearchIndex]; nothing is sent
/// anywhere and no answer is generated. Input is debounced. The screen is
/// a tab of the shell, so the query, filter and scroll position are kept
/// while a result is open.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  static const List<String> filters = SearchCategory.filters;

  /// Time to wait after the last key press before searching.
  static const Duration debounce = Duration(milliseconds: 250);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _timer;
  String _query = '';
  String _filter = SearchCategory.all;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _timer?.cancel();
    if (v.trim().isEmpty) {
      setState(() => _query = '');
      return;
    }
    _timer = Timer(SearchScreen.debounce, () {
      if (mounted) setState(() => _query = v);
    });
  }

  void _searchNow(String v) {
    _timer?.cancel();
    _controller.value = TextEditingValue(
      text: v,
      selection: TextSelection.collapsed(offset: v.length),
    );
    setState(() => _query = v);
    AppScope.of(context).searchHistory.add(v);
  }

  /// Page names in the current language (they have no content record).
  List<SearchDoc> _pages(AppLocalizations l10n, String locale) {
    SearchDoc page(String title, String route, Set<String> cats) => SearchDoc(
      key: 'page:$route',
      kind: SearchKind.page,
      categories: cats,
      title: LocalizedText({locale: title}),
      route: route,
      bookmarkable: false,
    );
    const String h = SearchCategory.hajj;
    const String u = SearchCategory.umrah;
    return [
      page(l10n.modeLearning, AppRoutes.guides, {h, u}),
      page(l10n.umrahGuideTitle, AppRoutes.umrah, {u}),
      page(l10n.hajjGuideTitle, AppRoutes.hajj, {h}),
      for (final String t in AppRoutes.hajjTypes)
        page(l10n.hajjTypeTitle(t), AppRoutes.hajjType(t), {h}),
      page(l10n.guidanceMenWomen, AppRoutes.audience, {SearchCategory.rulings}),
      page(l10n.specialCircumstances, AppRoutes.special, {
        SearchCategory.special,
      }),
      page(l10n.commonMistakes, AppRoutes.mistakes, {h, u}),
      for (final String r in AppRoutes.evidenceRituals)
        page(l10n.evidenceFor(r), AppRoutes.evidence(r), {
          SearchCategory.evidence,
        }),
      page(l10n.modeGuided, AppRoutes.guidedMode, {h, u}),
      page(l10n.screenDuas, AppRoutes.duas, {SearchCategory.duas}),
      for (final String c in AppRoutes.duaCategories)
        page(l10n.duaCategory(c), AppRoutes.duaCategory(c), {
          SearchCategory.duas,
        }),
      page(l10n.screenTools, AppRoutes.tools, {}),
      page(l10n.screenTawafCounter, AppRoutes.tawafCounter, {}),
      page(l10n.screenSaiCounter, AppRoutes.saiCounter, {}),
      page(l10n.screenChecklist, AppRoutes.checklist, {}),
      page(l10n.screenProgress, AppRoutes.progress, {}),
      page(l10n.screenAbout, AppRoutes.about, {}),
      page(l10n.screenPrivacy, AppRoutes.privacy, {}),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return ContentBuilder(
      builder: (context, content) {
        final String q = _query.trim();
        final List<SearchHit> hits = q.isEmpty
            ? const []
            : SearchIndex.of(content)
                  .search(q, filter: _filter, extra: _pages(l10n, locale));
        return AppScrollPage(
          screenId: 'S26',
          title: l10n.screenSearch,
          children: [
            AppSearchField(
              key: const ValueKey('search-field'),
              controller: _controller,
              hint: l10n.searchHint,
              onChanged: _onChanged,
              onSubmitted: _searchNow,
            ),
            const SizedBox(height: AppSpacing.sm),
            FilterChips(
              keyPrefix: 'search-filter',
              ids: SearchScreen.filters,
              selected: _filter,
              labelOf: l10n.searchFilter,
              onSelected: (id) => setState(() => _filter = id),
            ),
            const SizedBox(height: AppSpacing.md),
            if (q.isEmpty)
              ..._start(context, l10n)
            else if (hits.isEmpty)
              EmptyState(
                key: const ValueKey('search-no-results'),
                icon: AppIcons.search,
                title: l10n.searchNoResultsTitle,
                message: l10n.searchNoResultsBody(q),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.searchResultsCount(hits.length),
                    key: const ValueKey('search-count'),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
              for (final SearchHit h in hits) ...[
                SearchResultCard(
                  key: ValueKey('search-result-${h.doc.key}'),
                  doc: h.doc,
                  title: SearchPreview.title(h.doc, locale, h.terms),
                  preview: SearchPreview.preview(h.doc, locale, h.terms),
                  inQuote: SearchPreview.matchedInQuote(h.doc, h.terms),
                  draft:
                      h.doc.draft && content.channel == PublicationChannel.dev,
                  onTap: () {
                    AppScope.of(context).searchHistory.add(q);
                    context.push(h.doc.route);
                  },
                ),
                const ListGap(),
              ],
            ],
          ],
        );
      },
    );
  }

  List<Widget> _start(BuildContext context, AppLocalizations l10n) {
    final TextTheme t = Theme.of(context).textTheme;
    final SearchHistoryController history = AppScope.of(context).searchHistory;
    final List<String> suggestions = l10n.searchSuggestionTerms
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return [
      Text(l10n.searchStartTitle, style: t.titleMedium),
      const SizedBox(height: AppSpacing.xxs),
      Text(
        l10n.searchStartBody,
        key: const ValueKey('search-start'),
        style: t.bodyMedium!.copyWith(color: context.palette.textSecondary),
      ),
      ListenableBuilder(
        listenable: history,
        builder: (context, _) {
          if (history.recent.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: l10n.searchRecent,
                actionLabel: l10n.searchClearHistory,
                onAction: () async {
                  final bool ok = await showAppConfirmDialog(
                    context,
                    title: l10n.searchClearHistoryTitle,
                    message: l10n.searchClearHistoryBody,
                    confirmLabel: l10n.searchClearHistoryConfirm,
                  );
                  if (ok) await history.clear();
                },
              ),
              for (int i = 0; i < history.recent.length; i++)
                ListTile(
                  key: ValueKey('search-recent-$i'),
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: AppSizes.minTouchTarget,
                  leading: const Icon(Icons.history_rounded),
                  title: Text(history.recent[i]),
                  onTap: () => _searchNow(history.recent[i]),
                  trailing: IconButton(
                    key: ValueKey('search-recent-remove-$i'),
                    tooltip: l10n.searchRemoveRecent(history.recent[i]),
                    icon: const Icon(AppIcons.close),
                    onPressed: () => history.remove(history.recent[i]),
                  ),
                ),
            ],
          );
        },
      ),
      SectionHeader(title: l10n.searchSuggestions),
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (int i = 0; i < suggestions.length; i++)
            ActionChip(
              key: ValueKey('search-suggestion-$i'),
              label: Text(suggestions[i]),
              onPressed: () => _searchNow(suggestions[i]),
            ),
        ],
      ),
    ];
  }
}
