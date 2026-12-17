import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/data/asset_paths.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/guide_session_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S04 Home (UI refresh):
///
/// 1. a header with the app mark, the app name and a welcome line;
/// 2. the big Xaj / Cumro cards (the two guides);
/// 3. a wide "Continue reading" card that names the last step read
///    (or offers the Umrah guide before any reading);
/// 4. "Tools": checklist (first, at the owner's request), the Tawaf
///    and Sa'i counters and the offline maps, two per row;
/// 5. "Guides": duas, places and the dhikr counter as one grouped list.
///
/// Guided mode and progress are no longer on Home (owner's request); they
/// stay reachable from Search, the Tools hub and an open guide.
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
        key: const ValueKey('home-map'),
        label: l10n.mapTitle,
        icon: Icons.map_outlined,
        onTap: () => context.push(AppRoutes.placesMap()),
      ),
    ];
    final List<FeatureItem> guides = [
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
      FeatureItem(
        key: const ValueKey('home-dhikr'),
        label: l10n.screenDhikrCounter,
        icon: Icons.touch_app_outlined,
        onTap: () => context.push(AppRoutes.dhikrCounter),
      ),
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
                const SizedBox(height: AppSpacing.lg),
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
                const SizedBox(height: AppSpacing.sm),
                const _ContinueCard(),
                SectionHeader(
                  key: const ValueKey('home-section-tools'),
                  title: l10n.screenTools,
                ),
                FeatureGrid(items: tools, compact: true, evenRows: false),
                SectionHeader(
                  key: const ValueKey('home-section-guides'),
                  title: l10n.homeSectionGuides,
                ),
                _GuideList(items: guides),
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
                      Text(
                        hint,
                        style: t.bodyMedium!.copyWith(
                          color: fg.withValues(alpha: 0.85),
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: fg.withValues(alpha: 0.12),
                          ),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: AppSizes.iconSm,
                            color: fg,
                            textDirection: Directionality.of(context),
                          ),
                        ),
                      ),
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

/// Top of Home: the app mark (Kaaba in a green circle), the app name as a
/// small gold overline and a welcome line. No banner: the Xaj / Cumro
/// artwork right below carries the imagery.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: p.primary),
            child: KaabaIcon(size: 30, bandColor: p.goldContainer),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    context.l10n.appTitle,
                    key: const ValueKey('home-title'),
                    style: t.labelMedium!.copyWith(
                      color: p.goldText,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.homeWelcome,
                  key: const ValueKey('home-welcome'),
                  style: t.headlineSmall!.copyWith(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w700,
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

/// Wide card under the Xaj / Cumro cards: opens the last step read and
/// names it ("Cumrada · Dawaafka"); before any reading it offers the
/// Umrah guide.
class _ContinueCard extends StatelessWidget {
  const _ContinueCard();

  @override
  Widget build(BuildContext context) {
    final GuideSessionController guide = AppScope.of(context).guide;
    return ListenableBuilder(
      listenable: guide,
      builder: (context, _) => ContentBuilder(
        builder: (context, content) {
          final AppLocalizations l10n = context.l10n;
          final AppPalette p = context.palette;
          final TextTheme t = Theme.of(context).textTheme;
          final String locale = Localizations.localeOf(context).languageCode;
          final LearningPosition? learning = guide.learning;
          final (String, GuideStep)? found = learning == null
              ? null
              : content.step(learning.stepId);
          final String subtitle = found == null
              ? l10n.homeContinueStart
              : '${l10n.ritualName(found.$1)} · '
                    '${found.$2.title.pick(locale) ?? found.$2.id}';
          return AppSurface(
            key: const ValueKey('home-continue-reading'),
            semanticLabel: l10n.learningContinue,
            onTap: () => context.push(
              found == null ? AppRoutes.umrah : AppRoutes.step(found.$2.id),
            ),
            radius: AppRadius.xlAll,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Semantics(
              label: subtitle,
              excludeSemantics: true,
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.goldContainer,
                      borderRadius: AppRadius.lgAll,
                    ),
                    child: const AssetSvgIcon('guide'),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.learningContinue, style: t.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodyMedium!.copyWith(color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.primary,
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: p.onPrimary,
                      textDirection: Directionality.of(context),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The Guides section as one grouped card: icon, label, chevron per row,
/// with dividers (same pattern as the links on the guide screens).
class _GuideList extends StatelessWidget {
  const _GuideList({required this.items});

  final List<FeatureItem> items;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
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
              label: items[i].label,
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
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: p.primaryContainer,
                          ),
                          child:
                              items[i].iconWidget ??
                              Icon(
                                items[i].icon,
                                size: AppSizes.iconMd,
                                color: p.featureIcon,
                              ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            items[i].label,
                            style: Theme.of(context).textTheme.titleMedium,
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
