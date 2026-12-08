import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import 'hajj_step_page.dart';

/// S10 Step detail. Hajj steps come from the content repository
/// ([HajjStepPage]). Umrah steps keep the Phase 05 layout until the Umrah
/// guide (Phase 08): illustration, "How to do it", evidence, then
/// previous / next, all in their pending state.
class StepDetailScreen extends StatelessWidget {
  const StepDetailScreen({super.key, required this.stepId});

  final String stepId;

  @override
  Widget build(BuildContext context) {
    if (AppRoutes.umrahSteps.contains(stepId)) return _fallback(context);
    return ContentBuilder(
      loading: AppScrollPage(
        screenId: 'S10',
        title: context.l10n.sectionSteps,
        children: const [SizedBox(height: AppSpacing.xxl)],
      ),
      builder: (context, content) {
        final (String, GuideStep)? found = content.step(stepId);
        if (found != null && found.$1.startsWith('hajj_')) {
          return HajjStepPage(
            ritual: found.$1,
            step: found.$2,
            content: content,
          );
        }
        return _fallback(context);
      },
    );
  }

  Widget _fallback(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    const List<String> steps = AppRoutes.umrahSteps;
    final int index = steps.indexOf(stepId);
    final bool known = index >= 0;
    final String title = known
        ? l10n.stepTitle(stepId)
        : l10n.screenStep(stepId);

    return AppScrollPage(
      screenId: 'S10',
      title: title,
      overline: known ? l10n.stepOfTotal(index + 1, steps.length) : null,
      children: [
        IllustrationContainer(
          semanticLabel: l10n.illustrationPlaceholderLabel(title),
          approved: false,
          placeholderText: l10n.illustrationPending,
          aspectRatio: 16 / 9,
        ),
        const SizedBox(height: AppSpacing.md),
        const PendingNotice.content(),
        SectionHeader(title: l10n.howToDoIt),
        const PendingSection(),
        SectionHeader(title: l10n.evidenceTitle),
        EvidenceSection(stepId: stepId),
        if (!known) ...[
          // Sample step (navigation test): links to the other content routes.
          const SizedBox(height: AppSpacing.md),
          AppListCard(
            title: l10n.sampleReference,
            onTap: () => context.push(AppRoutes.reference('sample_ref')),
          ),
          const ListGap(),
          AppListCard(
            title: l10n.sampleDua,
            onTap: () => context.push(AppRoutes.dua('sample_dua')),
          ),
          const ListGap(),
          AppListCard(
            title: l10n.sampleTopic,
            onTap: () => context.push(AppRoutes.topic('sample_topic')),
          ),
        ],
        if (known) ...[
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: index > 0
                    ? AppButton.secondary(
                        key: const ValueKey('step-previous'),
                        label: l10n.previousStep,
                        onPressed: () =>
                            context.replace(AppRoutes.step(steps[index - 1])),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: index < steps.length - 1
                    ? AppButton(
                        key: const ValueKey('step-next'),
                        label: l10n.nextStep,
                        onPressed: () =>
                            context.replace(AppRoutes.step(steps[index + 1])),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
