import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/audio/audio_controller.dart';
import 'package:xajjapp/core/audio/audio_engine.dart';

import '../helpers/fake_audio_engine.dart';

// Phase 11: the single app-wide player, on a fake engine (no platform
// audio, no network: everything is a bundled asset path).

void main() {
  late FakeAudioEngine engine;
  late AudioController audio;
  int engines = 0;

  setUp(() {
    engines = 0;
    engine = FakeAudioEngine();
    audio = AudioController(() {
      engines++;
      return engine;
    });
  });

  tearDown(() => audio.dispose());

  test('nothing touches the engine until a recording is opened', () {
    expect(engines, 0);
    expect(audio.status, AudioStatus.idle);
  });

  test('open loads the asset paused, with its duration', () async {
    await audio.open('dua_a', 'assets/audio/duas/dua_a.m4a');
    expect(engine.loaded, 'assets/audio/duas/dua_a.m4a');
    expect(audio.status, AudioStatus.paused);
    expect(audio.duration, const Duration(seconds: 20));
    expect(audio.isFor('dua_a'), isTrue);
    expect(engine.playing, isFalse);
  });

  test('play, pause, resume', () async {
    await audio.open('dua_a', 'a.m4a');
    await audio.togglePlay();
    expect(audio.isPlaying, isTrue);
    expect(engine.playing, isTrue);
    await audio.togglePlay();
    expect(audio.status, AudioStatus.paused);
    expect(engine.playing, isFalse);
    engine.calls.clear();
    await audio.togglePlay();
    expect(engine.calls, ['play']); // resumes where it was
  });

  test('restart seeks to zero and plays', () async {
    await audio.open('dua_a', 'a.m4a');
    engine.emitPosition(const Duration(seconds: 8));
    await Future<void>.delayed(Duration.zero);
    expect(audio.position, const Duration(seconds: 8));
    await audio.restart();
    expect(audio.position, Duration.zero);
    expect(engine.calls.sublist(engine.calls.length - 2), [
      'seek 0:00:00.000000',
      'play',
    ]);
  });

  test('seek is clamped to the recording', () async {
    await audio.open('dua_a', 'a.m4a');
    await audio.seek(const Duration(seconds: 99));
    expect(audio.position, const Duration(seconds: 20));
    await audio.seek(const Duration(seconds: -3));
    expect(audio.position, Duration.zero);
  });

  test('speed cycles and repeat toggles, also before loading', () async {
    await audio.cycleSpeed();
    expect(audio.speed, 1.25);
    await audio.toggleRepeat();
    await audio.open('dua_a', 'a.m4a');
    expect(engine.speed, 1.25);
    expect(engine.looping, isTrue);
    await audio.cycleSpeed();
    await audio.cycleSpeed();
    expect(audio.speed, 0.75);
    expect(engine.speed, 0.75);
  });

  test('completion, then play starts again from the beginning', () async {
    await audio.open('dua_a', 'a.m4a');
    await audio.togglePlay();
    engine.emitState(EngineState.completed);
    await Future<void>.delayed(Duration.zero);
    expect(audio.status, AudioStatus.completed);
    expect(audio.position, audio.duration);
    await audio.togglePlay();
    expect(audio.isPlaying, isTrue);
    expect(audio.position, Duration.zero);
  });

  test('an interruption (phone call) pauses', () async {
    await audio.open('dua_a', 'a.m4a');
    await audio.togglePlay();
    engine.interrupt();
    await Future<void>.delayed(Duration.zero);
    expect(audio.status, AudioStatus.paused);
    expect(audio.isPlaying, isFalse);
  });

  test('only one recording at a time', () async {
    await audio.open('dua_a', 'a.m4a');
    await audio.togglePlay();
    await audio.open('dua_b', 'b.m4a');
    expect(engine.calls, containsAllInOrder(['play', 'stop', 'load b.m4a']));
    expect(audio.isFor('dua_a'), isFalse);
    expect(audio.isFor('dua_b'), isTrue);
    expect(audio.isPlaying, isFalse);
    expect(engines, 1);
  });

  test('close stops only its own recording', () async {
    await audio.open('dua_b', 'b.m4a');
    await audio.togglePlay();
    await audio.close('dua_a'); // an older screen leaving
    expect(audio.isPlaying, isTrue);
    await audio.close('dua_b');
    expect(audio.status, AudioStatus.idle);
    expect(audio.duaId, isNull);
    expect(engine.playing, isFalse);
  });

  test('a missing or broken file shows an error, not a crash', () async {
    engine.failLoad = true;
    await audio.open('dua_a', 'missing.m4a');
    expect(audio.status, AudioStatus.error);
    await audio.togglePlay(); // ignored
    expect(engine.calls.where((c) => c == 'play'), isEmpty);
    // Opening again retries.
    engine.failLoad = false;
    await audio.open('dua_a', 'missing.m4a');
    expect(audio.status, AudioStatus.paused);
  });
}
