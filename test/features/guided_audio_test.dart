import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/app.dart';
import 'package:xajjapp/core/audio/audio_controller.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/data/asset_json_loader.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/state/bookmarks_controller.dart';
import 'package:xajjapp/core/state/counter_controller.dart';
import 'package:xajjapp/core/state/guide_session_controller.dart';
import 'package:xajjapp/core/state/settings_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

String _guide(String step) => jsonEncode({
  'v': 1,
  'mode': 'guided',
  'guide': {
    'ritual': 'umrah',
    'status': 'active',
    'stepId': step,
    'completed': <String>[],
    'startedAt': '2027-05-01T00:00:00.000Z',
    'updatedAt': '2027-05-01T00:00:00.000Z',
  },
});

/// The real content plus one test recording for `dua_between_corners`
/// (a step dua of `umrah_tawaf`). The engine is a fake, so no audio file
/// is needed and the bundled files are not changed.
class _WithRecording extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final String raw = File(key).readAsStringSync();
    if (key.endsWith('audio_manifest.json')) {
      final Map<String, dynamic> j = jsonDecode(raw) as Map<String, dynamic>;
      j['records'] = [
        {
          'id': 'aud_test_corners',
          'duaId': 'dua_between_corners',
          'path': 'assets/audio/umrah/dua_between_corners.m4a',
          'reciter': {'so': 'Akhriye tijaabo', 'en': 'Test', 'ar': 'قارئ'},
          'durationMs': 20000,
          'license': {'type': 'test', 'holder': 'test', 'permission': 'test'},
          'segments': <Object?>[],
          'review': {
            'status': 'draft',
            'revision': 1,
            'approvals': <Object?>[],
            'history': [
              {
                'revision': 1,
                'date': '2026-12-09',
                'by': 'test',
                'change': 't',
              },
            ],
          },
        },
      ];
      return jsonEncode(j);
    }
    if (key.endsWith('/duas.json')) {
      final Map<String, dynamic> j = jsonDecode(raw) as Map<String, dynamic>;
      for (final r in j['records'] as List<dynamic>) {
        final Map<String, dynamic> m = r as Map<String, dynamic>;
        if (m['id'] == 'dua_between_corners') m['audioId'] = 'aud_test_corners';
      }
      return jsonEncode(j);
    }
    return raw;
  }
}

Future<(AppServices, FakeAudioEngine)> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final InMemoryPreferencesStore store = InMemoryPreferencesStore({
    'guided.v1': _guide('umrah_tawaf'),
  });
  final AssetJsonLoader loader = AssetJsonLoader(bundle: _WithRecording());
  final FakeAudioEngine engine = FakeAudioEngine();
  final AppServices services = AppServices(
    settings: SettingsController(store)..load(),
    jsonLoader: loader,
    store: store,
    content: ContentRepository(loader),
    bookmarks: BookmarksController(store)..load(),
    audio: AudioController(() => engine),
    guide: GuideSessionController(store)..load(),
    counters: CounterController(store)..load(),
  );
  await preloadContent(tester, services);
  await tester.pumpWidget(
    HagahaApp(services: services, initialLocation: AppRoutes.guided('umrah')),
  );
  await tester.pumpAndSettle();
  return (services, engine);
}

void main() {
  testWidgets('no recording: the guided step shows no play button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      store: InMemoryPreferencesStore({'guided.v1': _guide('umrah_tawaf')}),
      initialLocation: AppRoutes.guided('umrah'),
    );
    expect(_key('guided-dua-dua_between_corners'), findsOneWidget);
    expect(_key('guided-dua-audio-dua_between_corners'), findsNothing);
    expect(_key('guided-dua-audio-dua_maqam'), findsNothing);
  });

  testWidgets('a recording plays and pauses from the guided step', (
    tester,
  ) async {
    final (AppServices s, FakeAudioEngine engine) = await _pump(tester);
    final Finder play = _key('guided-dua-audio-dua_between_corners');
    expect(play, findsOneWidget);
    expect(_key('guided-dua-audio-dua_maqam'), findsNothing);
    expect(
      tester.getSize(play).height,
      greaterThanOrEqualTo(48),
      reason: 'large tap target',
    );
    await tester.tap(play);
    await tester.pumpAndSettle();
    expect(engine.loaded, 'assets/audio/umrah/dua_between_corners.m4a');
    expect(engine.playing, isTrue);
    expect(s.audio.isFor('dua_between_corners'), isTrue);
    await tester.tap(play);
    await tester.pumpAndSettle();
    expect(engine.playing, isFalse);
    // Playing marks nothing as completed.
    expect(s.guide.session!.completed, isEmpty);
  });

  testWidgets('moving to another step stops the recording', (tester) async {
    final (AppServices s, FakeAudioEngine engine) = await _pump(tester);
    await tester.tap(_key('guided-dua-audio-dua_between_corners'));
    await tester.pumpAndSettle();
    expect(engine.playing, isTrue);
    await tester.tap(_key('guided-next'));
    await tester.pumpAndSettle();
    expect(s.guide.session!.stepId, 'umrah_sai');
    expect(s.audio.duaId, isNull);
    expect(engine.calls, contains('stop'));
    expect(s.guide.session!.completed, isEmpty);
  });

  testWidgets('a recording that cannot load shows an error, not a player', (
    tester,
  ) async {
    final (_, FakeAudioEngine engine) = await _pump(tester);
    engine.failLoad = true;
    await tester.tap(_key('guided-dua-audio-dua_between_corners'));
    await tester.pumpAndSettle();
    expect(_key('guided-dua-audio-error-dua_between_corners'), findsOneWidget);
    expect(_key('guided-dua-audio-dua_between_corners'), findsNothing);
  });
}
