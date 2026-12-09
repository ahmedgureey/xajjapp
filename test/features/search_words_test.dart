import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/features/search/search_text.dart';

/// The Phase 18 word scanner must split exactly like the Unicode RegExp
/// it replaced.
List<String> reference(String s) => [
  for (final String w in s.split(RegExp(r'[^\p{L}\p{N}]+', unicode: true)))
    if (w.isNotEmpty) w,
];

void main() {
  test('matches the RegExp split on samples', () {
    for (final String s in [
      '',
      '   ',
      'dawaaf-ka sa i',
      'الطَّوَافُ، وَالسَّعْيُ (٧) 7x',
      'Tamattu’ — Qiran / Ifrad; 2:158',
      'é ñ ḥ 𝐀b 😀 x',
    ]) {
      final String n = SearchText.normalize(s);
      expect(SearchText.words(n), reference(n), reason: s);
    }
  });

  test('matches the RegExp split on every bundled content file', () {
    for (final String name in ContentFiles.all) {
      final String raw = File(ContentFiles.path(name)).readAsStringSync();
      final String n = SearchText.normalize(jsonEncode(jsonDecode(raw)));
      expect(SearchText.words(n), reference(n), reason: name);
    }
  });
}
