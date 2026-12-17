import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import 'app_surface.dart';

/// One entry of the Home feature grid.
class FeatureItem {
  const FeatureItem({
    required this.label,
    required this.onTap,
    this.icon,
    this.iconWidget,
    this.key,
  }) : assert(icon != null || iconWidget != null);

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  /// Custom artwork (e.g. [KaabaIcon]) instead of [icon].
  final Widget? iconWidget;
  final Key? key;
}

/// One Home entry: a white card with a round icon and a label.
///
/// Two shapes:
/// * vertical (icon above the label), used by a grid of 3+ columns;
/// * row (icon at the start, label beside it), used by the compact Home
///   sections (Home refinement) and whenever the grid falls back to one
///   column at very large text.
class FeatureTile extends StatelessWidget {
  const FeatureTile({
    super.key,
    required this.item,
    this.horizontal = false,
    this.width,
    this.labelScale,
    this.dense = false,
  });

  /// Upright tile with a smaller icon circle and less padding (Home's
  /// one-screen layout). Its label breaks into two balanced lines.
  final bool dense;

  /// [text] split into two lines of about the same width, at the space
  /// that keeps the longer line shortest ("Goobaha / la booqdo", not
  /// "Goobaha la / booqdo"), when it does not fit on one line of
  /// [maxWidth]. Unchanged when it fits, has one word, or a balanced
  /// line would still be too wide.
  static String balancedLabel(
    BuildContext context,
    String text,
    TextStyle style,
    double maxWidth,
  ) {
    final List<String> words = text.split(' ');
    if (words.length < 2) return text;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextDirection direction = Directionality.of(context);
    double measure(String s) {
      final TextPainter p = TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final double w = p.width;
      p.dispose();
      return w;
    }

    if (measure(text) <= maxWidth) return text;
    String best = text;
    double bestWidth = double.infinity;
    for (int i = 1; i < words.length; i++) {
      final String a = words.sublist(0, i).join(' ');
      final String b = words.sublist(i).join(' ');
      final double w = math.max(measure(a), measure(b));
      if (w < bestWidth) {
        bestWidth = w;
        best = '$a\n$b';
      }
    }
    return bestWidth <= maxWidth ? best : text;
  }

  /// Tile width set by [FeatureGrid]; lets long words shrink to fit.
  final double? width;

  /// One label scale for the whole grid (Phase 18: tiles used to shrink
  /// long labels each on its own, so label sizes differed between tiles).
  final double? labelScale;

  /// Label style of every tile.
  static TextStyle labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.labelMedium!
          .copyWith(color: context.palette.textPrimary, height: 1.25);

  final FeatureItem item;
  final bool horizontal;

  static const double iconCircle = 56;

  /// Smaller icon circle of a row tile.
  static const double rowIconCircle = 40;

  /// Horizontal padding of a row tile.
  static const double rowPadding = AppSpacing.xs;

  /// Space the label of a row tile gets inside a tile of [width].
  static double rowLabelWidth(double width) =>
      width - 2 * rowPadding - rowIconCircle - AppSpacing.xs;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final double circle = horizontal || dense
        ? rowIconCircle + (dense ? 4 : 0)
        : iconCircle;
    final Widget icon = ExcludeSemantics(
      child: Container(
        width: circle,
        height: circle,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: p.primaryContainer,
        ),
        child:
            item.iconWidget ??
            Icon(item.icon, size: AppSizes.iconLg, color: p.featureIcon),
      ),
    );
    final TextStyle style = labelStyle(context);
    final double? labelWidth = width == null
        ? null
        : horizontal
        ? rowLabelWidth(width!)
        : width! - 2 * AppSpacing.xs;
    final Widget label = WordSafeText(
      dense && labelWidth != null
          ? balancedLabel(
              context,
              item.label,
              style,
              labelWidth / (labelScale ?? 1),
            )
          : item.label,
      style: style,
      textAlign: horizontal ? TextAlign.start : TextAlign.center,
      maxWidth: labelWidth,
      factor: labelScale,
    );

    if (horizontal) {
      return AppSurface(
        onTap: item.onTap,
        semanticLabel: item.label,
        radius: AppRadius.lgAll,
        padding: const EdgeInsets.symmetric(
          horizontal: rowPadding,
          vertical: AppSpacing.sm,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.listItemMinHeight - 2 * AppSpacing.sm,
          ),
          child: Row(
            children: [
              icon,
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: ExcludeSemantics(child: label)),
            ],
          ),
        ),
      );
    }
    return AppSurface(
      onTap: item.onTap,
      semanticLabel: item.label,
      radius: AppRadius.lgAll,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: dense ? AppSpacing.xs + 2 : AppSpacing.sm,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(height: AppSpacing.xs),
          ExcludeSemantics(child: label),
        ],
      ),
    );
  }
}

/// Grid of [FeatureTile]s whose rows size to their tallest tile, so long
/// or translated labels never clip.
///
/// * Default: vertical tiles, three columns on a normal phone, two on a
///   small phone, one at very large text, more on tablets.
/// * [compact]: row tiles, two columns on a phone, one at large text or on
///   a very narrow screen. The column count always divides the number of
///   items (4 items: 4, 2 or 1 columns), so a section never ends with a
///   lone tile, unless [evenRows] is false: then the last row may be
///   partly empty (Home keeps two per row with three tiles).
///
/// [fitLabels] lets several grids share one label size: the scale is
/// computed from these labels instead of only this grid's.
class FeatureGrid extends StatelessWidget {
  const FeatureGrid({
    super.key,
    required this.items,
    this.compact = false,
    this.fitLabels,
    this.evenRows = true,
  });

  final List<FeatureItem> items;
  final bool compact;
  final List<String>? fitLabels;

  /// Compact grids only: reduce the columns until every row is full.
  final bool evenRows;

  /// Narrowest tile, at 100% text, that keeps a word like "Ducooyinka" whole.
  static const double minTileWidth = 104;

  /// Narrowest row tile at 100% text.
  static const double minRowTileWidth = 148;
  static const double gap = AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double min = compact ? minRowTileWidth : minTileWidth;
        int columns = ((width + gap) / (min * scale + gap)).floor().clamp(1, 4);
        if (compact && !evenRows) {
          columns = columns.clamp(1, items.length);
        } else if (compact) {
          while (columns > 1 && items.length % columns != 0) {
            columns--;
          }
        }
        final bool rowTiles = compact || columns == 1;
        final double tileWidth = (width - gap * (columns - 1)) / columns;
        // The smallest scale any label needs, used by every tile.
        final TextStyle style = FeatureTile.labelStyle(context);
        final double labelWidth = rowTiles
            ? FeatureTile.rowLabelWidth(tileWidth)
            : tileWidth - 2 * AppSpacing.xs;
        double labelScale = 1;
        if (columns > 1) {
          for (final String label
              in fitLabels ?? [for (final FeatureItem i in items) i.label]) {
            final double f = WordSafeText.fitFactor(
              context,
              label,
              style,
              labelWidth,
            );
            if (f < labelScale) labelScale = f;
          }
        }
        final List<Widget> rows = [];
        for (int i = 0; i < items.length; i += columns) {
          final List<FeatureItem> row = items.sublist(
            i,
            (i + columns).clamp(0, items.length),
          );
          rows.add(
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int j = 0; j < columns; j++) ...[
                      if (j > 0) const SizedBox(width: gap),
                      SizedBox(
                        width: tileWidth,
                        child: j < row.length
                            ? FeatureTile(
                                key: row[j].key,
                                item: row[j],
                                horizontal: rowTiles,
                                width: tileWidth,
                                labelScale: labelScale,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

/// Text that never breaks inside a word: if the longest word is wider than
/// the space, the font shrinks (down to [minScale]) until it fits. Used for
/// long single-word labels such as "Horumarkayga" in narrow grid tiles.
class WordSafeText extends StatelessWidget {
  const WordSafeText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
    this.maxWidth,
    this.minScale = 0.75,
    this.factor,
  });

  /// Space for the text. Given by the parent instead of measured, so the
  /// widget still works inside IntrinsicHeight rows.
  final double? maxWidth;

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;
  final double minScale;

  /// Fixed scale, set by [FeatureGrid] so every tile uses one size.
  final double? factor;

  /// Scale (minScale…1) at which the longest word of [text] fits
  /// [available].
  static double fitFactor(
    BuildContext context,
    String text,
    TextStyle style,
    double available, {
    double minScale = 0.75,
  }) {
    if (available <= 0) return 1;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextDirection direction = Directionality.of(context);
    double widest = 0;
    for (final String word in text.split(RegExp(r'\s+'))) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    return widest > available ? (available / widest).clamp(minScale, 1.0) : 1;
  }

  @override
  Widget build(BuildContext context) {
    final double? available = maxWidth;
    final double factor =
        this.factor ??
        (available == null
            ? 1
            : fitFactor(context, text, style, available, minScale: minScale));
    return Text(
      text,
      textAlign: textAlign,
      style: factor == 1
          ? style
          : style.copyWith(fontSize: (style.fontSize ?? 14) * factor),
    );
  }
}
