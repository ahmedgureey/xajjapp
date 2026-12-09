import 'package:flutter/material.dart';

import '../../../core/state/counter_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';

/// Which session the counter is on, with "Change".
class CounterContextBar extends StatelessWidget {
  const CounterContextBar({
    super.key,
    required this.ref,
    required this.title,
    required this.onChange,
  });

  final CounterRef ref;
  final String title;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      key: const ValueKey('counter-context'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: ref.isPractice ? p.goldContainer : p.surfaceMuted,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                color: ref.isPractice ? p.onGoldContainer : p.textPrimary,
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('counter-change'),
            style: TextButton.styleFrom(
              minimumSize: const Size(AppSizes.minTouchTarget, 48),
            ),
            onPressed: onChange,
            child: Text(context.l10n.counterChange),
          ),
        ],
      ),
    );
  }
}

/// Large circular progress with "count / 7" in the middle. The number is
/// always laid out left to right so "3 / 7" reads the same in Arabic.
class CounterRing extends StatelessWidget {
  const CounterRing({
    super.key,
    required this.count,
    required this.total,
    required this.remaining,
  });

  final int count;
  final int total;
  final String remaining;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AppLocalizations l10n = context.l10n;
    final bool complete = count >= total;
    return Semantics(
      key: const ValueKey('counter-ring'),
      liveRegion: true,
      label: [l10n.counterValue(count, total), remaining].join(', '),
      excludeSemantics: true,
      child: Center(
        child: SizedBox.square(
          dimension: 216,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  value: count / total,
                  strokeWidth: 14,
                  strokeCap: StrokeCap.round,
                  color: complete ? p.success : p.primary,
                  backgroundColor: p.surfaceMuted,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (complete)
                      Icon(
                        AppIcons.checkCircle,
                        key: const ValueKey('counter-complete'),
                        color: p.success,
                        size: 32,
                      ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: FittedBox(
                        child: Text(
                          l10n.counterFraction(count, total),
                          key: const ValueKey('counter-value'),
                          style: AppTypography.counter(
                            complete ? p.success : p.primaryText,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      remaining,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Schematic of the Sa'i course: Safa on the left, Marwah on the right,
/// the pilgrim's position highlighted and an arrow to where they walk
/// next. Never mirrored in Arabic, so the picture stays the same.
class SaiTrack extends StatelessWidget {
  const SaiTrack({super.key, required this.position, required this.complete});

  final SaiPlace position;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AppLocalizations l10n = context.l10n;
    Widget end(SaiPlace place) {
      final bool here = place == position;
      return Container(
        key: ValueKey('sai-end-${place.name}${here ? '-here' : ''}'),
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: here ? p.primary : p.surfaceMuted,
          borderRadius: AppRadius.mdAll,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l10n.saiPlace(place.name),
            style: Theme.of(context).textTheme.titleMedium!
                .copyWith(color: here ? p.onPrimary : p.textPrimary),
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          key: const ValueKey('sai-track'),
          children: [
            Expanded(flex: 2, child: end(SaiPlace.safa)),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(child: Divider(color: p.border, thickness: 3)),
                    if (!complete)
                      Icon(
                        position == SaiPlace.safa
                            ? Icons.arrow_forward_rounded
                            : Icons.arrow_back_rounded,
                        key: ValueKey(
                          'sai-arrow-${position == SaiPlace.safa ? 'to-marwah' : 'to-safa'}',
                        ),
                        color: p.gold,
                        size: 36,
                      ),
                    Expanded(child: Divider(color: p.border, thickness: 3)),
                  ],
                ),
              ),
            ),
            Expanded(flex: 2, child: end(SaiPlace.marwah)),
          ],
        ),
      ),
    );
  }
}

/// The seven passages: number, direction, done or not.
class SaiPassageList extends StatelessWidget {
  const SaiPassageList({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AppLocalizations l10n = context.l10n;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (int n = 1; n <= CounterController.total; n++)
            _passage(context, p, l10n, n),
        ],
      ),
    );
  }

  Widget _passage(
    BuildContext context,
    AppPalette p,
    AppLocalizations l10n,
    int n,
  ) {
    final (SaiPlace from, SaiPlace to) = SaiCourse.passage(n);
    final bool done = n <= count;
    final bool current = n == count + 1;
    return Semantics(
      label:
          '${l10n.counterSaiPassage(n, l10n.saiPlace(from.name), l10n.saiPlace(to.name))}'
          '${done ? '. ${l10n.stepDone}' : ''}',
      excludeSemantics: true,
      child: Container(
        key: ValueKey(
          'sai-passage-$n${done
              ? '-done'
              : current
              ? '-current'
              : ''}',
        ),
        constraints: const BoxConstraints(minWidth: 40, minHeight: 52),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxs,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: done ? p.success : p.surface,
          borderRadius: AppRadius.smAll,
          border: Border.all(
            color: current ? p.primary : p.border,
            width: current ? 2.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$n',
              style: Theme.of(context).textTheme.labelLarge!
                  .copyWith(color: done ? p.onSuccess : p.textPrimary),
            ),
            Icon(
              from == SaiPlace.safa
                  ? Icons.arrow_forward_rounded
                  : Icons.arrow_back_rounded,
              size: 18,
              color: done ? p.onSuccess : p.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Decrease, the large "+" and Undo, within thumb reach.
class CounterControls extends StatelessWidget {
  const CounterControls({
    super.key,
    required this.increaseLabel,
    required this.decreaseLabel,
    required this.onIncrement,
    required this.onDecrement,
    required this.onUndo,
  });

  final String increaseLabel;
  final String decreaseLabel;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AppLocalizations l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _RoundButton(
          key: const ValueKey('counter-decrement'),
          icon: AppIcons.minus,
          label: decreaseLabel,
          size: 64,
          background: p.primary,
          foreground: p.onPrimary,
          onPressed: onDecrement,
        ),
        _RoundButton(
          key: const ValueKey('counter-increment'),
          icon: AppIcons.plus,
          label: increaseLabel,
          size: 128,
          background: p.gold,
          foreground: p.onGold,
          onPressed: onIncrement,
        ),
        _RoundButton(
          key: const ValueKey('counter-undo'),
          icon: Icons.undo_rounded,
          label: l10n.counterUndo,
          size: 64,
          background: p.surfaceMuted,
          foreground: p.textPrimary,
          onPressed: onUndo,
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.size,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final double size;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final bool enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Material(
          color: enabled ? background : p.surfaceMuted,
          shape: const CircleBorder(),
          elevation: enabled && size > 100 ? 3 : 0,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Icon(
                icon,
                size: size * 0.45,
                color: enabled
                    ? foreground
                    : p.textSecondary.withValues(alpha: 0.6),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Vibration (on by default) and sound (off by default).
class CounterFeedbackSettings extends StatelessWidget {
  const CounterFeedbackSettings({super.key, required this.counters});

  final CounterController counters;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Material(
      type: MaterialType.transparency,
      child: ExpansionTile(
        key: const ValueKey('counter-feedback'),
        tilePadding: EdgeInsets.zero,
        minTileHeight: 56,
        leading: Icon(AppIcons.settings, color: context.palette.goldText),
        title: Text(l10n.counterFeedback),
        children: [
          SwitchListTile(
            key: const ValueKey('counter-vibrate'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.counterVibrate),
            value: counters.vibrate,
            onChanged: counters.setVibrate,
          ),
          SwitchListTile(
            key: const ValueKey('counter-sound'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.counterSound),
            subtitle: Text(l10n.counterSoundHint),
            value: counters.sound,
            onChanged: counters.setSound,
          ),
        ],
      ),
    );
  }
}
