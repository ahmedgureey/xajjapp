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
/// 5. "Guides": duas, places and the dhikr counter in one row.
///
/// Home never scrolls (owner's request): everything fits on one screen,
/// and on a small phone or with large text the whole page is scaled
/// down to fit instead.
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
            // Never scrolls (owner's request): the content is laid out at
            // the screen's width and, when it is taller than the screen
            // (small phone, large text), scaled down to fit.
            child: LayoutBuilder(
              builder: (context, box) => SizedBox(
                key: const ValueKey('home-screen'),
                height: box.maxHeight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: box.maxWidth,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.screen,
                        AppSpacing.xs,
                        AppSpacing.screen,
                        AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _HomeHeader(),
                          const SizedBox(height: AppSpacing.sm),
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
                          FeatureGrid(
                            items: tools,
                            compact: true,
                            evenRows: false,
                          ),
                          SectionHeader(
                            key: const ValueKey('home-section-guides'),
                            title: l10n.homeSectionGuides,
                          ),
                          _TileRow(items: guides),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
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
  static const double artHeight = 76;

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
                  // Centred crop: keeps Jabal al-Rahmah's peak and the
                  // whole Kaaba in view at the shorter artwork height.
                  alignment: Alignment.center,
                  excludeFromSemantics: true,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.sm,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and arrow on one line, to keep the card short.
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              label,
                              style: t.headlineSmall!.copyWith(
                                color: fg,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            width: 30,
                            height: 30,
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
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hint,
                        style: t.bodyMedium!.copyWith(
                          color: fg.withValues(alpha: 0.85),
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

/// Top of Home, one line: the app mark (Kaaba in a green circle) and the
/// app name. Kept short (owner's request) so more of Home fits on the
/// first screen; the Xaj / Cumro artwork right below carries the imagery.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: p.primary),
            child: KaabaIcon(size: 24, bandColor: p.goldContainer),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                context.l10n.appTitle,
                key: const ValueKey('home-title'),
                style: t.titleLarge!.copyWith(
                  color: p.textPrimary,
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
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
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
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

/// The Guides section as one row of three upright tiles (icon above the
/// label), so the whole of Home fits on one phone screen. All three
/// labels share one size; a long word shrinks rather than breaks.
class _TileRow extends StatelessWidget {
  const _TileRow({required this.items});

  final List<FeatureItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double gap = FeatureGrid.gap;
        final double width =
            (constraints.maxWidth - gap * (items.length - 1)) / items.length;
        final TextStyle style = FeatureTile.labelStyle(context);
        double scale = 1;
        for (final FeatureItem i in items) {
          final double f = WordSafeText.fitFactor(
            context,
            i.label,
            style,
            width - 2 * AppSpacing.xs,
          );
          if (f < scale) scale = f;
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int j = 0; j < items.length; j++) ...[
                if (j > 0) const SizedBox(width: gap),
                Expanded(
                  child: FeatureTile(
                    key: items[j].key,
                    item: items[j],
                    width: width,
                    labelScale: scale,
                    dense: true,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
