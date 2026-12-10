import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/counter_controller.dart';
import '../../../core/state/guide_session_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../navigation/home_based_navigation.dart';
import '../../../shared/widgets/widgets.dart';
import '../counter_steps.dart';
import 'counter_parts.dart';
import 'counter_status_pill.dart';

/// S19 Tawaf counter and S20 Sa'i counter (Phase 13).
///
/// The screen works on one session:
/// - [stepId]: the counter of that guide step (saved);
/// - [practice]: a Learning Mode practice (never saved);
/// - neither: the default session ([CounterSteps.defaultRef]), or the
///   chooser when there is none or [choose] is set.
///
/// Counting is only by the pilgrim's taps. Reaching 7 marks nothing in the
/// guide; marking the step is a separate button.
class CounterScreen extends StatefulWidget {
  const CounterScreen({
    super.key,
    required this.type,
    this.stepId,
    this.ritual,
    this.practice = false,
    this.choose = false,
  });

  final CounterType type;
  final String? stepId;
  final String? ritual;
  final bool practice;
  final bool choose;

  String get screenId => type == CounterType.tawaf ? 'S19' : 'S20';

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  /// The default session, chosen once when the screen opens (Phase 19,
  /// BUG-001). Choosing it again on every rebuild made the screen jump to
  /// another step or to the chooser as soon as a count reached 7 or 0.
  CounterRef? _defaultRef;

  CounterType get type => widget.type;
  String get screenId => widget.screenId;

  @override
  void didUpdateWidget(CounterScreen old) {
    super.didUpdateWidget(old);
    if (old.type != widget.type ||
        old.ritual != widget.ritual ||
        old.stepId != widget.stepId) {
      _defaultRef = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppServices services = AppScope.of(context);
    return ContentBuilder(
      loading: AppScrollPage(
        screenId: screenId,
        title: _title(context.l10n, type),
        children: const [SizedBox(height: AppSpacing.xxl)],
      ),
      builder: (context, content) => ListenableBuilder(
        listenable: Listenable.merge([services.counters, services.guide]),
        builder: (context, _) {
          final CounterRef? ref = _resolve(content, services);
          if (ref == null) {
            return CounterChooser(type: type, content: content);
          }
          return CounterPage(key: ValueKey(ref.id), ref: ref, content: content);
        },
      ),
    );
  }

  CounterRef? _resolve(ContentSnapshot content, AppServices s) {
    if (widget.practice) return CounterRef.practice(type);
    if (widget.choose) return null;
    final String? id = widget.stepId;
    if (id != null) {
      final (String, GuideStep)? found = content.step(id);
      if (found != null && CounterSteps.typeOf(found.$2) == type) {
        return CounterRef(type, ritual: found.$1, stepId: id);
      }
      return null;
    }
    return _defaultRef ??= CounterSteps.defaultRef(
      content,
      s.guide,
      s.counters,
      type,
      ritual: widget.ritual,
    );
  }
}

String _title(AppLocalizations l10n, CounterType type) =>
    type == CounterType.tawaf ? l10n.screenTawafCounter : l10n.screenSaiCounter;

/// The counter for one session.
class CounterPage extends StatefulWidget {
  const CounterPage({super.key, required this.ref, required this.content});

  final CounterRef ref;
  final ContentSnapshot content;

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  /// The session was unfinished when the screen opened: offer to start
  /// over. Hidden after the first change.
  bool _resume = false;

  /// The last "+" was ignored as a double tap.
  bool _ignored = false;

  bool _initialised = false;

  CounterRef get ref => widget.ref;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    final CounterSession s = AppScope.of(context).counters.session(ref);
    _resume = s.status == CounterStatus.inProgress;
  }

  void _acted() {
    if (_resume || _ignored) {
      setState(() {
        _resume = false;
        _ignored = false;
      });
    }
  }

  Future<void> _increment() async {
    final CounterController c = AppScope.of(context).counters;
    final IncrementResult r = await c.increment(ref);
    if (!mounted) return;
    if (r == IncrementResult.counted) {
      _acted();
      if (c.vibrate) unawaited(HapticFeedback.mediumImpact());
    } else if (r == IncrementResult.ignoredTooSoon) {
      setState(() => _ignored = true);
    }
  }

  Future<void> _decrement() async {
    await AppScope.of(context).counters.decrement(ref);
    _acted();
  }

  Future<void> _undo() async {
    await AppScope.of(context).counters.undo(ref);
    _acted();
  }

  Future<void> _reset() async {
    final AppLocalizations l10n = context.l10n;
    final CounterController c = AppScope.of(context).counters;
    final int count = c.session(ref).count;
    if (count == 0) return;
    final bool ok = await showAppConfirmDialog(
      context,
      title: l10n.counterResetTitle,
      message: l10n.counterResetBody(count, CounterController.total),
      confirmLabel: l10n.counterReset,
    );
    if (!ok || !mounted) return;
    await c.reset(ref);
    _acted();
  }

  void _switchType(int index) {
    final CounterType other = index == 0 ? CounterType.tawaf : CounterType.sai;
    if (other == ref.type) return;
    final String base = other == CounterType.tawaf
        ? AppRoutes.tawafCounter
        : AppRoutes.saiCounter;
    context.replace(
      ref.isPractice
          ? '$base?practice=1'
          : ref.ritual == null
          ? base
          : '$base?ritual=${ref.ritual}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final AppServices services = AppScope.of(context);
    final CounterController counters = services.counters;
    final GuideSessionController guide = services.guide;
    final ContentSnapshot content = widget.content;
    final CounterSession s = counters.session(ref);
    final bool tawaf = ref.type == CounterType.tawaf;
    const int total = CounterController.total;
    final int count = s.count;
    final bool complete = s.isComplete;
    final GuideStep? step = ref.stepId == null
        ? null
        : content.step(ref.stepId!)?.$2;
    final bool inGuide =
        !ref.isPractice && guide.isOpenGuideFor(ref.ritual ?? '');
    final bool stepMarked =
        inGuide && guide.session!.completed.contains(ref.stepId);
    final (SaiPlace, SaiPlace) next = SaiCourse.passage(
      (count + 1).clamp(1, total),
    );

    return AppScrollPage(
      screenId: tawaf ? 'S19' : 'S20',
      title: _title(l10n, ref.type),
      children: [
        AppSegmentedControl(
          key: const ValueKey('counter-type'),
          labels: [l10n.screenTawafCounterShort, l10n.screenSaiCounterShort],
          selectedIndex: tawaf ? 0 : 1,
          onChanged: _switchType,
        ),
        const SizedBox(height: AppSpacing.sm),
        CounterContextBar(
          ref: ref,
          title: ref.isPractice
              ? l10n.counterPractice
              : l10n.counterStepLine(
                  l10n.ritualName(ref.ritual!),
                  step?.title.pick(locale) ?? ref.stepId!,
                ),
          onChange: () => context.replace(
            '${tawaf ? AppRoutes.tawafCounter : AppRoutes.saiCounter}'
            '?choose=1',
          ),
        ),
        if (ref.isPractice) ...[
          const SizedBox(height: AppSpacing.sm),
          InfoNote(
            key: const ValueKey('counter-practice-note'),
            text: l10n.counterPracticeNote,
          ),
        ],
        if (_resume && s.status == CounterStatus.inProgress) ...[
          const SizedBox(height: AppSpacing.sm),
          InfoNote(
            key: const ValueKey('counter-resume'),
            text: l10n.counterResumeNote(count, total),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        CounterRing(
          count: count,
          total: total,
          remaining: tawaf
              ? l10n.roundsLeft(total - count)
              : l10n.passagesLeft(total - count),
        ),
        const SizedBox(height: AppSpacing.md),
        if (!tawaf) ...[
          SaiTrack(
            position: SaiCourse.positionAfter(count),
            complete: complete,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.counterSaiAt(
              l10n.saiPlace(SaiCourse.positionAfter(count).name),
            ),
            key: const ValueKey('sai-position'),
            textAlign: TextAlign.center,
            style: t.titleMedium,
          ),
          if (!complete)
            Text(
              l10n.counterSaiPassage(
                count + 1,
                l10n.saiPlace(next.$1.name),
                l10n.saiPlace(next.$2.name),
              ),
              key: const ValueKey('sai-next-passage'),
              textAlign: TextAlign.center,
              style: t.titleLarge!.copyWith(color: p.primaryText),
            ),
          const SizedBox(height: AppSpacing.sm),
          SaiPassageList(count: count),
          const SizedBox(height: AppSpacing.md),
        ],
        // What to do now.
        Semantics(
          liveRegion: true,
          child: Text(
            complete
                ? (tawaf ? l10n.counterTawafDone : l10n.counterSaiDone)
                : tawaf
                ? l10n.counterTawafInstruction
                : l10n.counterSaiInstruction(l10n.saiPlace(next.$2.name)),
            key: const ValueKey('counter-instruction'),
            textAlign: TextAlign.center,
            style: t.bodyLarge!.copyWith(
              fontWeight: FontWeight.w600,
              color: complete ? p.success : null,
            ),
          ),
        ),
        if (_ignored)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.counterIgnoredTap,
                key: const ValueKey('counter-ignored'),
                textAlign: TextAlign.center,
                style: t.bodyMedium!.copyWith(color: p.goldText),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        CounterControls(
          increaseLabel: tawaf ? l10n.counterIncrease : l10n.counterIncreaseSai,
          decreaseLabel: tawaf ? l10n.counterDecrease : l10n.counterDecreaseSai,
          onIncrement: count < total ? _increment : null,
          onDecrement: count > 0 ? _decrement : null,
          onUndo: counters.canUndo(ref) ? _undo : null,
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton.neutral(
          key: const ValueKey('counter-reset'),
          label: l10n.counterReset,
          icon: AppIcons.reset,
          onPressed: count > 0 ? _reset : null,
        ),
        if (complete && inGuide) ...[
          const SizedBox(height: AppSpacing.lg),
          if (stepMarked)
            InfoNote(
              key: const ValueKey('counter-step-marked'),
              text: l10n.counterStepMarked,
            )
          else ...[
            Text(l10n.counterMarkHint, style: t.bodyMedium),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              key: const ValueKey('counter-mark-step'),
              label: l10n.guidedMarkComplete,
              icon: AppIcons.check,
              onPressed: () => guide.toggleCompleted(ref.stepId!),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton.secondary(
            key: const ValueKey('counter-back-to-guide'),
            label: l10n.counterBackToGuide,
            onPressed: () => context.canPop()
                ? context.pop()
                : context.goViaHome(AppRoutes.guided(ref.ritual!)),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        if (tawaf) ...[
          _Line(icon: AppIcons.location, text: l10n.counterTawafStartEnd),
          _Line(icon: AppIcons.info, text: l10n.counterTawafDirection),
        ] else ...[
          _Line(icon: AppIcons.location, text: l10n.counterSaiStart),
          _Line(icon: AppIcons.info, text: l10n.counterSaiOneWay),
        ],
        const SizedBox(height: AppSpacing.md),
        AppListCard(
          key: const ValueKey('counter-unsure'),
          leading: const Icon(AppIcons.special),
          title: l10n.counterUnsure,
          onTap: () => context.push(
            AppRoutes.topic(tawaf ? 'sc_doubt_tawaf' : 'sc_doubt_sai'),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        InfoNote(
          key: const ValueKey('counter-no-validity'),
          text: l10n.counterNoValidity,
        ),
        CounterFeedbackSettings(counters: counters),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: context.palette.goldText, size: AppSizes.iconMd),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    ),
  );
}

/// S19c / S20c: which step to count (each step has its own session), or
/// practice. One ritual is shown at a time, picked at the top, so step
/// names that several rituals share are not listed again and again.
class CounterChooser extends StatefulWidget {
  const CounterChooser({super.key, required this.type, required this.content});

  final CounterType type;
  final ContentSnapshot content;

  @override
  State<CounterChooser> createState() => _CounterChooserState();
}

class _CounterChooserState extends State<CounterChooser> {
  String? _ritual;

  List<String> get _rituals => [
    for (final String r in GuidedRituals.all)
      if (CounterSteps.stepsOf(widget.content, r, widget.type).isNotEmpty) r,
  ];

  /// The guide in use, else a ritual with a count in progress, else the
  /// first one.
  String? _initial(List<String> rituals) {
    final AppServices services = AppScope.of(context);
    final String? current = services.guide.session?.ritual;
    if (current != null && rituals.contains(current)) return current;
    for (final String r in rituals) {
      for (final GuideStep st in CounterSteps.stepsOf(
        widget.content,
        r,
        widget.type,
      )) {
        final CounterSession s = services.counters.session(
          CounterRef(widget.type, ritual: r, stepId: st.id),
        );
        if (s.status == CounterStatus.inProgress) return r;
      }
    }
    return rituals.firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    final CounterController counters = AppScope.of(context).counters;
    final CounterType type = widget.type;
    final List<String> rituals = _rituals;
    final String? ritual = (_ritual != null && rituals.contains(_ritual))
        ? _ritual
        : _initial(rituals);
    final List<GuideStep> steps = ritual == null
        ? const []
        : CounterSteps.stepsOf(widget.content, ritual, type);
    return AppScrollPage(
      screenId: type == CounterType.tawaf ? 'S19c' : 'S20c',
      title: _title(l10n, type),
      children: [
        if (rituals.isEmpty)
          InfoNote(
            key: const ValueKey('counter-choose-empty'),
            text: l10n.counterChooseEmpty,
          )
        else ...[
          Text(
            l10n.counterChooseTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final String r in rituals)
                _RitualChip(
                  key: ValueKey('counter-ritual-$r'),
                  label: l10n.ritualName(r),
                  selected: r == ritual,
                  onTap: () => setState(() => _ritual = r),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final GuideStep st in steps) ...[
            Builder(
              builder: (context) {
                final CounterRef ref = CounterRef(
                  type,
                  ritual: ritual,
                  stepId: st.id,
                );
                return AppListCard(
                  key: ValueKey('counter-choose-${st.id}'),
                  leading: SvgIconBadge(
                    type == CounterType.tawaf ? 'tawaf_counter' : 'sai_counter',
                  ),
                  title: st.title.pick(locale) ?? st.id,
                  badge: CounterStatusPill.of(counters.session(ref)),
                  onTap: () => context.replace(CounterSteps.routeFor(ref)),
                );
              },
            ),
            const ListGap(),
          ],
        ],
        const SizedBox(height: AppSpacing.md),
        AppListCard(
          key: const ValueKey('counter-choose-practice'),
          leading: const SvgIconBadge('guide'),
          title: l10n.counterPracticeOpen,
          subtitle: l10n.counterPractice,
          onTap: () =>
              context.replace(CounterSteps.routeFor(CounterRef.practice(type))),
        ),
      ],
    );
  }
}

/// One choice in the ritual picker: a rounded pill, mint when chosen.
class _RitualChip extends StatelessWidget {
  const _RitualChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? p.primaryContainer : p.surface,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? p.primary : p.border),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xxs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    Icon(
                      AppIcons.check,
                      size: AppSizes.iconSm,
                      color: p.primaryText,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                  ],
                  // Wraps at large text instead of overflowing.
                  Flexible(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge!.copyWith(
                        color: selected ? p.primaryText : p.textPrimary,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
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
