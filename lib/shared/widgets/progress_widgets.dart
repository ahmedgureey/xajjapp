import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';

int _percent(int done, int total) =>
    total <= 0 ? 0 : ((done / total) * 100).round().clamp(0, 100);

/// "Horumarka: 3 / 14 (21%)" with a linear bar.
class ProgressHeader extends StatelessWidget {
  const ProgressHeader({super.key, required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final int percent = _percent(done, total);
    final String label = context.l10n.progressLabel(done, total, percent);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: AppRadius.pillAll,
            child: LinearProgressIndicator(
              value: total <= 0 ? 0 : done / total,
            ),
          ),
        ],
      ),
    );
  }
}

enum ProgressTone { green, gold }

/// Circular progress ("Xaj 21%", "3 / 14") from the progress screen.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.label,
    required this.done,
    required this.total,
    this.tone = ProgressTone.green,
    this.size = 128,
  });

  final String label;
  final int done;
  final int total;
  final ProgressTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final int percent = _percent(done, total);
    final Color color = tone == ProgressTone.green ? p.success : p.gold;
    final AppLocalizations l10n = context.l10n;
    return Semantics(
      label: l10n.progressRingSemantics(label, percent, done, total),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: total <= 0 ? 0 : done / total,
                    strokeWidth: 10,
                    color: color,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: FittedBox(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(label, style: t.titleMedium),
                        Text(l10n.percentValue(percent), style: t.titleLarge),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '$done / $total',
            style: t.titleMedium!.copyWith(color: p.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Onboarding page dots.
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Semantics(
      label: context.l10n.pageIndicator(current + 1, count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < count; i++)
            Container(
              width: i == current ? 10 : 8,
              height: i == current ? 10 : 8,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == current ? p.primary : p.borderStrong,
              ),
            ),
        ],
      ),
    );
  }
}
