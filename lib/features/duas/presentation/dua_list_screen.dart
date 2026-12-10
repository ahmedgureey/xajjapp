import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/content/content_types.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S16 Duas of one category. Duas from the content files are listed with
/// their review label. A category with none yet shows sample cards (dev
/// channel only; never in production) that are labelled "SAMPLE — NOT APPROVED CONTENT" on every card. Phase 11
/// adds the category note and each dua's kind.
class DuaListScreen extends StatelessWidget {
  const DuaListScreen({super.key, required this.category});

  final String category;

  /// Number of layout-only sample cards per empty category.
  static const int sampleCount = 3;

  static String sampleId(String category, int number) =>
      '${category}_sample_$number';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return ContentBuilder(
      builder: (context, content) {
        final List<Dua> duas = content.duasIn(category);
        final String? note = content.duaCategory(category)?.note.pick(locale);
        return AppScrollPage(
          screenId: 'S16',
          title: l10n.duaCategory(category),
          children: [
            if (duas.isEmpty)
              const PendingNotice.content()
            else
              const DraftContentNotice(),
            if (note != null && duas.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              InfoNote(key: const ValueKey('dua-category-note'), text: note),
            ],
            const SizedBox(height: AppSpacing.md),
            for (final Dua d in duas) ...[
              DuaCard(dua: d, content: content),
              const ListGap(),
            ],
            // Phase 20: sample cards are layout-only and never appear in a
            // production build; there the pending notice above is enough.
            if (duas.isEmpty &&
                content.policy.channel != PublicationChannel.prod)
              for (int n = 1; n <= sampleCount; n++) ...[
                AppListCard(
                  key: ValueKey('dua-sample-$n'),
                  leading: const Icon(AppIcons.duas),
                  title: l10n.duaSampleTitle(n),
                  subtitle: l10n.placeholderSampleLabel,
                  onTap: () =>
                      context.push(AppRoutes.dua(sampleId(category, n))),
                ),
                const ListGap(),
              ],
          ],
        );
      },
    );
  }
}

/// A dua in a list: title, kind, the opening of the Arabic text (two
/// lines, right-to-left).
class DuaCard extends StatelessWidget {
  const DuaCard({super.key, required this.dua, required this.content});

  final Dua dua;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final String? arabic = dua.arabic;
    return AppSurface(
      key: ValueKey('dua-${dua.id}'),
      onTap: () => context.push(AppRoutes.dua(dua.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SvgIconBadge('duas', size: 40),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dua.title.pick(locale) ?? dua.id,
                      style: t.titleMedium,
                    ),
                    Text(
                      l10n.duaKind(dua.kind ?? ''),
                      style: t.bodySmall!.copyWith(color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
          if (arabic != null && arabic.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                arabic,
                key: ValueKey('dua-preview-${dua.id}'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                locale: const Locale('ar'),
                style: AppTypography.arabic(size: 20, color: p.primaryText),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
