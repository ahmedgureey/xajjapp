import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import 'guide_links.dart';
import 'guide_timeline.dart';

/// S08 One Hajj type: meaning, intention and its own timeline of steps,
/// read from `assets/data/hajj_<type>.json`.
///
/// When the guide may not be shown (production before approval), the
/// screen keeps the pending layout and lists no steps.
class HajjOverviewScreen extends StatelessWidget {
  const HajjOverviewScreen({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S08',
      title: l10n.hajjTypeTitle(type),
      overline: l10n.hajjTypeArabic(type),
      children: [
        ContentBuilder(
          builder: (context, content) {
            final Guide? guide = content.guide('hajj_$type');
            final List<GuideStep> steps = content.stepsOf('hajj_$type');
            if (guide == null || steps.isEmpty) return const GuidePendingBody();
            return GuideTimelineBody(
              guide: guide,
              steps: steps,
              content: content,
              timelineTitle: l10n.sectionTimeline,
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        AppListCard(
          key: const ValueKey('link-compare'),
          leading: const SvgIconBadge('hajj'),
          title: l10n.hajjCompareTitle,
          subtitle: l10n.hajjCompareHint,
          onTap: () => context.push(AppRoutes.hajjCompare),
        ),
        const GuideMoreLinks(ritual: 'hajj'),
      ],
    );
  }
}
