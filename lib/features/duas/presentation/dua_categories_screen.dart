import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S15 Duas & Adhkar: the 12 categories (Phase 11) with the number of
/// duas each holds in this build.
class DuaCategoriesScreen extends StatelessWidget {
  const DuaCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return ContentBuilder(
      builder: (context, content) {
        final Map<String, List<Dua>> byCategory = {
          for (final String c in AppRoutes.duaCategories) c: content.duasIn(c),
        };
        final List<Dua> all = [for (final l in byCategory.values) ...l];
        return AppScrollPage(
          screenId: 'S15',
          title: l10n.screenDuas,
          children: [
            if (all.isEmpty)
              const PendingNotice.content()
            else if (all.any((d) => content.needsLabel(d.review)))
              const DraftContentNotice(),
            SectionHeader(title: l10n.duaCategoriesSection),
            for (final String category in AppRoutes.duaCategories) ...[
              AppListCard(
                key: ValueKey('dua-category-$category'),
                leading: const SvgIconBadge('duas', size: 40),
                title: l10n.duaCategory(category),
                subtitle: l10n.duaCount(byCategory[category]!.length),
                onTap: () => context.push(AppRoutes.duaCategory(category)),
              ),
              const ListGap(),
            ],
          ],
        );
      },
    );
  }
}
