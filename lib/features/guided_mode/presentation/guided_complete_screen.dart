import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/guide_session_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../navigation/home_based_navigation.dart';
import '../../../shared/widgets/widgets.dart';

/// S13c End of the guide (Phase 12). It lists any steps not marked as
/// completed (each opens in the guide) and says plainly that the app
/// cannot judge whether the Hajj or Umrah is valid or accepted.
class GuidedCompleteScreen extends StatelessWidget {
  const GuidedCompleteScreen({super.key, required this.ritual});

  final String ritual;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final GuideSessionController guide = AppScope.of(context).guide;
    return ContentBuilder(
      builder: (context, content) => ListenableBuilder(
        listenable: guide,
        builder: (context, _) {
          final GuideSession? s = guide.session?.ritual == ritual
              ? guide.session
              : null;
          final List<GuideStep> steps = content.stepsOf(ritual);
          final List<GuideStep> open = [
            for (final GuideStep x in steps)
              if (!(s?.completed.contains(x.id) ?? false)) x,
          ];
          return AppScrollPage(
            screenId: 'S13c',
            title: l10n.guidedCompleteTitle,
            overline: l10n.ritualName(ritual),
            children: [
              Text(
                l10n.guidedCompleteBody(l10n.ritualName(ritual)),
                key: const ValueKey('guided-complete-body'),
                style: t.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.guidedProgress(steps.length - open.length, steps.length),
                style: t.titleMedium,
              ),
              if (open.isEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                InfoNote(
                  key: const ValueKey('guided-all-marked'),
                  text: l10n.guidedAllMarked,
                ),
              ] else ...[
                SectionHeader(title: l10n.guidedNotMarked),
                for (final GuideStep x in open) ...[
                  AppListCard(
                    key: ValueKey('guided-open-${x.id}'),
                    title: x.title.pick(locale) ?? x.id,
                    onTap: () async {
                      await guide.goTo(x.id);
                      await guide.resume();
                      if (context.mounted) {
                        context.goViaHome(AppRoutes.guided(ritual));
                      }
                    },
                  ),
                  const ListGap(),
                ],
              ],
              const SizedBox(height: AppSpacing.md),
              AppListCard(
                key: const ValueKey('guided-complete-mistakes'),
                leading: const SvgIconBadge('mistakes'),
                title: l10n.commonMistakes,
                onTap: () => context.push(AppRoutes.mistakes),
              ),
              const ListGap(),
              AppListCard(
                key: const ValueKey('guided-complete-special'),
                leading: const Icon(AppIcons.special),
                title: l10n.specialCircumstances,
                onTap: () => context.push(AppRoutes.special),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                key: const ValueKey('guided-home'),
                label: l10n.guidedBackHome,
                onPressed: () => context.go(AppRoutes.home),
              ),
            ],
          );
        },
      ),
    );
  }
}
