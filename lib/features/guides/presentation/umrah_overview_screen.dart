import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import 'guide_links.dart';
import 'guide_timeline.dart';

/// S06 Umrah guide: meaning, intention and the timeline of the eight steps
/// (preparation → miqat → ihram → talbiyah → arrival → tawaf → sa'i →
/// hair), read from `assets/data/umrah.json`, then mistakes, special
/// circumstances and evidence.
///
/// When the guide may not be shown (production before approval), the
/// step titles are listed and every step screen shows its pending state.
class UmrahOverviewScreen extends StatelessWidget {
  const UmrahOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S06',
      title: l10n.umrahGuideTitle,
      children: [
        ContentBuilder(
          builder: (context, content) {
            final Guide? guide = content.guide('umrah');
            final List<GuideStep> steps = content.stepsOf('umrah');
            if (guide == null || steps.isEmpty) return const _PendingSteps();
            return GuideTimelineBody(
              guide: guide,
              steps: steps,
              content: content,
              timelineTitle: l10n.sectionSteps,
              gold: true,
            );
          },
        ),
        const GuideMoreLinks(ritual: 'umrah'),
      ],
    );
  }
}

/// Step titles only, from the stable step list.
class _PendingSteps extends StatelessWidget {
  const _PendingSteps();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    const List<String> steps = AppRoutes.umrahSteps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PendingNotice.content(),
        SectionHeader(title: l10n.sectionSteps),
        for (int i = 0; i < steps.length; i++) ...[
          StepTile(
            key: ValueKey('umrah-step-${steps[i]}'),
            number: i + 1,
            title: l10n.stepTitle(steps[i]),
            onTap: () => context.push(AppRoutes.step(steps[i])),
          ),
          const ListGap(),
        ],
      ],
    );
  }
}
