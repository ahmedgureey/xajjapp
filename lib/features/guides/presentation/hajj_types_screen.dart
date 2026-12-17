import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import 'guide_links.dart';

/// S07 Hajj guide: a green header card that says what to do here, the
/// three types (Tamattu', Qiraan, Ifraad) with their Arabic names and how
/// many steps each has, the comparison in a gold card, then the shared
/// guidance links. Layout only: no ruling or step text here.
class HajjTypesScreen extends StatelessWidget {
  const HajjTypesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S07',
      title: l10n.hajjGuideTitle,
      children: [
        const PendingNotice.content(),
        const _HajjHero(),
        const SizedBox(height: AppSpacing.md),
        ContentBuilder(
          builder: (context, content) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final String type in AppRoutes.hajjTypes) ...[
                AppListCard(
                  key: ValueKey('hajj-type-$type'),
                  leading: const _KaabaBadge(),
                  title: l10n.hajjTypeTitle(type),
                  subtitle: l10n.hajjTypeArabic(type),
                  badge: switch (content.stepsOf('hajj_$type').length) {
                    0 => null,
                    final int n => _CountPill(l10n.stepCount(n)),
                  },
                  onTap: () => context.push(AppRoutes.hajjType(type)),
                ),
                const ListGap(),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        const _CompareCard(),
        const GuideMoreLinks(ritual: 'hajj'),
      ],
    );
  }
}

/// Green header card: what this screen is for, in one sentence.
class _HajjHero extends StatelessWidget {
  const _HajjHero();

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final AppLocalizations l10n = context.l10n;
    return AppSurface(
      key: const ValueKey('hajj-hero'),
      color: p.primary,
      borderColor: p.primary,
      radius: AppRadius.xlAll,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.onPrimary.withValues(alpha: 0.14),
            ),
            child: KaabaIcon(size: 38, bandColor: p.goldContainer),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.screenHajjTypes,
                    style: t.titleLarge!.copyWith(color: p.onPrimary),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.hajjHeroBody,
                  style: t.bodyMedium!.copyWith(
                    color: p.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The Kaaba in a soft green circle, the leading mark of each Hajj type.
class _KaabaBadge extends StatelessWidget {
  const _KaabaBadge();

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: p.primaryContainer,
      ),
      child: KaabaIcon(size: AppSizes.iconLg, bandColor: p.gold),
    );
  }
}

/// Small rounded label, e.g. "19 tallaabo".
class _CountPill extends StatelessWidget {
  const _CountPill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: 2,
          ),
          child: Text(
            text,
            style: Theme.of(context).textTheme.labelMedium!
                .copyWith(color: p.onPrimaryContainer),
          ),
        ),
      ),
    );
  }
}

/// The comparison of the three types, set apart in gold.
class _CompareCard extends StatelessWidget {
  const _CompareCard();

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final AppLocalizations l10n = context.l10n;
    return AppSurface(
      key: const ValueKey('link-compare'),
      onTap: () => context.push(AppRoutes.hajjCompare),
      color: p.goldContainer,
      borderColor: p.gold.withValues(alpha: 0.45),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: p.surface),
            child: Icon(
              Icons.compare_arrows_rounded,
              size: AppSizes.iconLg,
              color: p.goldText,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.hajjCompareTitle,
                  style: t.titleMedium!.copyWith(color: p.onGoldContainer),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.hajjCompareHint,
                  style: t.bodyMedium!.copyWith(
                    color: p.onGoldContainer.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          Icon(AppIcons.chevron, color: p.onGoldContainer),
        ],
      ),
    );
  }
}
