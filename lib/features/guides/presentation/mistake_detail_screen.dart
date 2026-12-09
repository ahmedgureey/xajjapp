import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import 'mistake_card.dart';

/// S25b One common mistake (Phase 15), opened from search or Saved: the
/// same card as S25, a bookmark button and the steps it concerns.
class MistakeDetailScreen extends StatelessWidget {
  const MistakeDetailScreen({super.key, required this.mistakeId});

  final String mistakeId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    final String key = 'mistake:$mistakeId';
    return ContentBuilder(
      builder: (context, content) {
        final Mistake? m = content
            .mistakes()
            .where((x) => x.id == mistakeId)
            .firstOrNull;
        return AppScrollPage(
          screenId: 'S25b',
          title: l10n.mistakeDetailTitle,
          actions: [
            if (m != null)
              BookmarkButton(
                key: const ValueKey('mistake-bookmark'),
                bookmarkKey: key,
              ),
          ],
          children: [
            if (m == null)
              ContentUnavailable(bookmarkKey: key)
            else ...[
              MistakeCard(mistake: m, content: content),
              if (m.stepIds.isNotEmpty) ...[
                SectionHeader(title: l10n.relatedStepsTitle),
                for (final String id in m.stepIds)
                  if (content.step(id) case (
                    final String _,
                    final GuideStep s,
                  )) ...[
                    AppListCard(
                      key: ValueKey('mistake-step-$id'),
                      title: s.title.pick(locale) ?? id,
                      onTap: () => context.push(AppRoutes.step(id)),
                    ),
                    const ListGap(),
                  ],
              ],
            ],
          ],
        );
      },
    );
  }
}
