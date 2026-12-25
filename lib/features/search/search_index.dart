import '../../core/content/content_models.dart';
import '../../core/content/content_repository.dart';
import '../../core/content/content_types.dart';
import '../../navigation/app_routes.dart';
import 'search_terms.dart';
import 'search_text.dart';

/// What a search result is.
enum SearchKind { guide, step, ruling, dua, evidence, topic, mistake, page }

/// Search filters (S26) and bookmark filters (S27b).
abstract final class SearchCategory {
  static const String all = 'all';
  static const String hajj = 'hajj';
  static const String umrah = 'umrah';
  static const String duas = 'duas';
  static const String evidence = 'evidence';
  static const String rulings = 'rulings';
  static const String special = 'special';

  static const List<String> filters = [
    all,
    hajj,
    umrah,
    duas,
    evidence,
    rulings,
    special,
  ];
}

/// One searchable text of a document.
class SearchField {
  const SearchField(this.text, {this.quote = false});

  final LocalizedText text;

  /// Quran, hadith, dua wording or their translations: searched, but never
  /// cut into a preview (a cut quotation can change its meaning).
  final bool quote;
}

/// One searchable record, keyed by a stable content ID.
class SearchDoc {
  SearchDoc({
    required this.key,
    required this.kind,
    required this.categories,
    required this.title,
    required this.route,
    this.subtitle = LocalizedText.empty,
    this.fields = const [],
    this.bookmarkable = true,
    this.icon,
    this.draft = false,
  }) {
    final List<String> t = [
      for (final String v in title.values.values) SearchText.normalize(v),
    ];
    _titles = t;
    _titleBases = [for (final String v in t) SearchText.base(v)];
    _titleWords = {
      for (final String v in t)
        for (final String w in SearchText.words(v)) ...SearchText.variants(w),
    };
    final List<String> b = [
      for (final String v in subtitle.values.values) SearchText.normalize(v),
      for (final SearchField f in fields)
        for (final String v in f.text.values.values) SearchText.normalize(v),
    ];
    _body = b.join('\n');
    _bodyWords = {
      for (final String v in b)
        for (final String w in SearchText.words(v)) ...SearchText.variants(w),
    };
  }

  /// `type:id`, the same key bookmarks use (for example `step:umrah_tawaf`).
  final String key;
  final SearchKind kind;
  final Set<String> categories;
  final LocalizedText title;
  final LocalizedText subtitle;
  final List<SearchField> fields;
  final String route;
  final bool bookmarkable;

  /// Name of an icon in assets/icons/home (SvgIconBadge).
  final String? icon;

  /// Not yet approved: shown only in the development channel, with the
  /// draft label.
  final bool draft;

  late final List<String> _titles;
  late final List<String> _titleBases;
  late final Set<String> _titleWords;
  late final int _shortest = _titles.isEmpty
      ? 0
      : _titles.map((t) => t.length).reduce((a, b) => a < b ? a : b);
  late final String _body;
  late final Set<String> _bodyWords;

  // Sorted copies for prefix lookups by binary search (Phase 18): the
  // linear "any word starts with" scan was the slowest part of a query.
  late final List<String> _titleSorted = _titleWords.toList()..sort();
  late final List<String> _bodySorted = _bodyWords.toList()..sort();

  String get id => key.substring(key.indexOf(':') + 1);
}

/// A matching document, its score and the normalized terms that matched
/// (for highlighting).
class SearchHit {
  const SearchHit(this.doc, this.score, this.terms);

  final SearchDoc doc;
  final double score;
  final Set<String> terms;
}

/// A lightweight in-memory index over the content the current build may
/// show (ContentSnapshot visibility: in production only approved records).
/// It is rebuilt from the bundled files on every start, so a content
/// update is always reflected; nothing is stored.
class SearchIndex {
  SearchIndex(List<SearchDoc> docs) : docs = _dedupe(docs) {
    _byKey = {for (final SearchDoc d in this.docs) d.key: d};
  }

  final List<SearchDoc> docs;
  late final Map<String, SearchDoc> _byKey;

  static final Expando<SearchIndex> _cache = Expando('search-index');

  /// The index of [content], built once per loaded snapshot.
  static SearchIndex of(ContentSnapshot content) =>
      _cache[content] ??= SearchIndex(buildDocs(content));

  static List<SearchDoc> _dedupe(List<SearchDoc> docs) {
    final Set<String> seen = {};
    return [
      for (final SearchDoc d in docs)
        if (seen.add(d.key)) d,
    ];
  }

  SearchDoc? doc(String key) => _byKey[key];

  /// Documents for every visible guide, step, ruling, dua, evidence,
  /// guidance topic and common mistake. Hidden records are left out.
  static List<SearchDoc> buildDocs(ContentSnapshot c) {
    final List<SearchDoc> out = [];
    String cat(String ritual) =>
        ritual == 'umrah' ? SearchCategory.umrah : SearchCategory.hajj;

    for (final String ritual in AppRoutes.guidedRituals) {
      final Guide? g = c.guide(ritual);
      if (g == null) continue;
      out.add(
        SearchDoc(
          key: 'guide:$ritual',
          kind: SearchKind.guide,
          categories: {cat(ritual)},
          title: g.title,
          route: ritual == 'umrah'
              ? AppRoutes.umrah
              : AppRoutes.hajjType(ritual.substring('hajj_'.length)),
          bookmarkable: false,
          icon: ritual == 'umrah' ? 'umrah' : 'hajj',
          draft: c.needsLabel(g.review),
        ),
      );
      for (final GuideStep s in c.stepsOf(ritual)) {
        out.add(
          SearchDoc(
            key: 'step:${s.id}',
            kind: SearchKind.step,
            categories: {cat(ritual)},
            title: s.title,
            subtitle: g.title,
            route: AppRoutes.step(s.id),
            icon: ritual == 'umrah' ? 'umrah' : 'hajj',
            draft: c.needsLabel(s.review),
            fields: [
              for (final LocalizedText t in [
                ...s.instructions,
                ...s.actions,
                ...s.warnings,
                s.condition,
                s.location,
                s.orderNote,
              ])
                SearchField(t),
            ],
          ),
        );
        final StepRuling? r = c.rulingForStep(s.id);
        if (r != null) {
          out.add(
            SearchDoc(
              key: 'ruling:${r.id}',
              kind: SearchKind.ruling,
              categories: {SearchCategory.rulings, cat(ritual)},
              title: s.title,
              subtitle: g.title,
              route: AppRoutes.step(s.id),
              icon: 'pillars',
              draft: c.needsLabel(r.review),
              fields: [
                for (final RulingPosition p in r.positions) SearchField(p.note),
              ],
            ),
          );
        }
      }
    }

    for (final Dua d in c.bundle.duas.values) {
      if (c.dua(d.id) == null) continue;
      out.add(
        SearchDoc(
          key: d.bookmarkKey,
          kind: SearchKind.dua,
          categories: {SearchCategory.duas},
          title: d.title,
          route: AppRoutes.dua(d.id),
          icon: 'duas',
          draft: c.needsLabel(d.review),
          fields: [
            SearchField(d.context),
            if (d.arabic != null)
              SearchField(LocalizedText({'ar': d.arabic!}), quote: true),
            for (final MapEntry<String, Translation> t
                in d.translations.entries)
              if (t.value.text != null)
                SearchField(LocalizedText({t.key: t.value.text!}), quote: true),
          ],
        ),
      );
    }

    for (final Evidence e in c.bundle.evidence.values) {
      if (c.evidence(e.id) == null) continue;
      out.add(
        SearchDoc(
          key: 'evidence:${e.id}',
          kind: SearchKind.evidence,
          categories: {SearchCategory.evidence},
          title: e.reference,
          subtitle: e.narrator,
          route: AppRoutes.reference(e.id),
          icon: 'guide',
          draft: c.needsLabel(e.review),
          fields: [
            if (e.arabic != null)
              SearchField(LocalizedText({'ar': e.arabic!}), quote: true),
            for (final MapEntry<String, Translation> t
                in e.translations.entries)
              if (t.value.text != null)
                SearchField(LocalizedText({t.key: t.value.text!}), quote: true),
            if (c.explanation(e) case final Explanation x) SearchField(x.text),
          ],
        ),
      );
    }

    for (final GuidanceSection section in GuidanceSection.values) {
      for (final GuidanceTopic t in c.topicsOf(section)) {
        // Merged into another topic: found through that one.
        if (c.topic(t.id)?.id != t.id) continue;
        final List<GuidanceTopic> merged = c.topicsMergedInto(t.id);
        out.add(
          SearchDoc(
            key: t.bookmarkKey,
            kind: SearchKind.topic,
            categories: {
              for (final GuidanceTopic x in [t, ...merged])
                x.section == GuidanceSection.special
                    ? SearchCategory.special
                    : SearchCategory.rulings,
            },
            title: t.title,
            route: AppRoutes.topic(t.id),
            draft: c.needsLabel(t.review),
            icon: switch (section) {
              GuidanceSection.prohibitions => 'prohibitions',
              GuidanceSection.special => 'tools',
              GuidanceSection.fidya => 'sacrifice',
              _ => 'ihram',
            },
            fields: [
              SearchField(t.summary),
              for (final LocalizedText p in t.points) SearchField(p),
              for (final GuidanceDetail d in t.details) SearchField(d.text),
              for (final RulingPosition p in t.positions) SearchField(p.note),
              for (final LocalizedText w in t.warnings) SearchField(w),
              for (final GuidanceTopic m in merged) ...[
                SearchField(m.title),
                SearchField(m.summary),
                for (final LocalizedText w in m.warnings) SearchField(w),
              ],
            ],
          ),
        );
      }
    }

    for (final Mistake m in c.mistakes()) {
      out.add(
        SearchDoc(
          key: 'mistake:${m.id}',
          kind: SearchKind.mistake,
          categories: {
            if (m.rites.contains('umrah')) SearchCategory.umrah,
            if (m.rites.any((r) => r != 'umrah')) SearchCategory.hajj,
          },
          title: m.mistake,
          route: AppRoutes.mistake(m.id),
          icon: 'mistakes',
          draft: c.needsLabel(m.review),
          fields: [SearchField(m.correct), SearchField(m.explanation)],
        ),
      );
    }
    return out;
  }

  /// Query terms: each word of the query with its other spellings.
  static List<Set<String>> terms(String query) => [
    for (final String w in SearchText.words(SearchText.normalize(query)))
      {
        ...SearchText.variants(w),
        for (final String v in SearchText.variants(w))
          ...SearchTerms.equivalents(v),
      },
  ];

  /// Ranked matches of [query] in [filter], plus [extra] documents (page
  /// names in the current language). Every query word must match.
  List<SearchHit> search(
    String query, {
    String filter = SearchCategory.all,
    List<SearchDoc> extra = const [],
    Iterable<SearchDoc>? within,
  }) {
    final String whole = SearchText.normalize(query).trim();
    final String wholeBase = SearchText.base(whole);
    final List<Set<String>> words = terms(query);
    if (words.isEmpty) return const [];
    final List<SearchHit> hits = [];
    for (final SearchDoc d in [...(within ?? docs), ...extra]) {
      if (filter != SearchCategory.all && !d.categories.contains(filter)) {
        continue;
      }
      double total = 0;
      final Set<String> matched = {};
      bool all = true;
      for (final Set<String> group in words) {
        double best = 0;
        for (final String term in group) {
          final double s = _score(d, term);
          if (s > 0) matched.add(term);
          if (s > best) best = s;
        }
        if (best == 0) {
          all = false;
          break;
        }
        total += best;
      }
      if (!all) continue;
      if (d._titles.contains(whole) || d._titleBases.contains(wholeBase)) {
        total += 1000;
      } else if (d._titles.any((t) => t.startsWith(whole)) ||
          d._titleBases.any((t) => t.startsWith(wholeBase))) {
        total += 200;
      }
      hits.add(SearchHit(d, total, matched));
    }
    hits.sort((a, b) {
      final int s = b.score.compareTo(a.score);
      if (s != 0) return s;
      final int k = a.doc.kind.index.compareTo(b.doc.kind.index);
      if (k != 0) return k;
      // Shorter titles first: "Dawaafka" before "Dawaafka Macsalaamaynta".
      return a.doc._shortest.compareTo(b.doc._shortest);
    });
    return hits;
  }

  /// Whether a word in [sorted] starts with [prefix] (binary search for
  /// the first word not less than [prefix]).
  static bool _hasPrefix(List<String> sorted, String prefix) {
    int lo = 0, hi = sorted.length;
    while (lo < hi) {
      final int mid = (lo + hi) >> 1;
      if (sorted[mid].compareTo(prefix) < 0) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo < sorted.length && sorted[lo].startsWith(prefix);
  }

  static double _score(SearchDoc d, String term) {
    if (d._titleWords.contains(term)) return 100;
    if (_hasPrefix(d._titleSorted, term)) return 60;
    if (term.length >= 4 && d._titles.any((t) => t.contains(term))) return 30;
    if (d._bodyWords.contains(term)) return 20;
    if (_hasPrefix(d._bodySorted, term)) return 10;
    if (term.length >= 4 && d._body.contains(term)) return 5;
    return 0;
  }
}
