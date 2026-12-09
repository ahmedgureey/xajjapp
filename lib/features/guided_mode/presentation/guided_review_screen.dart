import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/guide_session_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S13b Review before starting (Phase 12): the chosen ritual's own step
/// sequence, read from its guide file, then "Start guide". Replacing an
/// open guide of another ritual needs confirmation.
class GuidedReviewScreen extends StatelessWidget {
  const GuidedReviewScreen({super.key, required this.ritual});

  final String ritual;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final AppPalette p = context.palette;
    final String locale = Localizations.localeOf(context).languageCode;
    final GuideSessionController guide = AppScope.of(context).guide;
    return ContentBuilder(
      builder: (context, content) {
        final List<GuideStep> steps = content.stepsOf(ritual);
        final Guide? g = content.guide(ritual);
        final bool sameOpen = guide.isOpenGuideFor(ritual);

        Future<void> start() async {
          final GuideSession? open = guide.session;
          if (sameOpen) {
            await guide.resume();
          } else {
            if (guide.hasOpenGuide && open!.ritual != ritual) {
              final bool ok = await showAppConfirmDialog(
                context,
                title: l10n.guidedChangeTitle,
                message: l10n.guidedChangeBody(
                  l10n.ritualName(open.ritual),
                  l10n.ritualName(ritual),
                ),
                confirmLabel: l10n.guidedChangeConfirm,
              );
              if (!ok) return;
            }
            await guide.start(ritual, steps.first.id);
          }
          if (context.mounted) {
            context.pushReplacement(AppRoutes.guided(ritual));
          }
        }

        return AppScrollPage(
          screenId: 'S13b',
          title: l10n.ritualName(ritual),
          overline: l10n.screenGuidedMode,
          bottomBar: steps.isEmpty
              ? null
              : _BottomButton(
                  child: AppButton(
                    key: const ValueKey('guided-start'),
                    label: sameOpen ? l10n.guidedContinue : l10n.guidedStart,
                    onPressed: start,
                  ),
                ),
          children: [
            if (steps.isEmpty)
              InfoNote(
                key: const ValueKey('guided-no-content'),
                text: l10n.guidedNoContent,
              )
            else ...[
              if (content.needsLabel(g!.review)) const DraftContentNotice(),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.guidedReviewIntro(l10n.ritualName(ritual))),
              SectionHeader(title: l10n.guidedStepCount(steps.length)),
              for (int i = 0; i < steps.length; i++) ...[
                AppSurface(
                  key: ValueKey('guided-review-${steps[i].id}'),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: p.primary,
                        child: Text(
                          '${i + 1}',
                          style: t.titleSmall!.copyWith(color: p.onPrimary),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              steps[i].title.pick(locale) ?? steps[i].id,
                              style: t.titleMedium,
                            ),
                            if (g
                                    .section(steps[i].sectionId)
                                    ?.title
                                    .pick(locale)
                                case final String day)
                              Text(
                                day,
                                style: t.bodySmall!.copyWith(color: p.goldText),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const ListGap(),
              ],
            ],
          ],
        );
      },
    );
  }
}

/// A fixed, padded area for the main action at the bottom of the screen.
class _BottomButton extends StatelessWidget {
  const _BottomButton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    elevation: 6,
    color: Theme.of(context).colorScheme.surface,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: child,
      ),
    ),
  );
}
