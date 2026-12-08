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

/// White card with a round icon and a label under it (Home grid).
///
/// When the grid falls back to one column (very large text), the tile
/// switches to a row: icon at the start, label beside it.
class FeatureTile extends StatelessWidget {
  const FeatureTile({super.key, required this.item, this.horizontal = false});

  final FeatureItem item;
  final bool horizontal;

  static const double iconCircle = 56;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final Widget icon = ExcludeSemantics(
      child: Container(
        width: iconCircle,
        height: iconCircle,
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
    final Text label = Text(
      item.label,
      textAlign: horizontal ? TextAlign.start : TextAlign.center,
      style: Theme.of(context).textTheme.labelMedium!
          .copyWith(color: p.textPrimary, height: 1.25),
    );

    return AppSurface(
      onTap: item.onTap,
      semanticLabel: item.label,
      radius: AppRadius.lgAll,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      child: horizontal
          ? Row(
              children: [
                icon,
                const SizedBox(width: AppSpacing.md),
                Expanded(child: ExcludeSemantics(child: label)),
              ],
            )
          : Column(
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

/// Grid of [FeatureTile]s. Three columns on a normal phone, two on a small
/// phone, one at very large text; more on tablets. Rows size to their
/// tallest tile, so long or translated labels never clip.
class FeatureGrid extends StatelessWidget {
  const FeatureGrid({super.key, required this.items});

  final List<FeatureItem> items;

  /// Narrowest tile, at 100% text, that keeps a word like "Ducooyinka" whole.
  static const double minTileWidth = 104;
  static const double gap = AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final int columns = ((width + gap) / (minTileWidth * scale + gap))
            .floor()
            .clamp(1, 4);
        final double tileWidth = (width - gap * (columns - 1)) / columns;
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
                                horizontal: columns == 1,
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
