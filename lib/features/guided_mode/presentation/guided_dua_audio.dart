import 'package:flutter/material.dart';

import '../../../core/audio/audio_controller.dart';
import '../../../core/content/content_models.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';

/// Play / pause for a supplication's bundled recording on the guided step
/// (Phase 12, "audio where available"). Shown only when the dua has a
/// recording in the audio manifest; without one nothing looks playable.
///
/// The recording is loaded on the first tap. [GuidedStepAudioScope] stops
/// it when the step changes or the screen closes, so scrolling the lazy
/// list does not interrupt playback.
class GuidedDuaAudioButton extends StatelessWidget {
  const GuidedDuaAudioButton({
    super.key,
    required this.dua,
    required this.record,
  });

  final Dua dua;
  final AudioRecord record;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final AudioController audio = AppScope.of(context).audio;
    return ListenableBuilder(
      listenable: audio,
      builder: (context, _) {
        final bool mine = audio.isFor(dua.id);
        final AudioStatus status = mine ? audio.status : AudioStatus.idle;
        final bool playing = mine && audio.isPlaying;
        if (status == AudioStatus.error) {
          return Tooltip(
            message: l10n.audioError,
            child: Icon(
              AppIcons.error,
              key: ValueKey('guided-dua-audio-error-${dua.id}'),
              color: p.error,
              size: AppSizes.iconMd,
            ),
          );
        }
        return IconButton.filledTonal(
          key: ValueKey('guided-dua-audio-${dua.id}'),
          constraints: const BoxConstraints.tightFor(width: 56, height: 56),
          tooltip: playing ? l10n.audioPause : l10n.audioPlay,
          isSelected: playing,
          onPressed: status == AudioStatus.loading
              ? null
              : () async {
                  final String? path = record.path;
                  if (path == null) return;
                  if (!audio.isFor(dua.id)) {
                    await audio.open(
                      dua.id,
                      path,
                      knownDuration: record.duration,
                    );
                  }
                  await audio.togglePlay();
                },
          icon: status == AudioStatus.loading
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : Icon(playing ? AppIcons.pause : AppIcons.play),
        );
      },
    );
  }
}

/// Stops the step's recordings when the guide moves to another step or
/// the screen closes (page-level lifecycle, as in Phase 11).
class GuidedStepAudioScope extends StatefulWidget {
  const GuidedStepAudioScope({
    super.key,
    required this.stepId,
    required this.duaIds,
    required this.child,
  });

  final String stepId;
  final List<String> duaIds;
  final Widget child;

  @override
  State<GuidedStepAudioScope> createState() => _GuidedStepAudioScopeState();
}

class _GuidedStepAudioScopeState extends State<GuidedStepAudioScope> {
  AudioController? _audio;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio ??= AppScope.of(context).audio;
  }

  void _closeAll(List<String> ids) {
    for (final String id in ids) {
      _audio?.close(id);
    }
  }

  @override
  void didUpdateWidget(GuidedStepAudioScope old) {
    super.didUpdateWidget(old);
    if (old.stepId != widget.stepId) _closeAll(old.duaIds);
  }

  @override
  void dispose() {
    _closeAll(widget.duaIds);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
