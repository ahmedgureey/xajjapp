import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// S17 Dua detail: Arabic text, translation, reference and audio player,
/// with a bookmark action. All four areas are pending: no dua text is
/// typed in code, audio is disabled, and bookmarking is "coming soon".
class DuaDetailScreen extends StatelessWidget {
  const DuaDetailScreen({super.key, required this.duaId});

  final String duaId;

  static final RegExp _sample = RegExp(r'^[a-z_]+_sample_(\d+)$');

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final RegExpMatch? sample = _sample.firstMatch(duaId);
    final String title = sample != null
        ? l10n.duaSampleTitle(int.parse(sample.group(1)!))
        : l10n.screenDua(duaId);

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
        const PendingNotice.content(),
        SectionHeader(title: l10n.arabicTextLabel),
        PendingSection(text: l10n.duaArabicPending),
        SectionHeader(title: l10n.translationLabel),
        PendingSection(text: l10n.translationPending),
        SectionHeader(title: l10n.referenceLabel),
        PendingSection(text: l10n.referencePending, icon: AppIcons.evidence),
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
