import 'package:flutter/material.dart';

import '../../../core/audio/audio_controller.dart';
import '../../../core/content/content_models.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// Loads the dua's recording while its page is open and stops it when the
/// page closes (Phase 11). It wraps the whole page, not just the player,
/// because the page list is built lazily: the player is rebuilt as it
/// scrolls in and out of view, and that must not stop the recording.
class DuaAudioBinding extends StatefulWidget {
  const DuaAudioBinding({
    super.key,
    required this.duaId,
    required this.record,
    required this.child,
  });

  final String duaId;
  final AudioRecord? record;
  final Widget child;

  @override
  State<DuaAudioBinding> createState() => _DuaAudioBindingState();
}

class _DuaAudioBindingState extends State<DuaAudioBinding> {
  AudioController? _audio;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_audio != null) return;
    _audio = AppScope.of(context).audio;
    _open();
  }

  @override
  void didUpdateWidget(DuaAudioBinding old) {
    super.didUpdateWidget(old);
    if (old.duaId != widget.duaId) {
      _audio?.close(old.duaId);
      _open();
    }
  }

  void _open() {
    final AudioRecord? r = widget.record;
    if (r?.path == null) return;
    _audio!.open(widget.duaId, r!.path!, knownDuration: r.duration);
  }

  @override
  void dispose() {
    _audio?.close(widget.duaId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The dua's bundled recording (Phase 11). Without a recording it shows a
/// plain notice and no controls, so nothing looks playable that is not.
/// Only one recording plays in the whole app ([DuaAudioBinding] loads it).
class DuaAudioSection extends StatelessWidget {
  const DuaAudioSection({
    super.key,
    required this.dua,
    required this.record,
    this.onPrevious,
    this.onNext,
  });

  final Dua dua;
  final AudioRecord? record;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AudioRecord? record = this.record;
    if (record == null) {
      return InfoNote(
        key: const ValueKey('dua-audio-missing'),
        text: l10n.audioNotAvailable,
      );
    }
    final AudioController audio = AppScope.of(context).audio;
    final String locale = Localizations.localeOf(context).languageCode;
    final TextTheme t = Theme.of(context).textTheme;
    final AppPalette p = context.palette;
    return ListenableBuilder(
      listenable: audio,
      builder: (context, _) {
        final bool mine = audio.isFor(dua.id);
        // Another page may have loaded its own recording while this one
        // was covered (Phase 19, BUG-013). This page is then idle, not
        // "loading", and its first tap loads its recording again.
        final AudioStatus status = mine ? audio.status : AudioStatus.idle;
        Future<void> reopenThen(Future<void> Function() action) async {
          if (!audio.isFor(dua.id) && record.path != null) {
            await audio.open(
              dua.id,
              record.path!,
              knownDuration: record.duration,
            );
          }
          await action();
        }

        final String? reciter = record.reciter.pick(locale);
        return AppSurface(
          key: const ValueKey('dua-audio'),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (reciter != null)
                Text(
                  l10n.audioReciter(reciter),
                  textAlign: TextAlign.center,
                  style: t.bodyMedium!.copyWith(color: p.textSecondary),
                ),
              if (status == AudioStatus.error)
                InfoNote(
                  key: const ValueKey('dua-audio-error'),
                  text: l10n.audioError,
                )
              else ...[
                if (status == AudioStatus.loading)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.audioLoading,
                      key: const ValueKey('dua-audio-loading'),
                      textAlign: TextAlign.center,
                      style: t.bodySmall,
                    ),
                  ),
                AudioPlayerControls(
                  key: const ValueKey('dua-audio-controls'),
                  position: mine ? audio.position : Duration.zero,
                  duration: mine
                      ? audio.duration
                      : (record.duration ?? Duration.zero),
                  isPlaying: mine && audio.isPlaying,
                  speed: audio.speed,
                  onPlayPause: () => reopenThen(audio.togglePlay),
                  onSeek: audio.seek,
                  onSpeedTap: audio.cycleSpeed,
                  onPrevious: onPrevious,
                  onNext: onNext,
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    TextButton.icon(
                      key: const ValueKey('dua-audio-restart'),
                      onPressed: () => reopenThen(audio.restart),
                      icon: const Icon(Icons.replay),
                      label: Text(l10n.audioRestart),
                    ),
                    Semantics(
                      toggled: audio.repeat,
                      child: TextButton.icon(
                        key: const ValueKey('dua-audio-repeat'),
                        onPressed: audio.toggleRepeat,
                        icon: Icon(
                          audio.repeat ? Icons.repeat_one : Icons.repeat,
                          color: audio.repeat ? p.primary : p.textSecondary,
                        ),
                        label: Text(l10n.audioRepeat),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// The dua's Arabic text. While its recording plays, the sentence being
/// recited is highlighted, but only from manually verified segments in
/// the audio manifest; without them the text is shown plainly.
class DuaArabicText extends StatelessWidget {
  const DuaArabicText({super.key, required this.dua, this.record});

  final Dua dua;
  final AudioRecord? record;

  @override
  Widget build(BuildContext context) {
    final String text = dua.arabic!;
    final List<AudioSegment> segments = record?.segments ?? const [];
    if (segments.isEmpty) return ArabicText(text, size: 30);
    final AudioController audio = AppScope.of(context).audio;
    return ListenableBuilder(
      listenable: audio,
      builder: (context, _) {
        final int ms = audio.position.inMilliseconds;
        final AudioSegment? active = audio.isFor(dua.id) && audio.isPlaying
            ? segments.where((s) => ms >= s.startMs && ms < s.endMs).firstOrNull
            : null;
        if (active == null || active.end > text.length) {
          return ArabicText(text, size: 30);
        }
        final AppPalette p = context.palette;
        final TextStyle base = AppTypography.arabic(
          size: 30,
          color: p.textPrimary,
        );
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Text.rich(
            key: const ValueKey('dua-arabic-highlight'),
            TextSpan(
              style: base,
              children: [
                TextSpan(text: text.substring(0, active.start)),
                TextSpan(
                  text: text.substring(active.start, active.end),
                  style: base.copyWith(
                    color: p.primary,
                    backgroundColor: p.primary.withValues(alpha: 0.10),
                  ),
                ),
                TextSpan(text: text.substring(active.end)),
              ],
            ),
            textAlign: TextAlign.center,
            locale: const Locale('ar'),
          ),
        );
      },
    );
  }
}
