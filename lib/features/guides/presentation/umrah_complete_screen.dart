import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../navigation/home_based_navigation.dart';
import '../../../shared/widgets/widgets.dart';

/// S06c Umrah completion: reached from the last step's "Finish Umrah"
/// button. Lists the steps gone through, points to the mistakes and
/// special-circumstances guidance for anyone unsure, and leads back to
/// the guides. It makes no claim that the Umrah was valid.
class UmrahCompleteScreen extends StatelessWidget {
  const UmrahCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    return AppScrollPage(
      screenId: 'S06c',
      title: l10n.umrahCompleteTitle,
      children: [
        Text(
          l10n.umrahCompleteBody,
          key: const ValueKey('umrah-complete-body'),
          style: t.bodyLarge,
        ),
        SectionHeader(title: l10n.umrahCompleteSteps),
        ContentBuilder(
          builder: (context, content) {
            final String locale = Localizations.localeOf(context).languageCode;
            final List<GuideStep> steps = content.stepsOf('umrah');
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (steps.isEmpty)
                  const PendingNotice.content()
                else
                  const DraftContentNotice(),
                for (int i = 0; i < steps.length; i++) ...[
                  StepTile(
                    key: ValueKey('complete-step-${steps[i].id}'),
                    number: i + 1,
                    title: steps[i].title.pick(locale) ?? steps[i].id,
                    status: StepStatus.done,
                  ),
                  const ListGap(),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        InfoNote(text: l10n.umrahCompleteDoubt),
        const SizedBox(height: AppSpacing.md),
        AppListCard(
          key: const ValueKey('complete-mistakes'),
          leading: const SvgIconBadge('mistakes', size: 40),
          title: l10n.commonMistakes,
          onTap: () => context.push(AppRoutes.mistakes),
        ),
        const ListGap(),
        AppListCard(
          key: const ValueKey('complete-special'),
          leading: const Icon(AppIcons.special),
          title: l10n.specialCircumstances,
          onTap: () => context.push(AppRoutes.special),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          key: const ValueKey('complete-back'),
          label: l10n.backToGuides,
          onPressed: () => context.goViaHome(AppRoutes.guides),
        ),
      ],
    );
  }
}
