import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/data/asset_paths.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/counter_controller.dart';
import '../../../core/state/guide_session_controller.dart';
import '../../../core/state/progress_summary.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../../counters/counter_steps.dart';
import '../../progress/ritual_progress.dart';

/// S04 Home (Phase 05): verse header, big Xaj / Cumro cards, "Continue
/// learning" (only when there is saved progress), the two modes and a
/// quick-access grid. Every entry opens a real route.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final MapEntry<String, int>? latest = ProgressSummary.read(
      AppScope.of(context).store,
    ).latest;
    final GuideSessionController guide = AppScope.of(context).guide;
    final CounterController counters = AppScope.of(context).counters;

    final List<FeatureItem> quick = [
      FeatureItem(
        key: const ValueKey('home-duas'),
        label: l10n.screenDuas,
        iconWidget: const AssetSvgIcon('duas'),
        onTap: () => context.push(AppRoutes.duas),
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
        key: const ValueKey('home-checklist'),
        label: l10n.screenChecklist,
        iconWidget: const AssetSvgIcon('checklist'),
        onTap: () => context.push(AppRoutes.checklist),
      ),
      FeatureItem(
        key: const ValueKey('home-progress'),
        label: l10n.screenProgress,
        iconWidget: const AssetSvgIcon('progress'),
        onTap: () => context.push(AppRoutes.progress),
      ),
      FeatureItem(
        key: const ValueKey('home-tools'),
        label: l10n.screenTools,
        iconWidget: const AssetSvgIcon('tools'),
        onTap: () => context.push(AppRoutes.tools),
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
                ListenableBuilder(
                  listenable: Listenable.merge([guide, counters]),
                  builder: (context, _) => _ContinueSection(
                    guide: guide,
                    counters: counters,
                    latest: latest,
                  ),
                ),
                SectionHeader(title: l10n.homeModesTitle),
                AppListCard(
                  key: const ValueKey('home-mode-learning'),
                  leading: const SvgIconBadge('guide'),
                  title: l10n.modeLearning,
                  description: l10n.modeLearningHint,
                  onTap: () => context.push(AppRoutes.guides),
                ),
                const ListGap(),
                AppListCard(
                  key: const ValueKey('home-mode-guided'),
                  leading: const SvgIconBadge('miqat'),
                  title: l10n.modeGuided,
                  description: l10n.modeGuidedHint,
                  onTap: () => context.push(AppRoutes.guidedMode),
                ),
                SectionHeader(title: l10n.homeQuickTitle),
                FeatureGrid(items: quick),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Where "Continue learning" goes for a ritual id from `progress.v1`.
  static String _continueRoute(String ritual) {
    const String prefix = 'hajj_';
    if (ritual.startsWith(prefix)) {
      final String type = ritual.substring(prefix.length);
      if (AppRoutes.hajjTypes.contains(type)) return AppRoutes.hajjType(type);
      return AppRoutes.hajj;
    }
    return AppRoutes.umrah;
  }
}

/// "Continue": the open guide (Guided Mode), the last step read
/// (Learning Mode), or, without either, saved progress. The two modes stay
/// apart: reading never counts as completing.
class _ContinueSection extends StatelessWidget {
  const _ContinueSection({
    required this.guide,
    required this.counters,
    required this.latest,
  });

  final GuideSessionController guide;
  final CounterController counters;
  final MapEntry<String, int>? latest;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final GuideSession? s = guide.hasOpenGuide ? guide.session : null;
    final LearningPosition? l = guide.learning;
    final MapEntry<String, int>? progress = latest;
    final CounterSession? c = counters.unfinished.firstOrNull;
    if (s == null && l == null && progress == null && c == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.homeContinueTitle),
        // An unfinished Tawaf or Sa'i count comes first: it is what a
        // pilgrim may be in the middle of.
        if (c != null) ...[
          AppListCard(
            key: const ValueKey('home-continue-counter'),
            leading: SvgIconBadge(
              c.ref.type == CounterType.tawaf ? 'tawaf_counter' : 'sai_counter',
            ),
            title: c.ref.type == CounterType.tawaf
                ? l10n.screenTawafCounter
                : l10n.screenSaiCounter,
            subtitle: l10n.counterFraction(c.count, CounterController.total),
            description: l10n.ritualName(c.ref.ritual!),
            onTap: () => context.push(CounterSteps.routeFor(c.ref)),
          ),
          const ListGap(),
        ],
        if (s != null) ...[
          // Current ritual, step and progress (Phase 14), one tap to resume.
          ContentBuilder(
            loading: const SizedBox(height: 88),
            builder: (context, content) {
              final RitualProgress rp = RitualProgress.of(content, s);
              final String locale = Localizations.localeOf(context)
                  .languageCode;
              final GuideStep? cur = rp.current;
              return AppListCard(
                key: const ValueKey('home-continue-guide'),
                leading: const SvgIconBadge('miqat'),
                title: l10n.ritualName(s.ritual),
                subtitle: [
                  if (s.status == GuideStatus.paused) l10n.guidedPausedNote,
                  l10n.percentValue(rp.percent),
                ].join(' · '),
                description: cur == null
                    ? l10n.progressStepsLine(rp.completed, rp.total)
                    : l10n.progressCurrentStep(
                        cur.title.pick(locale) ?? cur.id,
                      ),
                onTap: () async {
                  await guide.resume();
                  if (context.mounted) {
                    await context.push(AppRoutes.guided(s.ritual));
                  }
                },
              );
            },
          ),
          const ListGap(),
        ],
        if (l != null)
          AppListCard(
            key: const ValueKey('home-continue-learning'),
            leading: const SvgIconBadge('guide'),
            title: l10n.learningContinue,
            subtitle: l10n.ritualName(l.ritual),
            description: l10n.modeLearning,
            onTap: () => context.push(AppRoutes.step(l.stepId)),
          )
        else if (s == null && progress != null)
          AppListCard(
            key: const ValueKey('home-continue'),
            leading: const SvgIconBadge('guide'),
            title: l10n.ritualName(progress.key),
            subtitle: l10n.stepsDone(progress.value),
            onTap: () => context.push(HomeScreen._continueRoute(progress.key)),
          ),
      ],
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

/// Green card at the top: the app name in small type, then the Quranic
/// verse (Al Imran 3:97) in large Arabic type with its reference.
///
/// The verse text is loaded from `assets/data/home_hero.json`, unchanged,
/// so no Quranic text is typed in code. It is always laid out RTL.
class _HomeHeader extends StatefulWidget {
  const _HomeHeader();

  @override
  State<_HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<_HomeHeader> {
  // Created once (Phase 18). A new future on every rebuild made the
  // FutureBuilder show its placeholder for a frame after each theme,
  // language or text-size change: a visible layout shift.
  Future<Map<String, Object?>>? _verse;
  Map<String, Object?>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _verse ??= AppScope.of(context).jsonLoader
        .loadObject(AssetPaths.homeHero)
        .then((v) => _data = v);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;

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
            future: _verse,
            initialData: _data,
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
                          // A citation, not Quran text: the UI Arabic font
                          // (Phase 18; Amiri Bold was bundled only for this).
                          style: t.titleMedium!.copyWith(
                            color: p.gold,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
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
