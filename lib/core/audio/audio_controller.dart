import 'dart:async';

import 'package:flutter/foundation.dart';

import 'audio_engine.dart';

enum AudioStatus { idle, loading, paused, playing, completed, error }

/// App-wide player for bundled dua recordings (Phase 11).
///
/// Only one recording is ever loaded, so opening another stops the
/// current one. Screens call [open] with the dua and its asset and [close]
/// when they leave; previous / next are handled by the screen, which opens
/// the neighbouring dua.
class AudioController extends ChangeNotifier {
  AudioController(this._create);

  /// Creates the engine on first use, so nothing touches platform audio
  /// until a recording is actually opened.
  final AudioEngine Function() _create;
  AudioEngine? _engine;
  final List<StreamSubscription<Object?>> _subs = [];

  static const List<double> speeds = [0.75, 1.0, 1.25, 1.5];

  String? _duaId;
  AudioStatus _status = AudioStatus.idle;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _speed = 1.0;
  bool _repeat = false;
  double _volume = 1.0;

  /// The dua whose recording is loaded.
  String? get duaId => _duaId;
  AudioStatus get status => _status;
  Duration get position => _position;
  Duration get duration => _duration;
  double get speed => _speed;
  bool get repeat => _repeat;
  double get volume => _volume;
  bool get isPlaying => _status == AudioStatus.playing;

  bool isFor(String duaId) => _duaId == duaId;

  AudioEngine get _e {
    final AudioEngine? e = _engine;
    if (e != null) return e;
    final AudioEngine created = _create();
    _subs
      ..add(created.positionStream.listen(_onPosition))
      ..add(created.stateStream.listen(_onState));
    return _engine = created;
  }

  void _onPosition(Duration p) {
    if (_duaId == null) return;
    _position = p > _duration && _duration > Duration.zero ? _duration : p;
    notifyListeners();
  }

  void _onState(EngineState s) {
    if (_duaId == null || _status == AudioStatus.error) return;
    final AudioStatus next = switch (s) {
      EngineState.idle || EngineState.ready => AudioStatus.paused,
      EngineState.loading => AudioStatus.loading,
      EngineState.playing => AudioStatus.playing,
      EngineState.completed => AudioStatus.completed,
    };
    if (next == _status) return;
    _status = next;
    if (next == AudioStatus.completed) _position = _duration;
    notifyListeners();
  }

  /// Loads [assetPath] for [duaId] (stopping any other recording) without
  /// starting it. Calling it again for the loaded dua does nothing.
  Future<void> open(
    String duaId,
    String assetPath, {
    Duration? knownDuration,
  }) async {
    if (_duaId == duaId && _status != AudioStatus.error) return;
    // The loaded dua changes at once, so a page that is closing (and
    // calls close with its own id) cannot stop the new recording.
    final bool wasLoaded = _duaId != null;
    _duaId = duaId;
    _status = AudioStatus.loading;
    _position = Duration.zero;
    _duration = knownDuration ?? Duration.zero;
    notifyListeners();
    if (wasLoaded) await _stopEngine();
    if (_duaId != duaId) return;
    try {
      final Duration? d = await _e.load(assetPath);
      if (_duaId != duaId) return; // another dua was opened meanwhile
      if (d != null) _duration = d;
      await _e.setSpeed(_speed);
      await _e.setLooping(_repeat);
      if (_volume != 1.0) await _e.setVolume(_volume);
      _status = AudioStatus.paused;
    } catch (_) {
      if (_duaId != duaId) return;
      _status = AudioStatus.error;
    }
    notifyListeners();
  }

  Future<void> _guard(Future<void> Function(AudioEngine e) action) async {
    if (_duaId == null || _status == AudioStatus.error) return;
    try {
      await action(_e);
    } catch (_) {
      _status = AudioStatus.error;
      notifyListeners();
    }
  }

  /// Play, pause or resume; after the end it starts again.
  Future<void> togglePlay() => _guard((e) async {
    switch (_status) {
      case AudioStatus.playing:
        _status = AudioStatus.paused;
        notifyListeners();
        await e.pause();
      case AudioStatus.completed:
        await e.seek(Duration.zero);
        _position = Duration.zero;
        _status = AudioStatus.playing;
        notifyListeners();
        await e.play();
      case AudioStatus.paused:
        _status = AudioStatus.playing;
        notifyListeners();
        await e.play();
      case AudioStatus.idle || AudioStatus.loading || AudioStatus.error:
        break;
    }
  });

  /// Back to the beginning and play.
  Future<void> restart() => _guard((e) async {
    await e.seek(Duration.zero);
    _position = Duration.zero;
    _status = AudioStatus.playing;
    notifyListeners();
    await e.play();
  });

  Future<void> seek(Duration to) => _guard((e) async {
    final Duration clamped = to < Duration.zero
        ? Duration.zero
        : (_duration > Duration.zero && to > _duration ? _duration : to);
    _position = clamped;
    if (_status == AudioStatus.completed) _status = AudioStatus.paused;
    notifyListeners();
    await e.seek(clamped);
  });

  /// Cycles through [speeds].
  Future<void> cycleSpeed() async {
    final int i = speeds.indexOf(_speed);
    _speed = speeds[(i + 1) % speeds.length];
    notifyListeners();
    await _guard((e) => e.setSpeed(_speed));
  }

  Future<void> toggleRepeat() async {
    _repeat = !_repeat;
    notifyListeners();
    await _guard((e) => e.setLooping(_repeat));
  }

  /// Applies the defaults chosen in Settings (speed, repeat, volume) to
  /// the loaded recording and the next ones. It never starts playback.
  Future<void> applyPreferences({
    required double speed,
    required bool repeat,
    required double volume,
  }) async {
    final bool changed =
        speed != _speed || repeat != _repeat || volume != _volume;
    if (!changed) return;
    final bool v = volume != _volume;
    _speed = speed;
    _repeat = repeat;
    _volume = volume;
    notifyListeners();
    await _guard((e) async {
      await e.setSpeed(_speed);
      await e.setLooping(_repeat);
      if (v) await e.setVolume(_volume);
    });
  }

  /// Pauses (for example when the app is interrupted by the screen).
  Future<void> pause() async {
    if (_status != AudioStatus.playing) return;
    await _guard((e) async {
      _status = AudioStatus.paused;
      notifyListeners();
      await e.pause();
    });
  }

  /// Stops and unloads if [duaId] is the loaded recording (a screen
  /// leaving). Another screen's recording is left alone.
  Future<void> close(String duaId) async {
    if (_duaId != duaId) return;
    _duaId = null;
    _status = AudioStatus.idle;
    _position = Duration.zero;
    _duration = Duration.zero;
    notifyListeners();
    await _stopEngine();
  }

  Future<void> _stopEngine() async {
    final AudioEngine? e = _engine;
    if (e == null) return;
    try {
      await e.stop();
    } catch (_) {
      // Stopping a failed source is not an error worth showing.
    }
  }

  @override
  void dispose() {
    for (final StreamSubscription<Object?> s in _subs) {
      s.cancel();
    }
    _engine?.dispose();
    super.dispose();
  }
}
