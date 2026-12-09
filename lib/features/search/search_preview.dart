import 'search_index.dart';
import 'search_text.dart';

/// A short piece of original text with the ranges to highlight.
class Snippet {
  const Snippet(this.text, [this.ranges = const []]);

  final String text;
  final List<(int, int)> ranges;
}

/// Previews and highlights for search results. Works on the original text;
/// normalization is only used to find where the terms are.
abstract final class SearchPreview {
  static const int maxLength = 140;

  /// Ranges of [original] that match any of [terms] (normalized).
  static List<(int, int)> ranges(String original, Iterable<String> terms) {
    final NormalizedText n = SearchText.map(original);
    final List<(int, int)> found = [];
    for (final String term in terms) {
      if (term.isEmpty) continue;
      int from = 0;
      while (true) {
        final int i = n.text.indexOf(term, from);
        if (i < 0) break;
        found.add(n.originalRange(i, i + term.length));
        from = i + term.length;
      }
    }
    found.sort((a, b) => a.$1.compareTo(b.$1));
    final List<(int, int)> merged = [];
    for (final (int, int) r in found) {
      if (merged.isNotEmpty && r.$1 <= merged.last.$2) {
        final (int, int) last = merged.removeLast();
        merged.add((last.$1, r.$2 > last.$2 ? r.$2 : last.$2));
      } else {
        merged.add(r);
      }
    }
    return merged;
  }

  /// Title of [doc] in [locale] with highlights.
  static Snippet title(SearchDoc doc, String locale, Set<String> terms) {
    final String t = doc.title.pick(locale) ?? doc.id;
    return Snippet(t, ranges(t, terms));
  }

  /// A short preview: the first non-quoted text of [doc] (in [locale]) that
  /// contains a term, cut around it at word boundaries; else the start of
  /// the first text. Quran, hadith and dua wording is never cut: when the
  /// match is only there, null is returned and [matchedInQuote] says so.
  static Snippet? preview(SearchDoc doc, String locale, Set<String> terms) {
    String? first;
    for (final SearchField f in doc.fields) {
      if (f.quote) continue;
      final String? text = f.text.pick(locale);
      if (text == null || text.trim().isEmpty) continue;
      first ??= text;
      final List<(int, int)> r = ranges(text, terms);
      if (r.isNotEmpty) return _cut(text, r);
    }
    return first == null ? null : _cut(first, const []);
  }

  /// Did a term match only in quoted religious text?
  static bool matchedInQuote(SearchDoc doc, Set<String> terms) {
    for (final SearchField f in doc.fields) {
      if (!f.quote) continue;
      for (final String v in f.text.values.values) {
        final String n = SearchText.normalize(v);
        if (terms.any((t) => t.isNotEmpty && n.contains(t))) return true;
      }
    }
    return false;
  }

  static Snippet _cut(String text, List<(int, int)> r) {
    if (text.length <= maxLength) return Snippet(text, r);
    final int at = r.isEmpty ? 0 : r.first.$1;
    int start = at - 40 < 0 ? 0 : at - 40;
    int end = start + maxLength > text.length ? text.length : start + maxLength;
    if (start > 0) {
      final int space = text.indexOf(' ', start);
      if (space >= 0 && space < at) start = space + 1;
    }
    if (end < text.length) {
      final int space = text.lastIndexOf(' ', end);
      if (space > start) end = space;
    }
    final String prefix = start > 0 ? '… ' : '';
    final String suffix = end < text.length ? ' …' : '';
    final int shift = prefix.length - start;
    return Snippet('$prefix${text.substring(start, end)}$suffix', [
      for (final (int a, int b) in r)
        if (a >= start && b <= end) (a + shift, b + shift),
    ]);
  }
}
