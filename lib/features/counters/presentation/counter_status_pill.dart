import 'package:flutter/material.dart';

import '../../../core/state/counter_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';

/// A small status pill for a counter session in a list: "3 / 7" while
/// counting, a check when done. Nothing for a session not started, so a
/// list of untouched steps stays clean instead of repeating "Not started".
class CounterStatusPill extends StatelessWidget {
  const CounterStatusPill({super.key, required this.session});

  final CounterSession session;

  /// The pill, or null when there is nothing to show.
  static Widget? of(CounterSession session, {Key? key}) =>
      session.status == CounterStatus.notStarted
      ? null
      : CounterStatusPill(key: key, session: session);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final bool done = session.status == CounterStatus.complete;
    final Color bg = done ? p.successContainer : p.goldContainer;
    final Color fg = done ? p.success : p.onGoldContainer;
    final String text = done
        ? l10n.counterCompleteShort
        : l10n.counterFraction(session.count, CounterController.total);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadius.pillAll,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                done ? AppIcons.checkCircle : Icons.timelapse_rounded,
                size: AppSizes.iconSm,
                color: fg,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                text,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
