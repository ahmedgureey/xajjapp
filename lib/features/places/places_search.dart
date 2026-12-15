import 'places_models.dart';

/// Lower-cases and strips Arabic diacritics and transliteration marks,
/// so "Qubaa", "quba" and "قُباء" all match.
String normalizeForSearch(String s) => s
    .toLowerCase()
    // Vowel marks, Quranic marks and tatweel.
    .replaceAll(
      RegExp(
        '[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u08D3-\u08FF\u0640]',
      ),
      '',
    )
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي')
    // Punctuation (Arabic and Latin) counts as a space.
    .replaceAll(RegExp(r'[.,;:!?"“”«»()\[\]،؛؟…]'), ' ')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .replaceAll(RegExp(r"['’ʿʾ\-]"), '')
    .replaceAll(RegExp('[āáà]'), 'a')
    .replaceAll(RegExp('[īí]'), 'i')
    .replaceAll(RegExp('[ūú]'), 'u');

/// True when [query] matches a name of [place] in any language.
bool placeMatches(Place place, String query) {
  final String q = normalizeForSearch(query.trim());
  if (q.isEmpty) return true;
  return place.names.values.values.any(
    (n) => normalizeForSearch(n).contains(q),
  );
}

/// True when every word of [query] is somewhere in [texts] (any order).
bool textMatchesAll(Iterable<String> texts, String query) {
  final List<String> words = normalizeForSearch(query)
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return false;
  final String all = normalizeForSearch(texts.join(' '));
  return words.every(all.contains);
}
