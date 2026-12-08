import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';
import 'app_button.dart';

/// Tawaf / Sa'i counter panel from the reference: big "4 / 7", a green
/// minus button and a gold plus button, and a reset button.
/// Stateless: counting, debounce and saving live in the controller (Phase 16).
class CounterPanel extends StatelessWidget {
  const CounterPanel({
    super.key,
    required this.count,
    required this.total,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
  });

  final int count;
  final int total;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AppLocalizations l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: p.goldContainer.withValues(alpha: p.isDark ? 0.12 : 0.7),
            borderRadius: AppRadius.xlAll,
            border: Border.all(color: p.border),
          ),
          child: Column(
            children: [
              Semantics(
                liveRegion: true,
                label:
                    '${l10n.counterValue(count, total)}. '
                    '${l10n.roundsLeft((total - count).clamp(0, total))}',
                excludeSemantics: true,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: FittedBox(
                    child: Text(
                      '$count / $total',
                      style: AppTypography.counter(p.primaryText),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  CounterButton(
                    icon: AppIcons.minus,
                    label: l10n.counterDecrease,
                    background: p.primary,
                    foreground: p.onPrimary,
                    onPressed: onDecrement,
                  ),
                  CounterButton(
                    icon: AppIcons.plus,
                    label: l10n.counterIncrease,
                    background: p.gold,
                    foreground: p.onGold,
                    onPressed: onIncrement,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton.neutral(
          label: l10n.counterReset,
          icon: AppIcons.reset,
          onPressed: onReset,
        ),
      ],
    );
  }
}

/// Big round counter button (72 dp) with haptic feedback.
class CounterButton extends StatelessWidget {
  const CounterButton({
    super.key,
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Material(
          color: enabled ? background : context.palette.surfaceMuted,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: enabled
                ? () {
                    HapticFeedback.mediumImpact();
                    onPressed!();
                  }
                : null,
            child: SizedBox.square(
              dimension: AppSizes.counterButton,
              child: Icon(
                icon,
                size: 40,
                color: enabled ? foreground : context.palette.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two-option toggle ("Tawaf | Sa'i", "Ka hor safarka | Alaabaha").
class AppSegmentedControl extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selectedIndex,
                child: Material(
                  color: i == selectedIndex ? p.primary : Colors.transparent,
                  borderRadius: AppRadius.smAll,
                  child: InkWell(
                    borderRadius: AppRadius.smAll,
                    onTap: () => onChanged(i),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSizes.minTouchTarget,
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: AppSpacing.xs,
                          ),
                          child: Text(
                            labels[i],
                            textAlign: TextAlign.center,
                            style: t.labelMedium!.copyWith(
                              color: i == selectedIndex
                                  ? p.onPrimary
                                  : p.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
