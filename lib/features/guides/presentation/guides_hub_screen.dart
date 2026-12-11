import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/guide_session_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S05 Guides hub, shown as "More guidance" (Tilmaamo dheeraad): only
/// "Continue reading" (last step read). Home opens that step directly.
/// Ihram prohibitions and fidya are reached from the men & women screen;
/// men & women, special circumstances and common mistakes from the Umrah
/// and Hajj screens (owner's request, no repeated links).
/// Steps can be read in any order; nothing here is marked as completed.
class GuidesHubScreen extends StatelessWidget {
  const GuidesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final LearningPosition? learning = AppScope.of(context).guide.learning;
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
        ],
      ],
    );
  }
}
