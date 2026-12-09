import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/counter_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../counters/counter_steps.dart';

/// The Tawaf or Sa'i counter of a guided step (Phase 12 slot, working
/// since Phase 13). Shown only on steps that are counted; it opens the
/// counter session of this very step and shows its current count.
class GuidedCounterSlot extends StatelessWidget {
  const GuidedCounterSlot({
    super.key,
    required this.ritual,
    required this.step,
  });

  final String ritual;
  final GuideStep step;

  @override
  Widget build(BuildContext context) {
    final CounterType? type = CounterSteps.typeOf(step);
    if (type == null) return const SizedBox.shrink();
    final AppLocalizations l10n = context.l10n;
    final CounterController counters = AppScope.of(context).counters;
    final CounterRef ref = CounterRef(type, ritual: ritual, stepId: step.id);
    return ListenableBuilder(
      listenable: counters,
      builder: (context, _) {
        final CounterSession s = counters.session(ref);
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: AppListCard(
            key: const ValueKey('guided-counter'),
            leading: SvgIconBadge(
              type == CounterType.tawaf ? 'tawaf_counter' : 'sai_counter',
            ),
            title: type == CounterType.tawaf
                ? l10n.screenTawafCounter
                : l10n.screenSaiCounter,
            subtitle: switch (s.status) {
              CounterStatus.notStarted => l10n.counterNotStarted,
              CounterStatus.inProgress => l10n.counterFraction(
                s.count,
                CounterController.total,
              ),
              CounterStatus.complete => l10n.counterCompleteShort,
            },
            description: l10n.counterOpen,
            onTap: () => context.push(CounterSteps.routeFor(ref)),
          ),
        );
      },
    );
  }
}
