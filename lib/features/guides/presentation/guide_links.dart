import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// "More guidance" links shared by the Umrah and Hajj screens: men &
/// women, the glossary and special circumstances, grouped in one card
/// with dividers (a settings-style list) so they read as one set. The
/// evidence and common-mistakes links were removed at the owner's
/// request (each step still shows its own evidence and mistakes).
class GuideMoreLinks extends StatelessWidget {
  const GuideMoreLinks({super.key, required this.ritual});

  /// `umrah` or `hajj` (the screen the links are shown on).
  final String ritual;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final List<Widget> rows = [
      _LinkRow(
        key: const ValueKey('link-audience'),
        icon: AppIcons.audience,
        title: l10n.guidanceMenWomen,
        onTap: () => context.push(AppRoutes.audience),
      ),
      _LinkRow(
        key: const ValueKey('link-glossary'),
        icon: AppIcons.learn,
        title: l10n.glossaryTitle,
        onTap: () => context.push(AppRoutes.glossary),
      ),
      _LinkRow(
        key: const ValueKey('link-special'),
        icon: AppIcons.special,
        title: l10n.specialCircumstances,
        onTap: () => context.push(AppRoutes.special),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.sectionMore),
        AppSurface(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (int i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: AppSpacing.md + 40 + AppSpacing.md,
                    color: p.border,
                  ),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One row of the grouped links: round icon, title, chevron.
class _LinkRow extends StatelessWidget {
  const _LinkRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.listItemMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.primaryContainer,
                  ),
                  child: Icon(
                    icon,
                    size: AppSizes.iconMd,
                    color: p.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Icon(AppIcons.chevron, color: p.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
