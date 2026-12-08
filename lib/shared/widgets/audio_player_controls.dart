import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';

/// Audio controls from the reference: seek bar with times, previous /
/// play-pause / next, and a speed chip. Visual only; it is connected to
/// `just_audio` in Phase 14.
class AudioPlayerControls extends StatelessWidget {
  const AudioPlayerControls({
    super.key,
    required this.position,
    required this.duration,
    required this.isPlaying,
    required this.speed,
    required this.onPlayPause,
    required this.onSeek,
    required this.onSpeedTap,
    this.onPrevious,
    this.onNext,
  });

  final Duration position;
  final Duration duration;
  final bool isPlaying;
  final double speed;
  final VoidCallback onPlayPause;
  final ValueChanged<Duration> onSeek;
  final VoidCallback onSpeedTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  static String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final AppLocalizations l10n = context.l10n;
    final double max = duration.inMilliseconds.toDouble().clamp(
      1,
      double.infinity,
    );
    final String speedText =
        '${speed.toStringAsFixed(speed == speed.roundToDouble() ? 1 : 2)}x';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Seek bar is LTR in every language, like media players on both platforms.
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              Slider(
                value: position.inMilliseconds.toDouble().clamp(0, max),
                max: max,
                onChanged: (v) => onSeek(Duration(milliseconds: v.round())),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(_fmt(position), style: t.bodySmall),
                      ),
                    ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(_fmt(duration), style: t.bodySmall),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              // Scales down on very narrow screens instead of overflowing.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      iconSize: AppSizes.iconXl,
                      tooltip: l10n.audioPrevious,
                      onPressed: onPrevious,
                      icon: const Icon(AppIcons.previous),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Tooltip(
                      message: isPlaying ? l10n.audioPause : l10n.audioPlay,
                      child: Semantics(
                        button: true,
                        label: isPlaying ? l10n.audioPause : l10n.audioPlay,
                        excludeSemantics: true,
                        child: Material(
                          color: p.primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onPlayPause,
                            child: SizedBox.square(
                              dimension: AppSizes.counterButton,
                              child: Icon(
                                isPlaying ? AppIcons.pause : AppIcons.play,
                                color: p.onPrimary,
                                size: 40,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    IconButton(
                      iconSize: AppSizes.iconXl,
                      tooltip: l10n.audioNext,
                      onPressed: onNext,
                      icon: const Icon(AppIcons.next),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          button: true,
          label: l10n.audioSpeed(speedText),
          excludeSemantics: true,
          child: TextButton(
            onPressed: onSpeedTap,
            child: Text(speedText, style: t.titleMedium),
          ),
        ),
      ],
    );
  }
}
