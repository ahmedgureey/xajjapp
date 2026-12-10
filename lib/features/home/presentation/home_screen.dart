import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/asset_paths.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S04 Home (Home refinement, after Phase 06):
///
/// 1. the app name and the search entry;
/// 2. the big Xaj / Cumro cards (the two guides);
/// 3. "Tools": checklist (first, at the owner's request), the Tawaf and
///    Sa'i counters and progress;
/// 4. "Guides": guided mode, learning mode, duas and places.
///
/// The old single "Quick access" grid of nine equal tiles mixed tools,
/// modes and resources, and its "Tools" tile only repeated four entries
/// already on Home; it is gone (the Tools hub is still reachable from
/// Search). The verse header, "Continue" and "Choose a mode" stay removed
/// (owner's request after Phase 20). Every entry opens a real route.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    final List<FeatureItem> tools = [
      FeatureItem(
        key: const ValueKey('home-checklist'),
        label: l10n.screenChecklist,
        iconWidget: const AssetSvgIcon('checklist'),
        onTap: () => context.push(AppRoutes.checklist),
      ),
      FeatureItem(
        key: const ValueKey('home-tawaf'),
        label: l10n.screenTawafCounter,
        iconWidget: const AssetSvgIcon('tawaf_counter'),
        onTap: () => context.push(AppRoutes.tawafCounter),
      ),
      FeatureItem(
        key: const ValueKey('home-sai'),
        label: l10n.screenSaiCounter,
        iconWidget: const AssetSvgIcon('sai_counter'),
        onTap: () => context.push(AppRoutes.saiCounter),
      ),
      FeatureItem(
        key: const ValueKey('home-progress'),
        label: l10n.screenProgress,
        iconWidget: const AssetSvgIcon('progress'),
        onTap: () => context.push(AppRoutes.progress),
      ),
    ];
    final List<FeatureItem> guides = [
      FeatureItem(
        key: const ValueKey('home-mode-guided'),
        label: l10n.modeGuided,
        iconWidget: const AssetSvgIcon('miqat'),
        onTap: () => context.push(AppRoutes.guidedMode),
      ),
      FeatureItem(
        key: const ValueKey('home-mode-learning'),
        label: l10n.modeLearning,
        iconWidget: const AssetSvgIcon('guide'),
        onTap: () => context.push(AppRoutes.guides),
      ),
      FeatureItem(
        key: const ValueKey('home-duas'),
        label: l10n.screenDuas,
        iconWidget: const AssetSvgIcon('duas'),
        onTap: () => context.push(AppRoutes.duas),
      ),
      FeatureItem(
        key: const ValueKey('home-places'),
        label: l10n.placesTitle,
        iconWidget: const AssetSvgIcon('places'),
        onTap: () => context.push(AppRoutes.places),
      ),
    ];
    // Both sections share one label size.
    final List<String> labels = [
      for (final FeatureItem i in [...tools, ...guides]) i.label,
    ];

    return Scaffold(
      key: const ValueKey('screen-S04'),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ListView(
              key: const ValueKey('home-screen'),
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.xl,
              ),
              children: [
                const _HomeHeader(),
                const SizedBox(height: AppSpacing.sm),
                const _HomeSearchEntry(),
                const SizedBox(height: AppSpacing.md),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _RitualCard(
                          key: const ValueKey('home-hajj'),
                          label: l10n.homeCardHajj,
                          hint: l10n.homeCardHajjHint,
                          scene: 'hajj_scene',
                          gold: false,
                          onTap: () => context.push(AppRoutes.hajj),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _RitualCard(
                          key: const ValueKey('home-umrah'),
                          label: l10n.homeCardUmrah,
                          hint: l10n.homeCardUmrahHint,
                          scene: 'umrah_scene',
                          gold: true,
                          onTap: () => context.push(AppRoutes.umrah),
                        ),
                      ),
                    ],
                  ),
                ),
                SectionHeader(
                  key: const ValueKey('home-section-tools'),
                  title: l10n.screenTools,
                ),
                FeatureGrid(items: tools, compact: true, fitLabels: labels),
                SectionHeader(
                  key: const ValueKey('home-section-guides'),
                  title: l10n.homeSectionGuides,
                ),
                FeatureGrid(items: guides, compact: true, fitLabels: labels),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Big card for Xaj / Cumro (Phase 18 refinement): the original
/// illustration (bundled SVG, not a photo) fully visible on top, the label
/// on a solid band below: green for Xaj, gold for Cumro, as in the design
/// reference. No gradient over the artwork, so the Kaaba and Arafat stay
/// visible, and the text contrast comes from tested palette pairs.
///
/// The picture is never mirrored in Arabic: the Umrah scene shows the
/// counter-clockwise direction of Tawaf.
class _RitualCard extends StatelessWidget {
  const _RitualCard({
    super.key,
    required this.label,
    required this.hint,
    required this.scene,
    required this.gold,
    required this.onTap,
  });

  final String label;
  final String hint;
  final String scene;
  final bool gold;
  final VoidCallback onTap;

  /// Height of the artwork band at 100% text (the label band grows).
  static const double artHeight = 112;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final Color band = gold ? p.goldContainer : p.primary;
    final Color fg = gold ? p.onGoldContainer : p.onPrimary;
    return Semantics(
      button: true,
      label: label,
      hint: hint,
      excludeSemantics: true,
      child: Material(
        color: band,
        borderRadius: AppRadius.xlAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: artHeight,
                child: SvgPicture.asset(
                  AssetPaths.homeImage(scene),
                  fit: BoxFit.cover,
                  // The subject (Kaaba, Jabal al-Rahmah) is in the lower
                  // part of each scene.
                  alignment: Alignment.bottomCenter,
                  excludeFromSemantics: true,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: t.headlineSmall!.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(hint, style: t.bodyMedium!.copyWith(color: fg)),
                    ],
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

/// Opens the Search tab (Phase 15): a compact field-like button.
class _HomeSearchEntry extends StatelessWidget {
  const _HomeSearchEntry();

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final String hint = context.l10n.searchHint;
    return Semantics(
      button: true,
      label: context.l10n.screenSearch,
      excludeSemantics: true,
      child: AppSurface(
        key: const ValueKey('home-search'),
        padding: EdgeInsets.zero,
        child: InkWell(
          borderRadius: AppRadius.lgAll,
          onTap: () {
            final StatefulNavigationShellState? shell =
                StatefulNavigationShell.maybeOf(context);
            if (shell != null) {
              shell.goBranch(1);
            } else {
              context.go(AppRoutes.search);
            }
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.minTouchTarget + AppSpacing.xs,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Icon(AppIcons.search, color: p.textSecondary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      hint,
                      style: Theme.of(context).textTheme.bodyLarge!
                          .copyWith(color: p.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// App name at the top of Home (Home refinement): tells the pilgrim where
/// they are without a banner. No icon: the Xaj / Cumro artwork right below
/// already carries the imagery.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
      child: Semantics(
        header: true,
        child: Text(
          context.l10n.appTitle,
          key: const ValueKey('home-title'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
