/// Text normalization for offline search (Phase 15).
///
/// Used for MATCHING ONLY: the original text, Arabic religious text
/// included, is never changed or shown in normalized form. Every
/// normalized character keeps the index of the original character it came
/// from, so matches can be highlighted in the original text.
library;

/// A normalized string and, for each of its characters, the index of the
/// original character it came from.
class NormalizedText {
  const NormalizedText(this.text, this.origins, this.originalLength);

  final String text;
  final List<int> origins;
  final int originalLength;

  /// Original [start, end) range of the normalized range [start, end).
  (int, int) originalRange(int start, int end) =>
      (origins[start], end >= origins.length ? originalLength : origins[end]);
}

abstract final class SearchText {
  static const int _alef = 0x0627;
  static const int _yeh = 0x064A;
  static const int _heh = 0x0647;
  static const int _waw = 0x0648;

  static final Map<int, int> _arabic = {
    0x0623: _alef, // أ
    0x0625: _alef, // إ
    0x0622: _alef, // آ
    0x0671: _alef, // ٱ
    0x0649: _yeh, // ى
    0x0626: _yeh, // ئ
    0x0629: _heh, // ة
    0x0624: _waw, // ؤ
  };

  static bool _isArabicMark(int c) =>
      (c >= 0x064B && c <= 0x065F) || // harakat, tanween, shadda, sukun
      c == 0x0670 || // superscript alef
      c == 0x0640 || // tatweel
      (c >= 0x06D6 && c <= 0x06ED) || // Quranic annotation marks
      (c >= 0x08D3 && c <= 0x08FF);

  static const Map<String, String> _latin = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'ā': 'a', //
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e', //
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i', //
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ō': 'o', //
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u', //
    'ç': 'c', 'ñ': 'n', 'ḥ': 'h', 'ṣ': 's', 'ḍ': 'd', 'ṭ': 't', 'ẓ': 'z',
  };

  /// Apostrophes and ayn/hamza signs in transliteration (Sa'i, Tamattu').
  static const String _dropped = "'’‘`ʿʾ";
  static const String _vowels = 'aeiou';

  /// Lower case; Latin accents removed; apostrophes removed; doubled Latin
  /// vowels written once (Dawaaf = Dawaf); Arabic diacritics, tatweel and
  /// Quranic marks removed; alef, yeh, teh marbuta, hamza seats unified.
  static NormalizedText map(String s) {
    final StringBuffer out = StringBuffer();
    final List<int> origins = [];
    int last = -1;
    for (int i = 0; i < s.length; i++) {
      final int c = s.codeUnitAt(i);
      if (_isArabicMark(c)) continue;
      final String ch = String.fromCharCode(c);
      if (_dropped.contains(ch)) continue;
      String n;
      if (_arabic[c] case final int a) {
        n = String.fromCharCode(a);
      } else {
        final String lower = ch.toLowerCase();
        n = _latin[lower] ?? (ch == '-' ? ' ' : lower);
      }
      for (final int u in n.codeUnits) {
        if (_vowels.contains(String.fromCharCode(u)) && u == last) continue;
        out.writeCharCode(u);
        origins.add(i);
        last = u;
      }
    }
    return NormalizedText(out.toString(), origins, s.length);
  }

  static String normalize(String s) => map(s).text;

  static final RegExp _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  /// Words of an already normalized text.
  static List<String> words(String normalized) => [
    for (final String w in normalized.split(_separators))
      if (w.isNotEmpty) w,
  ];

  /// [word] and its base form: for Arabic without a leading article
  /// (ال، وال، بال، فال، كال، لل), so الطواف also matches طواف; for Somali
  /// without the definite ending (-ka, -ga, -ta, -da, -ha, -ku, -gu), so
  /// Dawaafka also matches Dawaaf.
  static Iterable<String> variants(String word) sync* {
    yield word;
    for (final String p in const ['وال', 'بال', 'فال', 'كال', 'ال', 'لل']) {
      if (word.length > p.length + 1 && word.startsWith(p)) {
        yield word.substring(p.length);
        return;
      }
    }
    if (word.length >= 6 && _latinWord.hasMatch(word)) {
      for (final String e in const ['ka', 'ga', 'ta', 'da', 'ha', 'ku', 'gu']) {
        if (word.endsWith(e)) {
          yield word.substring(0, word.length - 2);
          return;
        }
      }
    }
  }

  /// Every word of a normalized text in its base form (see [variants]).
  static String base(String normalized) =>
      words(normalized).map((w) => variants(w).last).join(' ');

  static final RegExp _latinWord = RegExp(r'^[a-z]+$');
}
