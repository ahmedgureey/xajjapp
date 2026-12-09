import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:xajjapp/app.dart';
import 'package:xajjapp/core/audio/audio_controller.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/data/asset_json_loader.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/state/bookmarks_controller.dart';
import 'package:xajjapp/core/state/counter_controller.dart';
import 'package:xajjapp/core/state/guide_session_controller.dart';
import 'package:xajjapp/core/state/settings_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/navigation/app_routes.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

// Phase 11 screens: categories, list, dua detail (evidence, copy,
// bookmark, related steps, previous / next), bookmarks, the missing-audio
// notice and, with a test recording, the player.

Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));
Finder _key(String k) => find.byKey(ValueKey(k));

InMemoryPreferencesStore _store({String locale = 'so', String? theme}) =>
    InMemoryPreferencesStore({
      'settings.v1': jsonEncode({'v': 1, 'locale': locale, 'theme': ?theme}),
    });

Future<void> _reveal(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await _reveal(tester, _key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

/// Serves the real assets, with test recordings added to the audio
/// manifest and named by their duas. The engine is a fake, so no audio
/// file is needed; the bundled files themselves are not changed.
class _WithRecordings extends CachingAssetBundle {
  static const String _talbiyah = 'aud_test_talbiyah';

  static Map<String, Object?> _record(String id, String dua, String folder) => {
    'id': id,
    'duaId': dua,
    'path': 'assets/audio/$folder/$dua.m4a',
    'reciter': {'so': 'Akhriye tijaabo', 'en': 'Test reciter', 'ar': 'قارئ'},
    'durationMs': 20000,
    'license': {'type': 'test', 'holder': 'test', 'permission': 'test'},
    'segments': id == _talbiyah
        ? [
            {'startMs': 0, 'endMs': 5000, 'start': 0, 'end': 8},
          ]
        : <Object?>[],
    'review': {
      'status': 'draft',
      'revision': 1,
      'approvals': <Object?>[],
      'history': [
        {'revision': 1, 'date': '2026-12-09', 'by': 'test', 'change': 't'},
      ],
    },
  };

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final String raw = File(key).readAsStringSync();
    if (key.endsWith('audio_manifest.json')) {
      final Map<String, dynamic> j = jsonDecode(raw) as Map<String, dynamic>;
      j['records'] = [
        _record(_talbiyah, 'dua_talbiyah', 'talbiyah'),
        _record('aud_test_entry', 'dua_masjid_entry', 'umrah'),
        _record('aud_test_exit', 'dua_masjid_exit', 'umrah'),
      ];
      return jsonEncode(j);
    }
    if (key.endsWith('/duas.json')) {
      final Map<String, dynamic> j = jsonDecode(raw) as Map<String, dynamic>;
      const Map<String, String> ids = {
        'dua_talbiyah': _talbiyah,
        'dua_masjid_entry': 'aud_test_entry',
        'dua_masjid_exit': 'aud_test_exit',
      };
      for (final r in j['records'] as List<dynamic>) {
        final String id = (r as Map<String, dynamic>)['id'] as String;
        if (ids.containsKey(id)) r['audioId'] = ids[id];
      }
      return jsonEncode(j);
    }
    return raw;
  }
}

Future<(AppServices, FakeAudioEngine)> _pumpWithAudio(
  WidgetTester tester,
  String location,
) async {
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final InMemoryPreferencesStore store = InMemoryPreferencesStore();
  final AssetJsonLoader loader = AssetJsonLoader(bundle: _WithRecordings());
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
    HagahaApp(services: services, initialLocation: location),
  );
  await tester.pumpAndSettle();
  return (services, engine);
}

void main() {
  group('library screens', () {
    testWidgets('categories show counts; tawaf lists its note', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.duas);
      expect(_screen('S15'), findsOneWidget);
      expect(_key('draft-content'), findsOneWidget);
      expect(find.text('Safarka'), findsOneWidget);
      expect(find.text('2 duco'), findsWidgets);
      await _tap(tester, 'dua-category-tawaf');
      expect(_screen('S16'), findsOneWidget);
      expect(_key('dua-category-note'), findsOneWidget);
      expect(_key('dua-dua_between_corners'), findsOneWidget);
      // No recordings are bundled, so no audio marks.
      expect(find.byIcon(Icons.volume_up_outlined), findsNothing);
    });

    testWidgets('detail: kind, context, evidence, steps, no fake player', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.dua('dua_safa_dhikr'));
      expect(_screen('S17'), findsOneWidget);
      expect(_key('draft-content'), findsOneWidget);
      expect(_key('dua-kind'), findsOneWidget);
      expect(_key('dua-general-note'), findsNothing); // ritual
      expect(_key('dua-arabic'), findsOneWidget);
      expect(find.byType(ArabicText), findsWidgets);
      await _reveal(tester, _key('dua-translation'));
      await _reveal(tester, _key('dua-context'));
      await _reveal(tester, _key('dua-evidence'));
      expect(_key('evidence-h:abu_dawud:1905'), findsNothing); // collapsed
      await _reveal(tester, _key('dua-audio-missing'));
      expect(find.byType(AudioPlayerControls), findsNothing);
      await _tap(tester, 'dua-step-umrah_sai');
      expect(_screen('S10'), findsOneWidget);
    });

    testWidgets('a general dua says it is not required by any rite', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.dua('dua_afw'));
      expect(_key('dua-general-note'), findsOneWidget);
      expect(_key('dua-step-umrah_sai'), findsNothing);
      // Expandable evidence, with its disputed grading listed.
      await _tap(tester, 'dua-evidence');
      await _reveal(tester, _key('evidence-h:tirmidhi:3513'));
    });

    testWidgets('previous / next move through the category', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.dua('dua_masjid_entry'));
      await _reveal(tester, _key('dua-previous'));
      final OutlinedButton prev = tester.widget(_key('dua-previous'));
      expect(prev.onPressed, isNull);
      await _tap(tester, 'dua-next');
      expect(find.text('Ducada ka bixitaanka masjidka'), findsWidgets);
      await _tap(tester, 'dua-next');
      expect(find.text('Magan-galka marka masjidka la galo'), findsWidgets);
      await _reveal(tester, _key('dua-next'));
      final OutlinedButton next = tester.widget(_key('dua-next'));
      expect(next.onPressed, isNull);
    });

    testWidgets('copy puts the exact Arabic text on the clipboard', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      final AppServices s = await pumpApp(
        tester,
        initialLocation: AppRoutes.dua('dua_travel'),
      );
      await tester.tap(_key('dua-copy'));
      await tester.pumpAndSettle();
      expect(copied, s.content.loaded!.dua('dua_travel')!.arabic);
      expect(find.text('Qoraalka Carabiga waa la koobiyay'), findsOneWidget);
    });

    testWidgets('bookmark saves locally and shows on the bookmarks page', (
      tester,
    ) async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final AppServices s = await pumpApp(
        tester,
        store: store,
        initialLocation: AppRoutes.dua('dua_return'),
      );
      await tester.tap(_key('dua-bookmark'));
      await tester.pumpAndSettle();
      expect(s.bookmarks.contains('dua:dua_return'), isTrue);
      final List<Object?> items =
          store.readJson('bookmarks.v1')!['items']! as List<Object?>;
      expect((items.single! as Map)['id'], 'dua:dua_return');
      final IconButton b = tester.widget(_key('dua-bookmark'));
      expect(b.tooltip, 'Ka saar kaydka');

      GoRouter.of(tester.element(_screen('S17'))).go(AppRoutes.bookmarks);
      await tester.pumpAndSettle();
      expect(_key('bookmark-dua:dua_return'), findsOneWidget);
      await tester.tap(_key('bookmark-filter-evidence'));
      await tester.pumpAndSettle();
      expect(_key('bookmarks-empty'), findsOneWidget);
    });

    testWidgets('bookmarks survive a restart', (tester) async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore({
        'bookmarks.v1': '{"version":1,"items":["dua:dua_talbiyah"]}',
      });
      await pumpApp(tester, store: store, initialLocation: AppRoutes.bookmarks);
      expect(_key('bookmark-dua:dua_talbiyah'), findsOneWidget);
      expect(_key('bookmarks-empty'), findsNothing);
    });
  });

  group('languages and themes', () {
    testWidgets('Arabic: right-to-left, Arabic text without translation', (
      tester,
    ) async {
      await pumpApp(
        tester,
        store: _store(locale: 'ar'),
        initialLocation: AppRoutes.dua('dua_travel'),
      );
      expect(directionOf(tester, _screen('S17')), TextDirection.rtl);
      expect(_key('dua-arabic'), findsOneWidget);
      expect(_key('dua-translation'), findsNothing);
      expect(find.text('دعاء السفر'), findsWidgets);
    });

    testWidgets('English: translation next to the Arabic', (tester) async {
      await pumpApp(
        tester,
        store: _store(locale: 'en'),
        initialLocation: AppRoutes.dua('dua_travel'),
      );
      expect(directionOf(tester, _screen('S17')), TextDirection.ltr);
      expect(_key('dua-arabic'), findsOneWidget);
      // Arabic stays right-to-left inside the English page.
      expect(
        directionOf(
          tester,
          find.descendant(
            of: find.byType(ArabicText).first,
            matching: find.byType(Text),
          ),
        ),
        TextDirection.rtl,
      );
      await _reveal(tester, _key('dua-translation'));
      expect(find.textContaining('make this journey easy'), findsOneWidget);
    });

    for (final String theme in ['light', 'dark']) {
      testWidgets('$theme theme, narrow phone, large text: no overflow', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.6;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpApp(
          tester,
          store: _store(theme: theme),
          initialLocation: AppRoutes.dua('dua_la_tuakhidhna'),
        );
        await _reveal(tester, _key('dua-next'));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('accessibility: actions are labelled buttons', (tester) async {
      final SemanticsHandle h = tester.ensureSemantics();
      await pumpApp(tester, initialLocation: AppRoutes.dua('dua_talbiyah'));
      expect(
        tester.getSemantics(_key('dua-copy')),
        isSemantics(tooltip: 'Koobi qoraalka Carabiga', isButton: true),
      );
      expect(
        tester.getSemantics(_key('dua-bookmark')),
        isSemantics(tooltip: 'Kaydi', isButton: true),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      h.dispose();
    });
  });

  group('production', () {
    testWidgets('unapproved duas are not shown', (tester) async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final AssetJsonLoader loader = AssetJsonLoader();
      final AppServices services = AppServices(
        settings: SettingsController(store)..load(),
        jsonLoader: loader,
        store: store,
        content: ContentRepository(loader, channel: PublicationChannel.prod),
        bookmarks: BookmarksController(store)..load(),
        audio: AudioController(FakeAudioEngine.new),
        guide: GuideSessionController(store)..load(),
        counters: CounterController(store)..load(),
      );
      await preloadContent(tester, services);
      await tester.pumpWidget(
        HagahaApp(
          services: services,
          initialLocation: AppRoutes.dua('dua_travel'),
        ),
      );
      await tester.pumpAndSettle();
      expect(_key('pending-content'), findsOneWidget);
      expect(_key('dua-arabic'), findsNothing);
    });
  });

  group('with a test recording', () {
    testWidgets('the list marks it; the player plays, pauses, restarts', (
      tester,
    ) async {
      final (AppServices s, FakeAudioEngine engine) = await _pumpWithAudio(
        tester,
        AppRoutes.duaCategory('talbiyah'),
      );
      expect(_key('dua-has-audio-dua_talbiyah'), findsOneWidget);
      await _tap(tester, 'dua-dua_talbiyah');
      expect(engine.loaded, 'assets/audio/talbiyah/dua_talbiyah.m4a');
      await _reveal(tester, _key('dua-audio-controls'));
      expect(find.text('Akhriyaha: Akhriye tijaabo'), findsOneWidget);
      expect(find.text('0:20'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Daar').first);
      await tester.pump();
      expect(s.audio.isPlaying, isTrue);
      expect(engine.playing, isTrue);

      // Verified segment 0–5 s highlights the first words of the text.
      engine.emitPosition(const Duration(seconds: 2));
      await tester.pump();
      expect(_key('dua-arabic-highlight'), findsOneWidget);
      engine.emitPosition(const Duration(seconds: 7));
      await tester.pump();
      expect(_key('dua-arabic-highlight'), findsNothing);

      await _tap(tester, 'dua-audio-repeat');
      expect(engine.looping, isTrue);
      await _tap(tester, 'dua-audio-restart');
      expect(engine.calls.last, 'play');

      // A phone call pauses playback.
      engine.interrupt();
      await tester.pump();
      expect(s.audio.isPlaying, isFalse);

      // Leaving the page stops the recording.
      GoRouter.of(tester.element(_screen('S17'))).pop();
      await tester.pumpAndSettle();
      expect(s.audio.duaId, isNull);
      expect(engine.calls.last, 'stop');
    });

    testWidgets('next dua loads its own recording and stops the first', (
      tester,
    ) async {
      final (AppServices s, FakeAudioEngine engine) = await _pumpWithAudio(
        tester,
        AppRoutes.dua('dua_masjid_entry'),
      );
      expect(s.audio.isFor('dua_masjid_entry'), isTrue);
      await s.audio.togglePlay();
      await tester.pump();
      await _tap(tester, 'dua-next');
      expect(s.audio.isFor('dua_masjid_exit'), isTrue);
      expect(s.audio.isPlaying, isFalse);
      expect(engine.loaded, 'assets/audio/umrah/dua_masjid_exit.m4a');
      expect(
        engine.calls,
        containsAllInOrder([
          'load assets/audio/umrah/dua_masjid_entry.m4a',
          'play',
          'stop',
          'load assets/audio/umrah/dua_masjid_exit.m4a',
        ]),
      );
    });

    testWidgets('a file that cannot be opened shows an error', (tester) async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final AssetJsonLoader loader = AssetJsonLoader(bundle: _WithRecordings());
      final FakeAudioEngine engine = FakeAudioEngine()..failLoad = true;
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
        HagahaApp(
          services: services,
          initialLocation: AppRoutes.dua('dua_talbiyah'),
        ),
      );
      await tester.pumpAndSettle();
      await _reveal(tester, _key('dua-audio-error'));
      expect(find.byType(AudioPlayerControls), findsNothing);
    });
  });
}
