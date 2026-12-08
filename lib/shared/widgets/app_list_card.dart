import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import 'app_surface.dart';

/// Card row used for option lists: Hajj types, language choice, learning
/// modes, miqat list, settings, bookmarks, search results.
///
/// Layout: [leading] · title / subtitle / description · trailing chevron
/// (or a check when [selected]). Text wraps; nothing is clipped.
class AppListCard extends StatelessWidget {
  const AppListCard({
    super.key,
    required this.title,
    this.subtitle,
    this.description,
    this.leading,
    this.onTap,
    this.selected = false,
    this.showChevron = true,
    this.trailing,
    this.titleLocale,
    this.isSingleChoice = false,
    this.badge,
  });

  /// Small widget under the text, e.g. a "Coming soon" pill. Placed in the
  /// text column (not at the end) so it never squeezes the title.
  final Widget? badge;

  final String title;

  /// Second line, e.g. the Arabic name "(التمتع)". Rendered with natural direction.
  final String? subtitle;
  final String? description;
  final Widget? leading;
  final VoidCallback? onTap;

  /// Selected rows are filled green (language picker in the reference).
  final bool selected;
  final bool showChevron;
  final Widget? trailing;

  /// Language of [title] when it differs from the UI language (e.g. the
  /// Arabic name "العربية" in a Somali list), for correct shaping and
  /// screen-reader pronunciation.
  final Locale? titleLocale;

  /// Part of a pick-one list (language, theme): screen readers announce
  /// the row as selected or not selected.
  final bool isSingleChoice;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final Color fg = selected ? p.onPrimary : p.textPrimary;
    final Color fgSecondary = selected ? p.onPrimary : p.textSecondary;

    return AppSurface(
      onTap: onTap,
      semanticSelected: isSingleChoice ? selected : null,
      inMutuallyExclusiveGroup: isSingleChoice ? true : null,
      color: selected ? p.primary : null,
      borderColor: selected ? p.primary : null,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSizes.listItemMinHeight - 2 * AppSpacing.sm,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              IconTheme.merge(
                data: IconThemeData(
                  color: selected ? p.onPrimary : p.primaryText,
                ),
                child: leading!,
              ),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    locale: titleLocale,
                    style: t.titleMedium!.copyWith(color: fg),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: t.bodyMedium!.copyWith(color: fgSecondary),
                    ),
                  if (description != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      description!,
                      style: t.bodyMedium!.copyWith(color: fgSecondary),
                    ),
                  ],
                  if (badge != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    badge!,
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            trailing ??
                (selected
                    ? Icon(AppIcons.check, color: p.onPrimary)
                    : showChevron && onTap != null
                    ? Icon(AppIcons.chevron, color: p.textSecondary)
                    : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }
}

/// Round icon container used as [AppListCard.leading] (learning-mode cards).
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.size = 56,
    this.filled = true,
  });

  final IconData icon;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? p.primary : p.goldContainer,
      ),
      child: Icon(
        icon,
        color: filled ? p.onPrimary : p.goldText,
        size: size * 0.5,
      ),
    );
  }
}
