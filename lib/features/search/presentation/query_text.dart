import 'package:flutter/material.dart';

import '../search_index.dart';
import '../search_preview.dart';
import 'search_result_card.dart' show HighlightedText;

/// Normalized terms of [query] (each word with its other spellings), for
/// highlighting.
Set<String> queryTerms(String query) => {
  for (final Set<String> w in SearchIndex.terms(query)) ...w,
};

/// True when [text] contains a word of [query].
bool hasQueryMatch(String text, String query) =>
    query.trim().isNotEmpty &&
    SearchPreview.ranges(text, queryTerms(query)).isNotEmpty;

/// [text] with every word of [query] highlighted (bold on soft gold, as on
/// the Search screen), so the searched word is easy to see in any list
/// (places, duas, terms; owner request). With [focus], a long text starts
/// a little before the first match so the match is visible.
class QueryText extends StatelessWidget {
  const QueryText(
    this.text, {
    super.key,
    required this.query,
    this.style,
    this.maxLines,
    this.textDirection,
    this.focus = false,
  });

  final String text;
  final String query;
  final TextStyle? style;
  final int? maxLines;
  final TextDirection? textDirection;
  final bool focus;

  @override
  Widget build(BuildContext context) {
    String shown = text;
    List<(int, int)> ranges = query.trim().isEmpty
        ? const []
        : SearchPreview.ranges(text, queryTerms(query));
    if (focus && ranges.isNotEmpty && ranges.first.$1 > 60) {
      int start = text.lastIndexOf(' ', ranges.first.$1 - 30);
      if (start < 0) start = ranges.first.$1;
      shown = '…${text.substring(start).trimLeft()}';
      final int shift = text.length - shown.length;
      ranges = [
        for (final (int a, int b) in ranges)
          if (a - shift >= 1) (a - shift, b - shift),
      ];
    }
    Widget w = HighlightedText(
      Snippet(shown, ranges),
      style: style,
      maxLines: maxLines,
    );
    if (textDirection != null) {
      w = Directionality(textDirection: textDirection!, child: w);
    }
    return w;
  }
}
