import 'dart:async';

import 'package:xajjapp/core/audio/audio_engine.dart';

/// In-memory [AudioEngine]: records calls and lets tests drive position
/// and state as a real player would (interruptions, completion, errors).
class FakeAudioEngine implements AudioEngine {
  FakeAudioEngine({this.duration = const Duration(seconds: 20)});

  Duration? duration;
  bool failLoad = false;
  final List<String> calls = [];
  String? loaded;
  double speed = 1;
  bool looping = false;
  bool playing = false;

  final StreamController<Duration> _pos = StreamController.broadcast();
  final StreamController<EngineState> _state = StreamController.broadcast();

  @override
  Stream<Duration> get positionStream => _pos.stream;
  @override
  Stream<EngineState> get stateStream => _state.stream;

  void emitPosition(Duration d) => _pos.add(d);
  void emitState(EngineState s) => _state.add(s);

  /// What `just_audio` does on a phone call or another app's audio.
  void interrupt() {
    playing = false;
    _state.add(EngineState.ready);
  }

  @override
  Future<Duration?> load(String assetPath) async {
    calls.add('load $assetPath');
    if (failLoad) throw Exception('cannot open $assetPath');
    loaded = assetPath;
    return duration;
  }

  @override
  Future<void> play() async {
    calls.add('play');
    playing = true;
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    playing = false;
  }

  @override
  Future<void> seek(Duration position) async => calls.add('seek $position');

  @override
  Future<void> setSpeed(double s) async {
    calls.add('speed $s');
    speed = s;
  }

  @override
  Future<void> setLooping(bool loop) async {
    calls.add('loop $loop');
    looping = loop;
  }

  double volume = 1;

  @override
  Future<void> setVolume(double v) async {
    calls.add('volume $v');
    volume = v;
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    playing = false;
    loaded = null;
  }

  @override
  Future<void> dispose() async {
    await _pos.close();
    await _state.close();
  }
}
