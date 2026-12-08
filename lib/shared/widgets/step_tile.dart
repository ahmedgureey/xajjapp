import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';
import 'app_surface.dart';

enum StepStatus { done, pending }

/// Numbered step row: "01  Miqaatka & Ixraamka  ✓".
class StepTile extends StatelessWidget {
  const StepTile({
    super.key,
    required this.number,
    required this.title,
    this.status = StepStatus.pending,
    this.onTap,
  });

  final int number;
  final String title;
  final StepStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AppLocalizations l10n = context.l10n;
    final bool done = status == StepStatus.done;
    return MergeSemantics(
      child: Semantics(
        label: l10n.stepNumber(number),
        value: done ? l10n.stepDone : l10n.stepNotDone,
        child: AppSurface(
          onTap: onTap,
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.minTouchTarget,
            ),
            child: Row(
              children: [
                StepNumberBadge(number: number),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                done
                    ? Icon(
                        AppIcons.checkCircle,
                        color: p.success,
                        size: AppSizes.iconLg,
                      )
                    : Icon(AppIcons.chevron, color: p.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cream circle with a two-digit step number.
class StepNumberBadge extends StatelessWidget {
  const StepNumberBadge({super.key, required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(
          minWidth: AppSizes.stepBadge,
          minHeight: AppSizes.stepBadge,
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(AppSpacing.xxs),
        decoration: BoxDecoration(
          color: p.badgeBackground,
          shape: BoxShape.circle,
        ),
        child: Text(
          number.toString().padLeft(2, '0'),
          style: Theme.of(context).textTheme.labelMedium!
              .copyWith(color: p.onBadge),
        ),
      ),
    );
  }
}
