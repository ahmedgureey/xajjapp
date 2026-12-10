import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';
import 'app_surface.dart';

/// Width of the timeline rail (number circle and line).
const double _railWidth = 48;
const double _lineWidth = 2;
const double _circle = 40;

/// The vertical line of the rail. [top] / [bottom] hide the line above or
/// below the middle (first and last rows).
class _Rail extends StatelessWidget {
  const _Rail({this.top = true, this.bottom = true, this.child});

  final bool top;
  final bool bottom;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final Color line = context.palette.borderStrong;
    return SizedBox(
      width: _railWidth,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            children: [
              Expanded(
                child: Container(
                  width: _lineWidth,
                  color: top ? line : Colors.transparent,
                ),
              ),
              Expanded(
                child: Container(
                  width: _lineWidth,
                  color: bottom ? line : Colors.transparent,
                ),
              ),
            ],
          ),
          ?child,
        ],
      ),
    );
  }
}

/// One step of a guide timeline (Hajj types, Umrah): a numbered circle on
/// the rail at the start side and a card with the title and, when the
/// ruling may be shown, a small ruling badge ("Rukun", "Waajib / Rukun").
///
/// Pillars ([highlight]) get a gold circle and a gold card border, so the
/// steps that cannot be skipped stand out at a glance.
class TimelineStepTile extends StatelessWidget {
  const TimelineStepTile({
    super.key,
    required this.number,
    required this.title,
    this.badge,
    this.highlight = false,
    this.first = false,
    this.last = false,
    this.onTap,
  });

  final int number;
  final String title;

  /// Ruling label, from the content data; null hides the badge.
  final String? badge;
  final bool highlight;
  final bool first;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final AppLocalizations l10n = context.l10n;
    final Widget circle = ExcludeSemantics(
      child: Container(
        width: _circle,
        height: _circle,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: highlight ? p.gold : p.surface,
          border: Border.all(
            color: highlight ? p.gold : p.borderStrong,
            width: _lineWidth,
          ),
        ),
        child: Text(
          '$number',
          style: t.labelLarge!.copyWith(
            color: highlight ? p.onGold : p.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        label: l10n.stepNumber(number),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Rail(top: !first, bottom: !last, child: circle),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                  child: AppSurface(
                    onTap: onTap,
                    borderColor: highlight ? p.gold : null,
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.xs,
                      AppSpacing.sm,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSizes.minTouchTarget,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: t.titleMedium),
                                if (badge != null) ...[
                                  const SizedBox(height: AppSpacing.xxs),
                                  _RulingBadge(
                                    text: badge!,
                                    highlight: highlight,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Icon(
                            AppIcons.chevron,
                            color: highlight ? p.goldText : p.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RulingBadge extends StatelessWidget {
  const _RulingBadge({required this.text, required this.highlight});

  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: highlight ? p.goldContainer : p.primaryContainer,
        borderRadius: AppRadius.smAll,
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium!.copyWith(
          color: highlight ? p.onGoldContainer : p.onPrimaryContainer,
        ),
      ),
    );
  }
}

/// Day / place heading inside a timeline, on the same rail as the steps:
/// the place / day title and the day under it. [title] is left out when it would
/// only repeat the step below it.
class TimelineSectionLabel extends StatelessWidget {
  const TimelineSectionLabel({
    super.key,
    this.title,
    this.day,
    this.first = false,
  });

  final String? title;
  final String? day;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Rail(
            top: !first,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.background,
                border: Border.all(color: p.borderStrong, width: _lineWidth),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                top: first ? AppSpacing.xxs : AppSpacing.md,
                bottom: AppSpacing.xxs,
              ),
              child: Semantics(
                header: true,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null) Text(title!, style: t.titleSmall),
                    if (day != null)
                      Text(
                        day!,
                        style: t.labelLarge!.copyWith(color: p.goldText),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
