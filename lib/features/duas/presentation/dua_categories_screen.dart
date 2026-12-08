import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S15 Duas & Adhkar: the categories from the reference. The texts
/// themselves arrive with the reviewed content.
class DuaCategoriesScreen extends StatelessWidget {
  const DuaCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S15',
      title: l10n.screenDuas,
      children: [
        const PendingNotice.content(),
        SectionHeader(title: l10n.duaCategoriesSection),
        for (final String category in AppRoutes.duaCategories) ...[
          AppListCard(
            key: ValueKey('dua-category-$category'),
            leading: const SvgIconBadge('duas', size: 40),
            title: l10n.duaCategory(category),
            onTap: () => context.push(AppRoutes.duaCategory(category)),
          ),
          const ListGap(),
        ],
      ],
    );
  }
}
