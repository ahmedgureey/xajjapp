import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import 'app_surface.dart';
import 'kaaba_icon.dart';

enum RitualTileTone { green, gold }

/// The large Xaj / Cumro tiles of the dashboard.
class RitualTile extends StatelessWidget {
  const RitualTile({
    super.key,
    required this.label,
    required this.onTap,
    this.tone = RitualTileTone.green,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final RitualTileTone tone;

  /// Defaults to [KaabaIcon].
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final bool green = tone == RitualTileTone.green;
    final Color bg = green ? p.primary : p.goldContainer;
    final Color fg = green ? p.onPrimary : p.onGoldContainer;
    return AppSurface(
      onTap: onTap,
      color: bg,
      borderColor: green ? bg : p.border,
      radius: AppRadius.xlAll,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSizes.ritualTileMinHeight - 2 * AppSpacing.md,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon ??
                KaabaIcon(
                  size: 44,
                  bandColor: green ? p.goldContainer : p.gold,
                ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall!
                  .copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small square shortcut tile under the ritual tiles (Barasho, Ducooyin …).
class ShortcutTile extends StatelessWidget {
  const ShortcutTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return AppSurface(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.iconLg, color: p.primaryText),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall!
                .copyWith(color: p.textPrimary),
          ),
        ],
      ),
    );
  }
}
