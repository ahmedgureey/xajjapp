import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/asset_paths.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S04 Home: verse header card, feature grid, progress banner.
///
/// Layout and verse requested by the project owner on 2026-12-08. The grid
/// entries are the same as the Phase 02/04 Home links.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;

    final List<FeatureItem> features = [
      FeatureItem(
        key: const ValueKey('home-guides'),
        label: l10n.screenGuides,
        icon: AppIcons.learn,
        onTap: () => context.push(AppRoutes.guides),
      ),
      FeatureItem(
        key: const ValueKey('home-umrah'),
        label: l10n.screenUmrah,
        iconWidget: KaabaIcon(size: AppSizes.iconLg, bandColor: p.gold),
        onTap: () => context.push(AppRoutes.umrah),
      ),
      FeatureItem(
        key: const ValueKey('home-hajj'),
        label: l10n.screenHajj,
        icon: AppIcons.hajj,
        onTap: () => context.push(AppRoutes.hajj),
      ),
      FeatureItem(
        key: const ValueKey('home-duas'),
        label: l10n.screenDuas,
        icon: AppIcons.duas,
        onTap: () => context.push(AppRoutes.duas),
      ),
      FeatureItem(
        key: const ValueKey('home-tools'),
        label: l10n.screenTools,
        icon: AppIcons.tools,
        onTap: () => context.push(AppRoutes.tools),
      ),
      FeatureItem(
        key: const ValueKey('home-tawaf'),
        label: l10n.screenTawafCounter,
        icon: AppIcons.tawafCounter,
        onTap: () => context.push(AppRoutes.tawafCounter),
      ),
      FeatureItem(
        key: const ValueKey('home-sai'),
        label: l10n.screenSaiCounter,
        icon: AppIcons.saiCounter,
        onTap: () => context.push(AppRoutes.saiCounter),
      ),
      FeatureItem(
        key: const ValueKey('home-checklist'),
        label: l10n.screenChecklist,
        icon: AppIcons.checklist,
        onTap: () => context.push(AppRoutes.checklist),
      ),
      FeatureItem(
        key: const ValueKey('home-language'),
        label: l10n.linkOnboardingLanguage,
        icon: AppIcons.language,
        onTap: () => context.push(AppRoutes.onboardingLanguage),
      ),
    ];

    return Scaffold(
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
                FeatureGrid(items: features),
                const SizedBox(height: AppSpacing.lg),
                _ProgressBanner(onTap: () => context.push(AppRoutes.progress)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Green card at the top: the app name in small type, then the Quranic
/// verse (Al Imran 3:97) in large Arabic type with its reference.
///
/// The verse text is loaded from `assets/data/home_hero.json`, unchanged,
/// so no Quranic text is typed in code. It is always laid out RTL.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final Future<Map<String, Object?>> verse = AppScope.of(context).jsonLoader
        .loadObject(AssetPaths.homeHero);

    return Container(
      key: const ValueKey('home-header'),
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: p.primary,
        borderRadius: AppRadius.xlAll,
        boxShadow: AppShadows.card(p),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.l10n.appTitle,
              style: t.titleSmall!.copyWith(
                color: p.onPrimary.withValues(alpha: 0.9),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          FutureBuilder<Map<String, Object?>>(
            future: verse,
            builder: (context, snapshot) {
              final Map<String, Object?>? data = snapshot.data;
              final Object? text = data?['textAr'];
              final Object? reference = data?['referenceAr'];
              if (text is! String) {
                // Loading or missing file: keep the card's height steady.
                return const SizedBox(height: 96);
              }
              return Semantics(
                key: const ValueKey('home-verse'),
                container: true,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Column(
                    children: [
                      Text(
                        text,
                        textAlign: TextAlign.center,
                        locale: const Locale('ar'),
                        style: AppTypography.arabic(
                          size: 30,
                          color: p.onPrimary,
                        ).copyWith(height: 2.0),
                      ),
                      if (reference is String) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          reference,
                          textAlign: TextAlign.center,
                          locale: const Locale('ar'),
                          style: AppTypography.arabic(
                            size: 20,
                            weight: FontWeight.w700,
                            color: p.gold,
                          ).copyWith(height: 1.4),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Wide green banner linking to My progress.
class _ProgressBanner extends StatelessWidget {
  const _ProgressBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final AppLocalizations l10n = context.l10n;
    return AppSurface(
      key: const ValueKey('home-progress'),
      onTap: onTap,
      color: p.primary,
      borderColor: p.primary,
      radius: AppRadius.xlAll,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: FeatureTile.iconCircle,
              height: FeatureTile.iconCircle,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.primaryPressed,
              ),
              child: Icon(
                AppIcons.progress,
                color: p.onPrimary,
                size: AppSizes.iconLg,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.screenProgress,
                  style: t.titleLarge!.copyWith(color: p.onPrimary),
                ),
                Text(
                  l10n.homeProgressHint,
                  style: t.titleMedium!.copyWith(
                    color: p.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Icon(AppIcons.chevron, color: p.onPrimary),
        ],
      ),
    );
  }
}
