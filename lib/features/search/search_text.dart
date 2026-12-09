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

  // Code-unit lookups built once (Phase 18): the loop below runs over
  // every character of the content when the search index is built, so it
  // avoids creating a String per character.
  static final Set<int> _droppedUnits = _dropped.codeUnits.toSet();
  static final Map<int, String> _latinUnits = {
    for (final MapEntry<String, String> e in _latin.entries)
      e.key.codeUnitAt(0): e.value,
  };
  static const int _a = 0x61, _e = 0x65, _i = 0x69, _o = 0x6F, _u = 0x75;
  static bool _isVowel(int u) =>
      u == _a || u == _e || u == _i || u == _o || u == _u;

  /// Lower case; Latin accents removed; apostrophes removed; doubled Latin
  /// vowels written once (Dawaaf = Dawaf); Arabic diacritics, tatweel and
  /// Quranic marks removed; alef, yeh, teh marbuta, hamza seats unified.
  static NormalizedText map(String s) => _map(s, true);

  static NormalizedText _map(String s, bool withOrigins) {
    final StringBuffer out = StringBuffer();
    final List<int> origins = [];
    int last = -1;
    void emit(int u, int i) {
      if (_isVowel(u) && u == last) return;
      out.writeCharCode(u);
      if (withOrigins) origins.add(i);
      last = u;
    }

    for (int i = 0; i < s.length; i++) {
      final int c = s.codeUnitAt(i);
      if (_isArabicMark(c) || _droppedUnits.contains(c)) continue;
      if (_arabic[c] case final int a) {
        emit(a, i);
      } else if (c < 0x80) {
        // ASCII fast path: A–Z to lower case, "-" to a space.
        emit(
          c >= 0x41 && c <= 0x5A
              ? c + 0x20
              : c == 0x2D
              ? 0x20
              : c,
          i,
        );
      } else {
        final String lower = String.fromCharCode(c).toLowerCase();
        final String n = _latinUnits[lower.codeUnitAt(0)] ?? lower;
        for (final int u in n.codeUnits) {
          emit(u, i);
        }
      }
    }
    return NormalizedText(out.toString(), origins, s.length);
  }

  /// [map] without the origin table (used to build the index).
  static String normalize(String s) => _map(s, false).text;

  static final RegExp _wordChar = RegExp(r'[\p{L}\p{N}]', unicode: true);
  static final Map<int, bool> _wordCache = {};

  /// Whether code point [c] is a letter or a digit (\p{L} or \p{N}).
  /// ASCII is decided inline; other code points once, then cached.
  static bool _isWordRune(int c) {
    if (c < 0x80) {
      return (c >= 0x30 && c <= 0x39) ||
          (c >= 0x41 && c <= 0x5A) ||
          (c >= 0x61 && c <= 0x7A);
    }
    return _wordCache[c] ??= _wordChar.hasMatch(String.fromCharCode(c));
  }

  /// Words of an already normalized text: maximal runs of letters and
  /// digits. A manual scan (Phase 18) replaces a Unicode RegExp split that
  /// took most of the search index build time; the result is the same
  /// (test/features/search_words_test.dart).
  static List<String> words(String normalized) {
    final List<String> out = [];
    int start = -1;
    int i = 0;
    while (i < normalized.length) {
      int c = normalized.codeUnitAt(i);
      int width = 1;
      if (c >= 0xD800 && c <= 0xDBFF && i + 1 < normalized.length) {
        final int lo = normalized.codeUnitAt(i + 1);
        if (lo >= 0xDC00 && lo <= 0xDFFF) {
          c = 0x10000 + ((c - 0xD800) << 10) + (lo - 0xDC00);
          width = 2;
        }
      }
      if (_isWordRune(c)) {
        if (start < 0) start = i;
      } else if (start >= 0) {
        out.add(normalized.substring(start, i));
        start = -1;
      }
      i += width;
    }
    if (start >= 0) out.add(normalized.substring(start));
    return out;
  }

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
    if (word.length >= 6 && _isLatinWord(word)) {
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

  /// Only a–z (was a RegExp; a code-unit check is cheaper per word).
  static bool _isLatinWord(String w) {
    for (int i = 0; i < w.length; i++) {
      final int c = w.codeUnitAt(i);
      if (c < 0x61 || c > 0x7A) return false;
    }
    return w.isNotEmpty;
  }
}
