import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_policy.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/content/content_types.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/bookmarks_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../../guides/presentation/mistake_card.dart' show EvidenceExpansion;

/// S17 Dua detail (Phase 11): category, large Arabic text (copied by
/// tooling from the linked source, never typed), translation, when it is
/// said, expandable evidence, bookmark and copy actions. Previous / next
/// move through the category.
class DuaDetailScreen extends StatelessWidget {
  const DuaDetailScreen({
    super.key,
    required this.duaId,
    this.showNavigation = true,
  });

  final String duaId;

  /// Previous / next buttons. Off when the dua is opened from a guide step:
  /// there the page shows only the dua that belongs to that step.
  final bool showNavigation;

  // At most 6 digits, so int.parse can never overflow (Phase 19, BUG-011).
  static final RegExp _sample = RegExp(r'^[a-z_]+_sample_(\d{1,6})$');

  @override
  Widget build(BuildContext context) {
    return ContentBuilder(
      builder: (context, content) {
        // Phase 20: sample pages are dev-only; production never shows them
        // or a raw id as the title.
        final bool prod = content.policy.channel == PublicationChannel.prod;
        final RegExpMatch? sample = prod ? null : _sample.firstMatch(duaId);
        final Dua? dua = sample != null ? null : content.dua(duaId);
        if (dua == null) return _pending(context, sample, prod: prod);
        return _DuaPage(
          key: ValueKey(dua.id),
          dua: dua,
          content: content,
          showNavigation: showNavigation,
        );
      },
    );
  }

  /// A sample card or a dua that is not available in this build.
  Widget _pending(
    BuildContext context,
    RegExpMatch? sample, {
    required bool prod,
  }) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S17',
      title: sample != null
          ? l10n.duaSampleTitle(int.parse(sample.group(1)!))
          : prod
          ? l10n.screenDuas
          : l10n.screenDua(duaId),
      children: const [PendingNotice.content()],
    );
  }
}

class _DuaPage extends StatelessWidget {
  const _DuaPage({
    super.key,
    required this.dua,
    required this.content,
    required this.showNavigation,
  });

  final Dua dua;
  final ContentSnapshot content;
  final bool showNavigation;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final BookmarksController bookmarks = AppScope.of(context).bookmarks;
    final String title = dua.title.pick(locale) ?? dua.id;
    final ResolvedTranslation? tr = content.duaTranslation(dua, locale);
    final String? when = dua.context.pick(locale);
    final List<Evidence> evidence = [
      for (final String id in dua.evidenceIds) ?content.evidence(id),
    ];

    // Previous / next walk the whole library in category order and wrap
    // around, so they always work (many categories hold a single dua).
    final List<Dua> library = [
      for (final String c in AppRoutes.duaCategories) ...content.duasIn(c),
    ];
    final int at = library.indexWhere((d) => d.id == dua.id);
    final int n = library.length;
    final Dua? previous = at < 0 || n < 2 ? null : library[(at - 1 + n) % n];
    final Dua? next = at < 0 || n < 2 ? null : library[(at + 1) % n];
    VoidCallback? go(Dua? d) =>
        d == null ? null : () => context.pushReplacement(AppRoutes.dua(d.id));

    return AppScrollPage(
      screenId: 'S17',
      title: title,
      overline: dua.categoryId == null
          ? null
          : l10n.duaCategory(dua.categoryId!),
      actions: [
        IconButton(
          key: const ValueKey('dua-copy'),
          tooltip: l10n.duaCopy,
          onPressed: dua.arabic == null
              ? null
              : () async {
                  await Clipboard.setData(ClipboardData(text: dua.arabic!));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(l10n.duaCopied)));
                },
          icon: const Icon(Icons.copy_rounded),
        ),
        ListenableBuilder(
          listenable: bookmarks,
          builder: (context, _) {
            final bool saved = bookmarks.contains(dua.bookmarkKey);
            return IconButton(
              key: const ValueKey('dua-bookmark'),
              tooltip: saved ? l10n.bookmarkRemove : l10n.bookmarkAdd,
              isSelected: saved,
              onPressed: () async {
                await bookmarks.toggle(dua.bookmarkKey);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        saved
                            ? l10n.bookmarkRemovedNote
                            : l10n.bookmarkSavedNote,
                      ),
                    ),
                  );
              },
              icon: Icon(
                saved ? AppIcons.bookmarkSelected : AppIcons.bookmark,
                color: saved ? p.goldText : null,
              ),
            );
          },
        ),
      ],
      children: [
        if (content.needsLabel(dua.review)) const DraftContentNotice(),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.duaKind(dua.kind ?? ''),
          key: const ValueKey('dua-kind'),
          style: t.labelLarge!.copyWith(color: p.goldText),
        ),
        if (!dua.isRitual) ...[
          const SizedBox(height: AppSpacing.xs),
          InfoNote(
            key: const ValueKey('dua-general-note'),
            text: l10n.duaGeneralNote,
          ),
        ],
        if (dua.arabic != null) ...[
          SectionHeader(title: l10n.arabicTextLabel),
          AppSurface(
            key: const ValueKey('dua-arabic'),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ArabicText(dua.arabic!, size: 30),
          ),
        ],
        // Arabic UI: the original wording is shown alone (decision D-14).
        if (locale != 'ar' && tr != null) ...[
          SectionHeader(title: l10n.translationLabel),
          AppSurface(
            key: const ValueKey('dua-translation'),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(tr.text, style: t.bodyLarge),
                if (tr.isFallback) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    l10n.translationFallback,
                    key: const ValueKey('dua-translation-fallback'),
                    style: t.bodySmall!.copyWith(color: p.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (when != null) ...[
          SectionHeader(title: l10n.duaContextLabel),
          AppSurface(
            key: const ValueKey('dua-context'),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(when, style: t.bodyLarge),
          ),
        ],
        if (evidence.isNotEmpty) ...[
          SectionHeader(title: l10n.referenceLabel),
          EvidenceExpansion(
            key: const ValueKey('dua-evidence'),
            evidence: evidence,
            content: content,
          ),
        ],
        if (showNavigation) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('dua-previous'),
                  onPressed: go(previous),
                  icon: const Icon(AppIcons.previous),
                  label: Text(l10n.duaPrevious),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('dua-next'),
                  onPressed: go(next),
                  icon: const Icon(AppIcons.next),
                  label: Text(l10n.duaNext),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
