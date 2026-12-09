// Content pipeline timings (Phase 18).
//
// Measures, on the test machine (Dart VM, JIT), the work the app does
// when it first needs content: decode every bundled JSON file, parse the
// bundle, build the validated snapshot, build the search index and run
// queries. Device timings (AOT, slower CPU) differ; these numbers are for
// before/after comparison on the same machine only. Run with
//   flutter test test/performance/content_benchmark_test.dart
// The bounds are generous: they catch a large regression, not noise.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/features/search/search_index.dart';

const int runs = 11;

int median(List<int> v) => (v..sort())[v.length ~/ 2];
int fastest(List<int> v) => (v..sort()).first;

void main() {
  test('content pipeline timings', () {
    final Map<String, String> raw = {
      for (final String n in [...ContentFiles.all, ContentFiles.homeHero])
        n: File(ContentFiles.path(n)).readAsStringSync(),
    };
    final int bytes = raw.values.fold(0, (a, s) => a + s.length);
    final Map<String, List<int>> t = {
      'decode': [],
      'parse': [],
      'snapshot': [],
      'index': [],
      'query': [],
    };
    const List<String> queries = [
      'dawaaf',
      'sacyi',
      'ihram',
      'arafah',
      'talbiyah',
      'الطواف',
      'Muzdalifah',
      'women',
      'hady',
      'farewell',
    ];
    late int hits;
    for (int i = 0; i < runs; i++) {
      final Stopwatch sw = Stopwatch()..start();
      final Map<String, Object?> files = {
        for (final MapEntry<String, String> e in raw.entries)
          e.key: jsonDecode(e.value),
      };
      t['decode']!.add(sw.elapsedMicroseconds);
      sw.reset();
      final ContentBundle bundle = ContentBundle.parse(files);
      t['parse']!.add(sw.elapsedMicroseconds);
      sw.reset();
      final ContentSnapshot snap = ContentSnapshot.build(
        bundle,
        PublicationChannel.dev,
      );
      t['snapshot']!.add(sw.elapsedMicroseconds);
      sw.reset();
      final SearchIndex index = SearchIndex(SearchIndex.buildDocs(snap));
      t['index']!.add(sw.elapsedMicroseconds);
      sw.reset();
      hits = 0;
      for (final String q in queries) {
        hits += index.search(q).length;
      }
      t['query']!.add(sw.elapsedMicroseconds ~/ queries.length);
    }
    final Map<String, int> f = {
      for (final MapEntry<String, List<int>> e in t.entries)
        e.key: fastest(e.value),
    };
    final Map<String, int> m = {
      for (final MapEntry<String, List<int>> e in t.entries)
        e.key: median(e.value),
    };
    // ignore: avoid_print
    print(
      'content ${(bytes / 1024).round()} KiB · median of $runs runs (µs): '
      'decode ${m['decode']} · parse ${m['parse']} · '
      'snapshot+validate ${m['snapshot']} · search index ${m['index']} · '
      'one query ${m['query']} · hits $hits',
    );
    // ignore: avoid_print
    print(
      'fastest of $runs runs (µs): decode ${f['decode']} · '
      'parse ${f['parse']} · snapshot+validate ${f['snapshot']} · '
      'search index ${f['index']} · one query ${f['query']}',
    );
    expect(hits, greaterThan(0));
    expect(m['decode']! + m['parse']! + m['snapshot']!, lessThan(2000000));
    expect(m['query']!, lessThan(100000));
  });
}
