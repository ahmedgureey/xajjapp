import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../search_index.dart';
import '../search_preview.dart';

/// Text with highlighted ranges: bold on a soft gold background, so the
/// match is visible without relying on colour alone.
class HighlightedText extends StatelessWidget {
  const HighlightedText(this.snippet, {super.key, this.style, this.maxLines});

  final Snippet snippet;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextStyle hi = TextStyle(
      fontWeight: FontWeight.w700,
      backgroundColor: p.goldContainer,
      color: p.onGoldContainer,
    );
    final String text = snippet.text;
    final List<InlineSpan> spans = [];
    int at = 0;
    for (final (int a, int b) in snippet.ranges) {
      if (a < at || b > text.length || a >= b) continue;
      if (a > at) spans.add(TextSpan(text: text.substring(at, a)));
      spans.add(TextSpan(text: text.substring(a, b), style: hi));
      at = b;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

/// One search result (S26) or saved item (S27b): category icon, title with
/// highlighted terms, type and category, short preview, bookmark action.
class SearchResultCard extends StatelessWidget {
  const SearchResultCard({
    super.key,
    required this.doc,
    required this.title,
    required this.onTap,
    this.preview,
    this.inQuote = false,
    this.draft = false,
    this.trailing,
  });

  final SearchDoc doc;
  final Snippet title;
  final Snippet? preview;

  /// The match is in the wording of a verse, hadith or dua (not cut into a
  /// preview).
  final bool inQuote;
  final bool draft;
  final VoidCallback onTap;

  /// Replaces the bookmark button (S27b uses a remove button).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String kind = l10n.searchKind(doc.kind.name);
    final String meta = [
      kind,
      for (final String c in SearchCategory.filters)
        if (doc.categories.contains(c)) l10n.searchFilter(c),
    ].join(' · ');
    return AppSurface(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: AppRadius.lgAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: doc.icon == null
                    ? const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(Icons.article_outlined),
                      )
                    : SvgIconBadge(doc.icon!),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  button: true,
                  label: l10n.searchResultLabel(kind, title.text),
                  excludeSemantics: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HighlightedText(title, style: t.titleMedium),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        meta,
                        style: t.bodySmall!.copyWith(color: p.goldText),
                      ),
                      if (preview != null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        HighlightedText(
                          preview!,
                          style: t.bodyMedium!.copyWith(color: p.textSecondary),
                        ),
                      ],
                      if (inQuote &&
                          (preview == null || preview!.ranges.isEmpty)) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.searchMatchInText,
                          style: t.bodySmall!.copyWith(
                            fontStyle: FontStyle.italic,
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                      if (draft) ...[
                        const SizedBox(height: AppSpacing.xs),
                        const ReviewStatusLabel(),
                      ],
                    ],
                  ),
                ),
              ),
              if (trailing != null)
                trailing!
              else if (doc.bookmarkable)
                BookmarkButton(
                  key: ValueKey('bookmark-toggle-${doc.key}'),
                  bookmarkKey: doc.key,
                )
              else
                const SizedBox(width: AppSpacing.xs),
            ],
          ),
        ),
      ),
    );
  }
}
