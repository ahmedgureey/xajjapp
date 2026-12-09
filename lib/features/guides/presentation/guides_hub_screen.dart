import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/guide_session_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S05 Guides hub — the entry of Learning mode. Lists every guide area,
/// with "Continue reading" (last step read) and a link to Guided mode.
/// Steps can be read in any order; nothing here is marked as completed.
class GuidesHubScreen extends StatelessWidget {
  const GuidesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final LearningPosition? learning = AppScope.of(context).guide.learning;
    final List<(String, Widget, String, String)> entries = [
      (
        'umrah',
        const SvgIconBadge('umrah'),
        l10n.umrahGuideTitle,
        AppRoutes.umrah,
      ),
      ('hajj', const SvgIconBadge('hajj'), l10n.hajjGuideTitle, AppRoutes.hajj),
      (
        'audience',
        const Icon(AppIcons.audience),
        l10n.guidanceMenWomen,
        AppRoutes.audience,
      ),
      (
        'prohibitions',
        const Icon(AppIcons.warning),
        l10n.ihramProhibitions,
        AppRoutes.prohibitions,
      ),
      ('fidya', const Icon(AppIcons.info), l10n.fidyaDamHady, AppRoutes.fidya),
      (
        'special',
        const Icon(AppIcons.special),
        l10n.specialCircumstances,
        AppRoutes.special,
      ),
      (
        'mistakes',
        const SvgIconBadge('mistakes'),
        l10n.commonMistakes,
        AppRoutes.mistakes,
      ),
      (
        'evidence-umrah',
        const Icon(AppIcons.evidence),
        l10n.evidenceFor('umrah'),
        AppRoutes.evidence('umrah'),
      ),
      (
        'evidence-hajj',
        const Icon(AppIcons.evidence),
        l10n.evidenceFor('hajj'),
        AppRoutes.evidence('hajj'),
      ),
    ];
    return AppScrollPage(
      screenId: 'S05',
      title: l10n.modeLearning,
      children: [
        Text(
          l10n.modeLearningHint,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        if (learning != null) ...[
          AppListCard(
            key: const ValueKey('guides-continue'),
            leading: const SvgIconBadge('guide'),
            title: l10n.learningContinue,
            subtitle: l10n.ritualName(learning.ritual),
            onTap: () => context.push(AppRoutes.step(learning.stepId)),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        for (final (String id, Widget icon, String title, String route)
            in entries) ...[
          AppListCard(
            key: ValueKey('guides-$id'),
            leading: icon,
            title: title,
            onTap: () => context.push(route),
          ),
          const ListGap(),
        ],
        const SizedBox(height: AppSpacing.sm),
        AppListCard(
          key: const ValueKey('guides-to-guided'),
          leading: const SvgIconBadge('miqat'),
          title: l10n.modeGuided,
          description: l10n.modeGuidedHint,
          onTap: () => context.push(AppRoutes.guidedMode),
        ),
      ],
    );
  }
}
