import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S16 Duas of one category. Until reviewed texts exist, it shows sample
/// cards that are labelled "SAMPLE — NOT APPROVED CONTENT" on every card.
class DuaListScreen extends StatelessWidget {
  const DuaListScreen({super.key, required this.category});

  final String category;

  /// Number of layout-only sample cards per category.
  static const int sampleCount = 3;

  static String sampleId(String category, int number) =>
      '${category}_sample_$number';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S16',
      title: l10n.duaCategory(category),
      children: [
        const PendingNotice.content(),
        const SizedBox(height: AppSpacing.md),
        for (int n = 1; n <= sampleCount; n++) ...[
          AppListCard(
            key: ValueKey('dua-sample-$n'),
            leading: const Icon(AppIcons.duas),
            title: l10n.duaSampleTitle(n),
            subtitle: l10n.placeholderSampleLabel,
            trailing: Icon(
              AppIcons.audio,
              color: context.palette.textSecondary,
            ),
            onTap: () => context.push(AppRoutes.dua(sampleId(category, n))),
          ),
          const ListGap(),
        ],
      ],
    );
  }
}
