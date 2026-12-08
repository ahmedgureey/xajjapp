import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S13a Guided mode: explains the mode and lets the user pick Umrah or
/// Hajj. The guided session itself is built in a later phase.
class GuidedModeScreen extends StatelessWidget {
  const GuidedModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S13a',
      title: l10n.screenGuidedMode,
      children: [
        Text(
          l10n.guidedModeIntro,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        const PendingNotice.feature(),
        SectionHeader(title: l10n.guidedChooseRitual),
        AppListCard(
          key: const ValueKey('guided-umrah'),
          leading: const SvgIconBadge('umrah'),
          title: l10n.ritualName('umrah'),
          onTap: () => context.push(AppRoutes.guided('umrah')),
        ),
        const ListGap(),
        AppListCard(
          key: const ValueKey('guided-hajj'),
          leading: const SvgIconBadge('hajj'),
          title: l10n.ritualName('hajj'),
          onTap: () => context.push(AppRoutes.guided('hajj')),
        ),
      ],
    );
  }
}
