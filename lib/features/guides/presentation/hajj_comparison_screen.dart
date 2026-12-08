import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S08c Comparison of Tamattu', Qiraan and Ifraad: one card per row
/// (intention, ihram, Umrah, tawaf, sa'i, hady, sequence), each with the
/// three types. A row that is a ruling still under review says so.
///
/// Cards stack vertically instead of a 3-column table, so the screen fits
/// 320 dp and 2x text in all three languages.
class HajjComparisonScreen extends StatelessWidget {
  const HajjComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S08c',
      title: l10n.hajjCompareTitle,
      children: [
        ContentBuilder(
          builder: (context, content) {
            final Map<String, Guide> guides = {
              for (final String type in AppRoutes.hajjTypes)
                if (content.guide('hajj_$type') case final Guide g) type: g,
            };
            if (guides.isEmpty) {
              return const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PendingNotice.content(),
                  SizedBox(height: AppSpacing.md),
                  PendingSection(),
                ],
              );
            }
            return _Comparison(guides: guides, content: content);
          },
        ),
        SectionHeader(title: l10n.chooseHajjType),
        for (final String type in AppRoutes.hajjTypes) ...[
          AppListCard(
            key: ValueKey('compare-open-$type'),
            leading: KaabaIcon(
              size: AppSizes.iconLg,
              bandColor: context.palette.gold,
            ),
            title: l10n.openGuideOf(l10n.hajjTypeTitle(type)),
            subtitle: l10n.hajjTypeShort(type),
            onTap: () => context.push(AppRoutes.hajjType(type)),
          ),
          const ListGap(),
        ],
      ],
    );
  }
}

class _Comparison extends StatelessWidget {
  const _Comparison({required this.guides, required this.content});

  final Map<String, Guide> guides;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (guides.values.any((g) => content.needsLabel(g.review)))
          const DraftContentNotice(),
        for (final String row in Guide.comparisonRows) ...[
          SectionHeader(title: l10n.comparisonRow(row)),
          AppSurface(
            key: ValueKey('compare-row-$row'),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final MapEntry<String, Guide> e in guides.entries) ...[
                  if (e.key != guides.keys.first)
                    const Divider(height: AppSpacing.lg),
                  _Cell(
                    key: ValueKey('compare-$row-${e.key}'),
                    type: e.key,
                    text: e.value.comparison[row]?.pick(locale),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({super.key, required this.type, required this.text});

  final String type;

  /// Null: the row is a ruling awaiting review.
  final String? text;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final AppLocalizations l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.hajjTypeTitle(type),
          style: t.labelLarge!.copyWith(color: p.goldText),
        ),
        const SizedBox(height: AppSpacing.xxs),
        if (text != null)
          Text(text!, style: t.bodyLarge)
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                AppIcons.pendingReview,
                size: AppSizes.iconMd,
                color: p.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.rulingPendingReview,
                  style: t.bodyMedium!.copyWith(color: p.textSecondary),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
