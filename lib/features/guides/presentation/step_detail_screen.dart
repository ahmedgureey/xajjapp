import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/content/content_types.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import 'guide_step_page.dart';

/// S10 Step detail. Umrah and Hajj steps come from the content repository
/// ([GuideStepPage]). When a step may not be shown (production before
/// approval) the Phase 05 layout is used instead: illustration, "How to do
/// it", evidence, then previous / next, all in their pending state.
class StepDetailScreen extends StatelessWidget {
  const StepDetailScreen({super.key, required this.stepId});

  final String stepId;

  @override
  Widget build(BuildContext context) {
    return ContentBuilder(
      loading: AppScrollPage(
        screenId: 'S10',
        title: context.l10n.sectionSteps,
        children: const [SizedBox(height: AppSpacing.xxl)],
      ),
      builder: (context, content) {
        final (String, GuideStep)? found = content.step(stepId);
        if (found != null) {
          return _LearningRecorder(
            ritual: found.$1,
            stepId: found.$2.id,
            child: GuideStepPage(
              ritual: found.$1,
              step: found.$2,
              content: content,
            ),
          );
        }
        return _fallback(context, content);
      },
    );
  }

  Widget _fallback(BuildContext context, ContentSnapshot content) {
    final AppLocalizations l10n = context.l10n;
    const List<String> steps = AppRoutes.umrahSteps;
    final int index = steps.indexOf(stepId);
    final bool known = index >= 0;
    // An unknown or hidden step in production shows "not available"
    // (Phase 19, BUG-006). It used to show the raw id as the title and the
    // development sample links (sample reference, dua and topic).
    if (!known && content.policy.channel == PublicationChannel.prod) {
      return AppScrollPage(
        screenId: 'S10',
        title: l10n.sectionSteps,
        children: [ContentUnavailable(bookmarkKey: 'step:$stepId')],
      );
    }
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

/// Remembers the step being read (Learning Mode, "Continue reading").
/// It never marks anything as completed.
class _LearningRecorder extends StatefulWidget {
  const _LearningRecorder({
    required this.ritual,
    required this.stepId,
    required this.child,
  });

  final String ritual;
  final String stepId;
  final Widget child;

  @override
  State<_LearningRecorder> createState() => _LearningRecorderState();
}

class _LearningRecorderState extends State<_LearningRecorder> {
  @override
  void initState() {
    super.initState();
    _record();
  }

  @override
  void didUpdateWidget(_LearningRecorder old) {
    super.didUpdateWidget(old);
    // Previous / next replace the route but may keep this State.
    if (old.stepId != widget.stepId || old.ritual != widget.ritual) _record();
  }

  /// After the frame: saving notifies listeners, which must not happen
  /// during a build.
  void _record() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) {
      AppScope.of(context).guide.recordLearning(widget.ritual, widget.stepId);
    }
  });

  @override
  Widget build(BuildContext context) => widget.child;
}
