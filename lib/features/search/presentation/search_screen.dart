import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// One searchable page.
class _Entry {
  const _Entry(this.filter, this.title, this.route, this.icon);

  final String filter;
  final String title;
  final String route;
  final IconData icon;
}

/// S26 Search: input, filters, results, and the empty / no-results states.
///
/// Phase 05 searches the names of the app's pages (in the current
/// language), so every result opens a real screen. Searching inside the
/// religious content is added with that content (Phase 15).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  static const List<String> filters = [
    'all',
    'guides',
    'duas',
    'tools',
    'settings',
  ];

  /// Lower-case, without Arabic diacritics or tatweel, for matching.
  static String normalize(String s) =>
      s.toLowerCase().replaceAll(RegExp('[ً-ْٰـ]'), '');

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  String _filter = 'all';

  List<_Entry> _entries(AppLocalizations l10n) => [
    _Entry('guides', l10n.modeLearning, AppRoutes.guides, AppIcons.learn),
    _Entry('guides', l10n.umrahGuideTitle, AppRoutes.umrah, AppIcons.learn),
    _Entry('guides', l10n.hajjGuideTitle, AppRoutes.hajj, AppIcons.hajj),
    for (final String t in AppRoutes.hajjTypes)
      _Entry(
        'guides',
        l10n.hajjTypeTitle(t),
        AppRoutes.hajjType(t),
        AppIcons.hajj,
      ),
    for (final String s in AppRoutes.umrahSteps)
      _Entry('guides', l10n.stepTitle(s), AppRoutes.step(s), AppIcons.learn),
    _Entry(
      'guides',
      l10n.guidanceMenWomen,
      AppRoutes.audience,
      AppIcons.audience,
    ),
    _Entry(
      'guides',
      l10n.specialCircumstances,
      AppRoutes.special,
      AppIcons.special,
    ),
    _Entry('guides', l10n.commonMistakes, AppRoutes.mistakes, AppIcons.info),
    for (final String r in AppRoutes.evidenceRituals)
      _Entry(
        'guides',
        l10n.evidenceFor(r),
        AppRoutes.evidence(r),
        AppIcons.evidence,
      ),
    _Entry('guides', l10n.modeGuided, AppRoutes.guidedMode, AppIcons.guided),
    _Entry('duas', l10n.screenDuas, AppRoutes.duas, AppIcons.duas),
    for (final String c in AppRoutes.duaCategories)
      _Entry(
        'duas',
        l10n.duaCategory(c),
        AppRoutes.duaCategory(c),
        AppIcons.duas,
      ),
    _Entry('tools', l10n.screenTools, AppRoutes.tools, AppIcons.tools),
    _Entry(
      'tools',
      l10n.screenTawafCounter,
      AppRoutes.tawafCounter,
      AppIcons.tawafCounter,
    ),
    _Entry(
      'tools',
      l10n.screenSaiCounter,
      AppRoutes.saiCounter,
      AppIcons.saiCounter,
    ),
    _Entry(
      'tools',
      l10n.screenChecklist,
      AppRoutes.checklist,
      AppIcons.checklist,
    ),
    _Entry('tools', l10n.screenProgress, AppRoutes.progress, AppIcons.progress),
    _Entry('settings', l10n.screenAbout, AppRoutes.about, AppIcons.about),
    _Entry('settings', l10n.screenPrivacy, AppRoutes.privacy, AppIcons.privacy),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final String q = SearchScreen.normalize(_query.trim());
    final List<_Entry> inFilter = _entries(l10n)
        .where((e) => _filter == 'all' || e.filter == _filter)
        .toList();
    final List<_Entry> results = q.isEmpty
        ? inFilter
        : inFilter
              .where((e) => SearchScreen.normalize(e.title).contains(q))
              .toList();

    return AppScrollPage(
      screenId: 'S26',
      title: l10n.screenSearch,
      children: [
        AppSearchField(
          key: const ValueKey('search-field'),
          hint: l10n.searchHint,
          onChanged: (v) => setState(() => _query = v),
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
        if (q.isEmpty) ...[
          Text(l10n.searchStartTitle, style: t.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.searchStartBody,
            key: const ValueKey('search-start'),
            style: t.bodyMedium!.copyWith(color: context.palette.textSecondary),
          ),
          SectionHeader(title: l10n.searchSuggestions),
        ] else if (results.isEmpty)
          EmptyState(
            key: const ValueKey('search-no-results'),
            icon: AppIcons.search,
            title: l10n.searchNoResultsTitle,
            message: l10n.searchNoResultsBody(_query.trim()),
          )
        else
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.searchResultsCount(results.length),
                key: const ValueKey('search-count'),
                style: t.titleSmall,
              ),
            ),
          ),
        for (final _Entry e in results) ...[
          AppListCard(
            key: ValueKey('search-result-${e.route}'),
            leading: Icon(e.icon),
            title: e.title,
            subtitle: l10n.searchFilter(e.filter),
            onTap: () => context.push(e.route),
          ),
          const ListGap(),
        ],
      ],
    );
  }
}
