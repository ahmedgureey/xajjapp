import 'dart:async';

import 'package:just_audio/just_audio.dart';

/// What the engine reports while a recording is loaded.
enum EngineState { idle, loading, ready, playing, completed }

/// The playback backend behind [AudioController]: one bundled recording
/// at a time, played from the app's assets (no streaming, no network).
/// Abstract so widget tests run without platform audio.
abstract class AudioEngine {
  Stream<Duration> get positionStream;
  Stream<EngineState> get stateStream;

  /// Loads the asset and returns its duration (null when unknown).
  Future<Duration?> load(String assetPath);
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);
  Future<void> setLooping(bool loop);

  /// 0.0 – 1.0, relative to the phone's own volume.
  Future<void> setVolume(double volume);
  Future<void> stop();
  Future<void> dispose();
}

/// [AudioEngine] on `just_audio` (REQUIREMENTS §9.2). It handles audio
/// interruptions: playback pauses for phone calls and other apps' audio,
/// and when headphones are unplugged.
class JustAudioEngine implements AudioEngine {
  JustAudioEngine() : _player = AudioPlayer(handleInterruptions: true);

  final AudioPlayer _player;

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<EngineState> get stateStream => _player.playerStateStream.map((s) {
    return switch (s.processingState) {
      ProcessingState.idle => EngineState.idle,
      ProcessingState.loading ||
      ProcessingState.buffering => EngineState.loading,
      ProcessingState.completed => EngineState.completed,
      ProcessingState.ready =>
        s.playing ? EngineState.playing : EngineState.ready,
    };
  });

  @override
  Future<Duration?> load(String assetPath) => _player.setAsset(assetPath);

  @override
  Future<void> play() async {
    // just_audio's play() completes when playback ends; do not wait for it.
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> setLooping(bool loop) =>
      _player.setLoopMode(loop ? LoopMode.one : LoopMode.off);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}
