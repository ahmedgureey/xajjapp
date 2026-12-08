import 'package:flutter/material.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_repository.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// S17 Dua detail: Arabic text, translation, reference and audio player,
/// with a bookmark action. A dua from the content files shows its Arabic
/// wording (copied by tooling from the linked source, never typed) and its
/// evidence; anything missing stays pending. Audio is disabled and
/// bookmarking is "coming soon".
class DuaDetailScreen extends StatelessWidget {
  const DuaDetailScreen({super.key, required this.duaId});

  final String duaId;

  static final RegExp _sample = RegExp(r'^[a-z_]+_sample_(\d+)$');

  @override
  Widget build(BuildContext context) {
    return ContentBuilder(
      builder: (context, content) {
        final Dua? dua = _sample.hasMatch(duaId) ? null : content.dua(duaId);
        return _page(context, content, dua);
      },
    );
  }

  Widget _page(BuildContext context, ContentSnapshot content, Dua? dua) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final String locale = Localizations.localeOf(context).languageCode;
    final RegExpMatch? sample = _sample.firstMatch(duaId);
    final String title =
        dua?.title.pick(locale) ??
        (sample != null
            ? l10n.duaSampleTitle(int.parse(sample.group(1)!))
            : l10n.screenDua(duaId));
    final List<Evidence> evidence = [
      for (final String id in dua?.evidenceIds ?? const <String>[])
        ?content.evidence(id),
    ];

    return AppScrollPage(
      screenId: 'S17',
      title: title,
      actions: [
        IconButton(
          key: const ValueKey('dua-bookmark'),
          tooltip: l10n.bookmarkComingSoon,
          onPressed: null,
          icon: const Icon(AppIcons.bookmark),
        ),
      ],
      children: [
        if (dua == null)
          const PendingNotice.content()
        else if (content.needsLabel(dua.review))
          const DraftContentNotice(),
        SectionHeader(title: l10n.arabicTextLabel),
        if (dua?.arabic != null)
          AppSurface(
            key: const ValueKey('dua-arabic'),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ArabicText(dua!.arabic!, size: 26),
          )
        else
          PendingSection(
            key: const ValueKey('dua-arabic-pending'),
            text: l10n.duaArabicPending,
          ),
        SectionHeader(title: l10n.translationLabel),
        PendingSection(text: l10n.translationPending),
        SectionHeader(title: l10n.referenceLabel),
        if (evidence.isEmpty)
          PendingSection(text: l10n.referencePending, icon: AppIcons.evidence)
        else
          for (int i = 0; i < evidence.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            EvidenceView(evidence: evidence[i], content: content),
          ],
        SectionHeader(title: l10n.settingsAudio),
        // Shown disabled so the layout can be reviewed; no audio is bundled.
        Semantics(
          enabled: false,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.45,
              child: AudioPlayerControls(
                key: const ValueKey('dua-audio-disabled'),
                position: Duration.zero,
                duration: Duration.zero,
                isPlaying: false,
                speed: 1,
                onPlayPause: () {},
                onSeek: (_) {},
                onSpeedTap: () {},
              ),
            ),
          ),
        ),
        Text(
          l10n.audioPendingNote,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: p.textSecondary),
        ),
      ],
    );
  }
}
