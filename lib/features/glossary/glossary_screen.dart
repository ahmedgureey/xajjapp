import 'package:flutter/material.dart';

import '../../core/content/content_issue.dart';
import '../../core/content/content_models.dart';
import '../../core/content/content_types.dart';
import '../../core/state/app_scope.dart';
import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/widgets.dart';
import '../places/places_search.dart' show normalizeForSearch;
import '../search/presentation/query_text.dart';

/// One Hajj / Umrah term with a short explanation
/// (`assets/data/glossary.json`).
class GlossaryTerm {
  const GlossaryTerm({
    required this.id,
    required this.term,
    required this.meaning,
    required this.review,
  });

  final String id;
  final LocalizedText term;
  final LocalizedText meaning;
  final Review review;

  static const String asset = 'assets/data/glossary.json';

  static List<GlossaryTerm> parse(Map<String, Object?> file) {
    final JsonReader r = JsonReader('glossary', <ContentIssue>[]);
    return [
      for (final Object? m in (file['records'] as List?) ?? const [])
        if (m is Map<String, Object?>)
          GlossaryTerm(
            id: m['id'] as String? ?? '?',
            term: r.text(m, 'term'),
            meaning: r.text(m, 'meaning'),
            review: Review.read(r, m['review'], m['id'] as String? ?? '?'),
          ),
    ];
  }
}

/// S26 "Macnaha ereyada": short explanations of fiqh terms (dam, fidya,
/// ixsaar …), with a search field (owner request).
class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key});

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  Future<List<GlossaryTerm>>? _terms;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _terms ??= AppScope.of(context).jsonLoader
        .loadObject(GlossaryTerm.asset)
        .then(GlossaryTerm.parse);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return ContentBuilder(
      builder: (context, content) => FutureBuilder<List<GlossaryTerm>>(
        future: _terms,
        builder: (context, snap) {
          final List<GlossaryTerm> visible = [
            for (final GlossaryTerm t in snap.data ?? const <GlossaryTerm>[])
              if (content.policy.isVisible(t.review)) t,
          ];
          final List<String> words = normalizeForSearch(_query)
              .split(RegExp(r'\s+'))
              .where((w) => w.isNotEmpty)
              .toList();
          final List<GlossaryTerm> shown = [
            for (final GlossaryTerm t in visible)
              if (words.every(
                normalizeForSearch(
                  [
                    ...t.term.values.values,
                    ...t.meaning.values.values,
                  ].join(' '),
                ).contains,
              ))
                t,
          ];
          return AppScrollPage(
            screenId: 'S26',
            title: l10n.glossaryTitle,
            children: [
              // The intro card gives way to results while searching.
              if (_query.trim().isEmpty)
                PageHero(
                  icon: AppIcons.learn,
                  text: l10n.pageHeroBody('glossary'),
                ),
              AppSearchField(
                key: const ValueKey('glossary-search'),
                hint: l10n.glossarySearchHint,
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: AppSpacing.md),
              if (snap.hasData && visible.isEmpty)
                const PendingNotice.content()
              else if (visible.any((t) => content.needsLabel(t.review)))
                const DraftContentNotice(),
              const SizedBox(height: AppSpacing.sm),
              if (snap.hasData && visible.isNotEmpty && shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Text(
                    l10n.glossaryEmpty,
                    key: const ValueKey('glossary-empty'),
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final GlossaryTerm t in shown) ...[
                _TermCard(term: t, locale: locale, query: _query),
                const ListGap(),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TermCard extends StatelessWidget {
  const _TermCard({
    required this.term,
    required this.locale,
    required this.query,
  });

  final GlossaryTerm term;
  final String locale;
  final String query;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    return AppSurface(
      key: ValueKey('glossary-${term.id}'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          QueryText(
            term.term.pick(locale) ?? '',
            query: query,
            style: t.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          QueryText(
            term.meaning.pick(locale) ?? '',
            query: query,
            style: t.bodyMedium,
          ),
        ],
      ),
    );
  }
}
