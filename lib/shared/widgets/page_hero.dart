import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import 'app_surface.dart';

/// Green intro card at the top of a hub or list screen: an icon in a
/// soft circle and one sentence saying what the screen is for. The app
/// bar already shows the title, so the card does not repeat it.
///
/// Same look as the header card of the Hajj guide, so the screens read
/// as one family.
class PageHero extends StatelessWidget {
  const PageHero({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.md),
      child: AppSurface(
        key: const ValueKey('page-hero'),
        color: p.primary,
        borderColor: p.primary,
        radius: AppRadius.xlAll,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.onPrimary.withValues(alpha: 0.14),
              ),
              child: Icon(icon, size: AppSizes.iconMd, color: p.goldContainer),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium!
                    .copyWith(color: p.onPrimary.withValues(alpha: 0.92)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One row of a [LinkGroup].
class LinkGroupItem {
  const LinkGroupItem({
    required this.title,
    required this.onTap,
    this.icon,
    this.leading,
    this.subtitle,
    this.key,
  }) : assert(icon != null || leading != null);

  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  /// Shown in a soft green circle; or give [leading] for a custom mark.
  final IconData? icon;
  final Widget? leading;
  final Key? key;
}

/// Links grouped in one card with dividers (a settings-style list), so a
/// short set of related entries reads as one block instead of loose
/// cards.
class LinkGroup extends StatelessWidget {
  const LinkGroup({super.key, required this.items});

  final List<LinkGroupItem> items;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return AppSurface(
      padding: EdgeInsets.zero,
      radius: AppRadius.xlAll,
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: AppSpacing.md + 44 + AppSpacing.md,
                color: p.border,
              ),
            Semantics(
              key: items[i].key,
              button: true,
              label: items[i].title,
              hint: items[i].subtitle,
              excludeSemantics: true,
              child: InkWell(
                onTap: items[i].onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.listItemMinHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        items[i].leading ??
                            Container(
                              width: 44,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: p.primaryContainer,
                              ),
                              child: Icon(
                                items[i].icon,
                                size: AppSizes.iconMd,
                                color: p.featureIcon,
                              ),
                            ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(items[i].title, style: t.titleMedium),
                              if (items[i].subtitle != null)
                                Text(
                                  items[i].subtitle!,
                                  style: t.bodySmall!.copyWith(
                                    color: p.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(AppIcons.chevron, color: p.textSecondary),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
