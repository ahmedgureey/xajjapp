import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/data/asset_json_loader.dart';
import 'package:xajjapp/features/search/search_index.dart';
import 'package:xajjapp/features/search/search_preview.dart';
import 'package:xajjapp/features/search/search_terms.dart';
import 'package:xajjapp/features/search/search_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('normalization (matching only)', () {
    test('Latin: case, accents, apostrophes, doubled vowels', () {
      expect(SearchText.normalize('DAWAAF'), 'dawaf');
      expect(SearchText.normalize("Sa'i"), 'sai');
      expect(SearchText.normalize('Tamattu’'), 'tamattu');
      expect(SearchText.normalize('Ixraam'), SearchText.normalize('ixram'));
      expect(SearchText.normalize('Ṭawāf'), 'tawaf');
    });

    test('Arabic: diacritics, tatweel, alef forms, teh marbuta, hamza', () {
      expect(SearchText.normalize('الطَّوَافُ'), 'الطواف');
      expect(SearchText.normalize('طـــواف'), 'طواف');
      expect(SearchText.normalize('إحرام'), SearchText.normalize('احرام'));
      expect(SearchText.normalize('عمرة'), SearchText.normalize('عمره'));
      expect(SearchText.normalize('منى'), SearchText.normalize('مني'));
    });

    test('the original text is never changed', () {
      const String verse = 'إِنَّ الصَّفَا وَالْمَرْوَةَ';
      final String copy = String.fromCharCodes(verse.codeUnits);
      SearchText.map(verse);
      expect(verse, copy);
    });

    test('article and Somali endings give a base form', () {
      expect(SearchText.variants('الطواف'), contains('طواف'));
      expect(SearchText.variants('dawafka'), contains('dawaf'));
      expect(SearchText.variants('sai'), ['sai']);
    });

    test('spelling groups connect the three languages', () {
      final Set<String> tawaf = SearchTerms.equivalents('tawaf');
      expect(tawaf, containsAll(['dawaf', 'طواف']));
      expect(SearchTerms.equivalents('طواف'), contains('tawaf'));
      expect(SearchTerms.equivalents('dawa'), contains('tawaf')); // partial
      expect(SearchTerms.equivalents('zzzz'), isEmpty);
    });

    test('highlights map back to the original Arabic', () {
      const String text = 'ثُمَّ الطَّوَافُ بِالْبَيْتِ';
      final List<(int, int)> r = SearchPreview.ranges(text, {'طواف'});
      expect(r, hasLength(1));
      expect(text.substring(r.single.$1, r.single.$2), 'طَّوَافُ');
    });
  });

  group('index on the bundled content (development channel)', () {
    late ContentSnapshot dev;
    late SearchIndex index;

    setUpAll(() async {
      dev = await ContentRepository(
        AssetJsonLoader(),
        channel: PublicationChannel.dev,
      ).load();
      index = SearchIndex.of(dev);
    });

    test('Tawaf, Dawaaf, طواف and الطَّوَافُ find the same step first', () {
      for (final String q in [
        'Tawaf',
        'Dawaaf',
        'dawaafka',
        'طواف',
        'الطَّوَافُ',
      ]) {
        final List<SearchHit> hits = index.search(q);
        expect(hits.first.doc.key, 'step:umrah_tawaf', reason: q);
      }
    });

    test('Somali, English and Arabic queries reach the same topic', () {
      for (final String q in ['caado', 'menstruation', 'حيض', 'xayd']) {
        final Iterable<String> keys = index.search(q).map((h) => h.doc.key);
        expect(keys, contains('topic:women_menstruation'), reason: q);
      }
    });

    test('partial words match; unknown words do not', () {
      expect(
        index.search('muzdal').map((h) => h.doc.key),
        contains('step:tamattu_muzdalifah'),
      );
      expect(index.search('qqqqzz'), isEmpty);
      expect(index.search('   '), isEmpty);
    });

    test('every word of the query must match', () {
      final List<SearchHit> both = index.search('dawaaf macsalaamaynta');
      expect(both, isNotEmpty);
      for (final SearchHit h in both) {
        expect(h.doc.key, isNot('step:umrah_tawaf'));
      }
    });

    test('exact titles rank above partial and body matches', () {
      final List<SearchHit> hits = index.search('Saciga');
      expect(hits.first.doc.key, 'step:umrah_sai');
      expect(hits.first.score, greaterThan(hits.last.score));
    });

    test('the reviewed Somali spellings and the old ones both match', () {
      for (final String q in ['Sacyiga', 'Saciga', 'sai']) {
        expect(
          index.search(q).map((h) => h.doc.key),
          contains('step:umrah_sai'),
          reason: q,
        );
      }
      expect(index.search('Samsam'), isNotEmpty);
      expect(
        index.search('Samsam').map((h) => h.doc.key).toSet(),
        index.search('zamzam').map((h) => h.doc.key).toSet(),
      );
    });

    test('category filters keep only their records', () {
      for (final String f in SearchCategory.filters.skip(1)) {
        for (final SearchHit h in index.search('dawaaf', filter: f)) {
          expect(h.doc.categories, contains(f));
        }
      }
      expect(
        index
            .search('talbiyah', filter: SearchCategory.duas)
            .map((h) => h.doc.kind),
        everyElement(SearchKind.dua),
      );
      expect(
        index
            .search('ihram', filter: SearchCategory.evidence)
            .every((h) => h.doc.kind == SearchKind.evidence),
        isTrue,
      );
    });

    test('stable keys, no duplicates, all record types present', () {
      final List<String> keys = [for (final SearchDoc d in index.docs) d.key];
      expect(keys.toSet().length, keys.length);
      expect(
        index.docs.map((d) => d.kind).toSet(),
        containsAll([
          SearchKind.guide,
          SearchKind.step,
          SearchKind.ruling,
          SearchKind.dua,
          SearchKind.evidence,
          SearchKind.topic,
          SearchKind.mistake,
        ]),
      );
      expect(index.doc('step:umrah_tawaf')!.route, '/step/umrah_tawaf');
      expect(
        index.doc('mistake:mis_tawaf_direction')!.route,
        '/mistake/mis_tawaf_direction',
      );
      // Hajj Tamattu', Qiraan and Ifraad and Umrah are all indexed.
      for (final String g in AppRitualsForTest.all) {
        expect(index.doc('guide:$g'), isNotNull, reason: g);
      }
    });

    test('quoted religious text is searched but never cut into a preview', () {
      final List<SearchHit> hits = index.search(
        'الصفا',
        filter: SearchCategory.evidence,
      );
      expect(hits, isNotEmpty);
      final SearchHit h = hits.first;
      expect(SearchPreview.matchedInQuote(h.doc, h.terms), isTrue);
      final Snippet? p = SearchPreview.preview(h.doc, 'so', h.terms);
      if (p != null) {
        for (final SearchField f in h.doc.fields.where((f) => f.quote)) {
          for (final String v in f.text.values.values) {
            expect(v.contains(p.text) && p.text.length < v.length, isFalse);
          }
        }
      }
    });

    test('previews are short and highlight the match', () {
      final SearchHit h = index.search('idtibaac').first;
      final Snippet p = SearchPreview.preview(h.doc, 'so', h.terms)!;
      expect(p.text.length, lessThanOrEqualTo(SearchPreview.maxLength + 4));
      expect(p.ranges, isNotEmpty);
      expect(
        SearchText.normalize(
          p.text.substring(p.ranges.first.$1, p.ranges.first.$2),
        ),
        contains('idtibac'),
      );
    });

    test('draft records are marked as draft', () {
      expect(index.doc('step:umrah_tawaf')!.draft, isTrue);
    });

    test('performance on this machine (printed for the report)', () {
      final Stopwatch sw = Stopwatch()..start();
      final SearchIndex fresh = SearchIndex(SearchIndex.buildDocs(dev));
      final int buildMs = sw.elapsedMilliseconds;
      const List<String> queries = [
        'tawaf',
        'dawaaf',
        'طواف',
        'ihram',
        'caado',
        'muzdal',
        'talbiyah',
        'sacrifice',
        'حلق',
        'qqqq',
      ];
      fresh.search('warm up');
      sw.reset();
      const int rounds = 20;
      for (int i = 0; i < rounds; i++) {
        for (final String q in queries) {
          fresh.search(q);
        }
      }
      final double avgMs =
          sw.elapsedMicroseconds / (rounds * queries.length) / 1000;
      // ignore: avoid_print
      print(
        'PERF docs=${fresh.docs.length} build=${buildMs}ms '
        'avgQuery=${avgMs.toStringAsFixed(2)}ms',
      );
      expect(buildMs, lessThan(2000));
      expect(avgMs, lessThan(100));
    });
  });

  test('production: draft content is not indexed at all', () async {
    final ContentSnapshot prod = await ContentRepository(
      AssetJsonLoader(),
      channel: PublicationChannel.prod,
    ).load();
    final SearchIndex index = SearchIndex.of(prod);
    expect(index.docs, isEmpty);
    expect(index.search('tawaf'), isEmpty);
  });
}

abstract final class AppRitualsForTest {
  static const List<String> all = [
    'hajj_tamattu',
    'hajj_qiran',
    'hajj_ifrad',
    'umrah',
  ];
}
