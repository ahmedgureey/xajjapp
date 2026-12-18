import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart' show ContentSnapshot;
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../../places/places_search.dart' show normalizeForSearch;
import 'dua_list_screen.dart' show DuaCard;

/// S15 Duas & Adhkar. A search field on top (titles in every language and
/// the Arabic text); then the categories in three groups: travel, the
/// numbered stages of Umrah and Hajj in the order they are performed, and
/// supplications for any time. Only duas visible in this build are counted
/// and searched.
class DuaCategoriesScreen extends StatefulWidget {
  const DuaCategoriesScreen({super.key});

  /// Groups of categories, in display order.
  static const List<String> travel = ['travel', 'return_travel'];
  static const List<String> stages = [
    'miqat_ihram',
    'talbiyah',
    'mosque',
    'tawaf',
    'safa_marwah',
    'arafah',
    'muzdalifah',
    'mina_jamarat',
  ];
  static const List<String> anyTime = ['general', 'morning_evening', 'tasbih'];

  @override
  State<DuaCategoriesScreen> createState() => _DuaCategoriesScreenState();
}

class _DuaCategoriesScreenState extends State<DuaCategoriesScreen> {
  String _query = '';

  /// True when every word of [query] is found somewhere in the dua: its
  /// title (any language), the Arabic text, the meaning in Somali, English
  /// or Arabic, when it is said, and the linked hadith or verse (Arabic,
  /// meaning, reference, narrator, explanation). Arabic is compared
  /// without vowel marks, so "لبيك" finds "لَبَّيْكَ" (owner request).
  static bool _matches(Dua d, ContentSnapshot content, String query) {
    final List<String> words = normalizeForSearch(query)
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return false;
    final List<String> texts = [
      ...d.title.values.values,
      ?d.arabic,
      for (final String l in const ['so', 'en', 'ar'])
        ?content.duaTranslation(d, l)?.text,
      ...d.context.values.values,
      for (final String id in {?d.arabicEvidenceId, ...d.evidenceIds})
        if (content.evidence(id) case final Evidence e) ...[
          ?e.arabic,
          for (final String l in const ['so', 'en', 'ar'])
            ?content.translation(e, l)?.text,
          ...e.reference.values.values,
          ...e.narrator.values.values,
          ...?content.explanation(e)?.text.values.values,
        ],
    ];
    final String all = normalizeForSearch(texts.join(' '));
    return words.every(all.contains);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return ContentBuilder(
      builder: (context, content) {
        final Map<String, List<Dua>> byCategory = {
          for (final String c in AppRoutes.duaCategories) c: content.duasIn(c),
        };
        final List<Dua> all = [for (final l in byCategory.values) ...l];
        final bool searching = _query.trim().isNotEmpty;
        final List<Dua> results = searching
            ? [
                for (final Dua d in all)
                  if (_matches(d, content, _query)) d,
              ]
            : const [];

        List<Widget> group(
          String title,
          List<String> ids, {
          bool numbered = false,
        }) => [
          SectionHeader(title: title),
          for (final (int i, String c) in ids.indexed) ...[
            _CategoryCard(
              category: c,
              count: byCategory[c]?.length ?? 0,
              number: numbered ? i + 1 : null,
            ),
            const ListGap(),
          ],
          const SizedBox(height: AppSpacing.md),
        ];

        return AppScrollPage(
          screenId: 'S15',
          title: l10n.screenDuas,
          children: [
            // The intro card gives way to results while searching.
            if (_query.trim().isEmpty)
              PageHero(icon: AppIcons.duas, text: l10n.pageHeroBody('duas')),
            AppSearchField(
              key: const ValueKey('dua-search'),
              hint: l10n.duaSearchHint,
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: AppSpacing.md),
            if (all.isEmpty)
              const PendingNotice.content()
            else if (all.any((d) => content.needsLabel(d.review)))
              const DraftContentNotice(),
            const SizedBox(height: AppSpacing.sm),
            if (searching) ...[
              if (results.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Text(
                    l10n.duaSearchEmpty,
                    key: const ValueKey('dua-search-empty'),
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final Dua d in results) ...[
                DuaCard(dua: d, content: content, query: _query),
                const ListGap(),
              ],
            ] else ...[
              ...group(
                l10n.duaGroupStages,
                DuaCategoriesScreen.stages,
                numbered: true,
              ),
              ...group(l10n.duaGroupTravel, DuaCategoriesScreen.travel),
              ...group(l10n.duaGroupAnyTime, DuaCategoriesScreen.anyTime),
            ],
          ],
        );
      },
    );
  }
}

/// One category: a stage number (or the duas icon), the title and the count.
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.count,
    required this.number,
  });

  final String category;
  final int count;
  final int? number;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final int? n = number;
    return AppSurface(
      key: ValueKey('dua-category-$category'),
      onTap: () => context.push(AppRoutes.duaCategory(category)),
      child: Row(
        children: [
          if (n == null)
            const SvgIconBadge('duas', size: 44)
          else
            Container(
              key: ValueKey('dua-stage-$n'),
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$n',
                style: t.titleMedium!.copyWith(color: p.onPrimaryContainer),
              ),
            ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.duaCategory(category), style: t.titleMedium),
                Text(
                  l10n.duaCount(count),
                  style: t.bodyMedium!.copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
