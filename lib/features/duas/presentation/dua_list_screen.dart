import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/content/content_types.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../../search/presentation/query_text.dart';

/// S16 Duas of one category. Duas from the content files are listed with
/// their review label. A category with none yet shows sample cards (dev
/// channel only; never in production) that are labelled "SAMPLE — NOT APPROVED CONTENT" on every card. Phase 11
/// adds the category note and each dua's kind.
class DuaListScreen extends StatelessWidget {
  const DuaListScreen({super.key, required this.category});

  final String category;

  /// Number of layout-only sample cards per empty category.
  static const int sampleCount = 3;

  static String sampleId(String category, int number) =>
      '${category}_sample_$number';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return ContentBuilder(
      builder: (context, content) {
        final List<Dua> duas = content.duasIn(category);
        final String? note = content.duaCategory(category)?.note.pick(locale);
        return AppScrollPage(
          screenId: 'S16',
          title: l10n.duaCategory(category),
          children: [
            if (duas.isEmpty)
              const PendingNotice.content()
            else
              const DraftContentNotice(),
            if (note != null && duas.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              InfoNote(key: const ValueKey('dua-category-note'), text: note),
            ],
            const SizedBox(height: AppSpacing.md),
            for (final Dua d in duas) ...[
              DuaCard(dua: d, content: content),
              const ListGap(),
            ],
            // Phase 20: sample cards are layout-only and never appear in a
            // production build; there the pending notice above is enough.
            if (duas.isEmpty &&
                content.policy.channel != PublicationChannel.prod)
              for (int n = 1; n <= sampleCount; n++) ...[
                AppListCard(
                  key: ValueKey('dua-sample-$n'),
                  leading: const Icon(AppIcons.duas),
                  title: l10n.duaSampleTitle(n),
                  subtitle: l10n.placeholderSampleLabel,
                  onTap: () =>
                      context.push(AppRoutes.dua(sampleId(category, n))),
                ),
                const ListGap(),
              ],
          ],
        );
      },
    );
  }
}

/// A dua in a list: title, kind, the opening of the Arabic text (two
/// lines, right-to-left).
class DuaCard extends StatelessWidget {
  const DuaCard({
    super.key,
    required this.dua,
    required this.content,
    this.query = '',
  });

  final Dua dua;
  final ContentSnapshot content;

  /// Search words to highlight (dua search); empty: none.
  final String query;

  /// When the search word is not in the title or the Arabic text, the
  /// first other text of the dua that has it (meaning, when to say it,
  /// linked hadith or verse), so the user sees why the dua was found.
  String? _otherMatch(String locale) {
    if (query.trim().isEmpty) return null;
    if (hasQueryMatch(dua.title.pick(locale) ?? '', query) ||
        hasQueryMatch(dua.arabic ?? '', query)) {
      return null;
    }
    const List<String> all = ['so', 'en', 'ar'];
    final List<String> order = [locale, ...all.where((l) => l != locale)];
    final Iterable<String> texts = [
      for (final String l in order) ?content.duaTranslation(dua, l)?.text,
      for (final String l in order) ?dua.context[l],
      for (final String l in order) ?dua.title[l],
      for (final String id in {?dua.arabicEvidenceId, ...dua.evidenceIds})
        if (content.evidence(id) case final Evidence e) ...[
          for (final String l in order) ?content.translation(e, l)?.text,
          ?e.arabic,
          for (final String l in order) ?e.reference[l],
          for (final String l in order) ?e.narrator[l],
          for (final String l in order) ?content.explanation(e)?.text[l],
        ],
    ];
    for (final String t in texts) {
      if (hasQueryMatch(t, query)) return t;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final String? arabic = dua.arabic;
    return AppSurface(
      key: ValueKey('dua-${dua.id}'),
      onTap: () => context.push(AppRoutes.dua(dua.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SvgIconBadge('duas', size: 40),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    QueryText(
                      dua.title.pick(locale) ?? dua.id,
                      query: query,
                      style: t.titleMedium,
                    ),
                    Text(
                      l10n.duaKind(dua.kind ?? ''),
                      style: t.bodySmall!.copyWith(color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
          if (arabic != null && arabic.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            QueryText(
              arabic,
              key: ValueKey('dua-preview-${dua.id}'),
              query: query,
              maxLines: 2,
              focus: true,
              textDirection: TextDirection.rtl,
              style: AppTypography.arabic(size: 20, color: p.primaryText),
            ),
          ],
          if (_otherMatch(locale) case final String match) ...[
            const SizedBox(height: AppSpacing.sm),
            QueryText(
              match,
              key: ValueKey('dua-match-${dua.id}'),
              query: query,
              maxLines: 3,
              focus: true,
              style: t.bodyMedium!.copyWith(color: p.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
