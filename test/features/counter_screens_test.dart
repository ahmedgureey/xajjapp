import 'dart:convert';

import 'package:flutter/material.dart';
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

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));
Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));

/// The counters' clock: each "+" in these tests is 2 s after the last,
/// unless a test taps twice on purpose.
DateTime _now = DateTime.utc(2027, 5, 1, 6);

Future<AppServices> _pump(
  WidgetTester tester,
  String location, {
  Map<String, String> stored = const {},
  bool prod = false,
  Size size = const Size(800, 3000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final InMemoryPreferencesStore store = InMemoryPreferencesStore(stored);
  final AssetJsonLoader loader = AssetJsonLoader();
  final AppServices s = AppServices(
    settings: SettingsController(store)..load(),
    jsonLoader: loader,
    store: store,
    content: ContentRepository(
      loader,
      channel: prod ? PublicationChannel.prod : PublicationChannel.dev,
    ),
    bookmarks: BookmarksController(store)..load(),
    audio: AudioController(FakeAudioEngine.new),
    guide: GuideSessionController(store)..load(),
    counters: CounterController(store, clock: () => _now)..load(),
  );
  await preloadContent(tester, s);
  await tester.pumpWidget(HagahaApp(services: s, initialLocation: location));
  await tester.pumpAndSettle();
  return s;
}

Future<void> _plus(WidgetTester tester) async {
  _now = _now.add(const Duration(seconds: 2));
  await tester.tap(_key('counter-increment'));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

String _value(WidgetTester tester) =>
    tester.widget<Text>(_key('counter-value')).data!;

bool _enabled(WidgetTester tester, String key) =>
    tester
        .widget<Semantics>(
          find
              .descendant(of: _key(key), matching: find.byType(Semantics))
              .first,
        )
        .properties
        .enabled ??
    false;

String _counters(Map<String, Object> sessions) =>
    jsonEncode({'v': 1, 'sessions': sessions});

Map<String, Object> _session(String type, String ritual, String step, int n) =>
    {
      'id': '$type:$step',
      'type': type,
      'ritual': ritual,
      'stepId': step,
      'count': n,
      'status': 'inProgress',
      'updatedAt': '2027-05-01T05:00:00.000Z',
      'undo': <int>[],
    };

String _guide(String ritual, String step) => jsonEncode({
  'v': 1,
  'mode': 'guided',
  'guide': {
    'ritual': ritual,
    'status': 'active',
    'stepId': step,
    'completed': <String>[],
    'startedAt': '2027-05-01T00:00:00.000Z',
    'updatedAt': '2027-05-01T00:00:00.000Z',
  },
});

void main() {
  group('Tawaf counter', () {
    testWidgets('starts at 0/7 and counts to 7 only by taps', (tester) async {
      final AppServices s = await _pump(
        tester,
        '/tools/tawaf?step=umrah_tawaf',
      );
      expect(_screen('S19'), findsOneWidget);
      expect(_value(tester), '0 / 7');
      expect(find.textContaining('Dhagaxa Madow'), findsWidgets);
      expect(_key('illustration-ill_tawaf_top_view'), findsOneWidget);
      for (int i = 1; i <= 7; i++) {
        await _plus(tester);
        expect(_value(tester), '$i / 7');
      }
      expect(_key('counter-complete'), findsOneWidget);
      expect(find.text('Toddobada wareeg waa la tiriyay.'), findsOneWidget);
      expect(_enabled(tester, 'counter-increment'), isFalse);
      await _plus(tester); // disabled: stays at 7
      expect(_value(tester), '7 / 7');
      expect(
        s.counters
            .session(
              const CounterRef(
                CounterType.tawaf,
                ritual: 'umrah',
                stepId: 'umrah_tawaf',
              ),
            )
            .count,
        7,
      );
    });

    testWidgets('a rapid second tap is ignored and explained', (tester) async {
      await _pump(tester, '/tools/tawaf?step=umrah_tawaf');
      await _plus(tester);
      await tester.tap(_key('counter-increment')); // same instant
      await tester.pumpAndSettle();
      expect(_value(tester), '1 / 7');
      expect(_key('counter-ignored'), findsOneWidget);
      await _plus(tester);
      expect(_value(tester), '2 / 7');
      expect(_key('counter-ignored'), findsNothing);
    });

    testWidgets('decrease and undo correct mistakes; 0 is the floor', (
      tester,
    ) async {
      await _pump(tester, '/tools/tawaf?step=umrah_tawaf');
      expect(_enabled(tester, 'counter-decrement'), isFalse);
      expect(_enabled(tester, 'counter-undo'), isFalse);
      expect(_enabled(tester, 'counter-increment'), isTrue);
      await _plus(tester);
      await _plus(tester);
      await tester.tap(_key('counter-decrement'));
      await tester.pumpAndSettle();
      expect(_value(tester), '1 / 7');
      await tester.tap(_key('counter-undo'));
      await tester.pumpAndSettle();
      expect(_value(tester), '2 / 7');
      await tester.tap(_key('counter-decrement'));
      await tester.pumpAndSettle();
      await tester.tap(_key('counter-decrement'));
      await tester.pumpAndSettle();
      expect(_value(tester), '0 / 7');
      expect(_enabled(tester, 'counter-decrement'), isFalse);
    });

    testWidgets('reset asks first', (tester) async {
      await _pump(tester, '/tools/tawaf?step=umrah_tawaf');
      await _plus(tester);
      await _plus(tester);
      await _tap(tester, 'counter-reset');
      expect(find.text('Tirinta dib ma loo bilaabaa?'), findsOneWidget);
      await tester.tap(find.text('Ka noqo'));
      await tester.pumpAndSettle();
      expect(_value(tester), '2 / 7');
      await _tap(tester, 'counter-reset');
      await tester.tap(find.text('Dib u bilow').last);
      await tester.pumpAndSettle();
      expect(_value(tester), '0 / 7');
    });

    testWidgets('a saved count is restored and offered to resume', (
      tester,
    ) async {
      await _pump(
        tester,
        '/tools/tawaf?step=umrah_tawaf',
        stored: {
          'counters.v1': _counters({
            'tawaf:umrah_tawaf': _session('tawaf', 'umrah', 'umrah_tawaf', 3),
          }),
        },
      );
      expect(_value(tester), '3 / 7');
      expect(_key('counter-resume'), findsOneWidget);
      await _plus(tester);
      expect(_value(tester), '4 / 7');
      expect(_key('counter-resume'), findsNothing);
    });

    testWidgets('unsure of the count opens the approved guidance', (
      tester,
    ) async {
      await _pump(tester, '/tools/tawaf?step=umrah_tawaf');
      await _tap(tester, 'counter-unsure');
      expect(_screen('S24b'), findsOneWidget);
    });

    testWidgets('no validity claim; feedback settings', (tester) async {
      final AppServices s = await _pump(
        tester,
        '/tools/tawaf?step=umrah_tawaf',
      );
      expect(_key('counter-no-validity'), findsOneWidget);
      await _tap(tester, 'counter-feedback');
      expect(
        tester.widget<SwitchListTile>(_key('counter-vibrate')).value,
        isTrue,
      );
      expect(
        tester.widget<SwitchListTile>(_key('counter-sound')).value,
        isFalse,
      );
      await _tap(tester, 'counter-sound');
      expect(s.counters.sound, isTrue);
      expect(
        (s.store.readJson('counters.v1')!['feedback']! as Map)['sound'],
        isTrue,
      );
    });
  });

  group('Sa\'i counter', () {
    testWidgets('direction for every passage; ends at Marwah', (tester) async {
      await _pump(tester, '/tools/sai?step=umrah_sai');
      expect(_screen('S20'), findsOneWidget);
      expect(_key('illustration-ill_sai_passages'), findsOneWidget);
      for (int done = 0; done <= 7; done++) {
        final bool atSafa = done.isEven;
        expect(_value(tester), '$done / 7');
        expect(
          find.text('Hadda waxaad joogtaa ${atSafa ? 'Safa' : 'Marwa'}'),
          findsOneWidget,
          reason: 'after $done',
        );
        expect(
          _key('sai-end-${atSafa ? 'safa' : 'marwah'}-here'),
          findsOneWidget,
        );
        if (done < 7) {
          final String from = atSafa ? 'Safa' : 'Marwa';
          final String to = atSafa ? 'Marwa' : 'Safa';
          expect(
            tester.widget<Text>(_key('sai-next-passage')).data,
            'Socodka ${done + 1}: $from → $to',
          );
          expect(
            _key('sai-arrow-${atSafa ? 'to-marwah' : 'to-safa'}'),
            findsOneWidget,
          );
          expect(_key('sai-passage-${done + 1}-current'), findsOneWidget);
          await _plus(tester);
        }
      }
      expect(_key('sai-next-passage'), findsNothing);
      expect(
        find.text(
          'Toddobada socod waa la tiriyay. Waxaad ku dhammaatay Marwa.',
        ),
        findsOneWidget,
      );
      for (int n = 1; n <= 7; n++) {
        expect(_key('sai-passage-$n-done'), findsOneWidget);
      }
    });

    testWidgets('undo restores the direction', (tester) async {
      await _pump(tester, '/tools/sai?step=umrah_sai');
      await _plus(tester);
      await _plus(tester);
      await _plus(tester);
      expect(
        tester.widget<Text>(_key('sai-next-passage')).data,
        'Socodka 4: Marwa → Safa',
      );
      await tester.tap(_key('counter-undo'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(_key('sai-next-passage')).data,
        'Socodka 3: Safa → Marwa',
      );
      expect(find.text('Hadda waxaad joogtaa Safa'), findsOneWidget);
    });
  });

  group('sessions', () {
    testWidgets('each step keeps its own count', (tester) async {
      final AppServices s = await _pump(
        tester,
        '/tools/tawaf?step=umrah_tawaf',
      );
      await _plus(tester);
      await _plus(tester);
      final GoRouter router = GoRouter.of(tester.element(_screen('S19')));
      router.go('/tools/tawaf?step=tamattu_ifadah');
      await tester.pumpAndSettle();
      expect(_value(tester), '0 / 7');
      await _plus(tester);
      router.go('/tools/sai?step=umrah_sai');
      await tester.pumpAndSettle();
      expect(_value(tester), '0 / 7');
      router.go('/tools/tawaf?step=umrah_tawaf');
      await tester.pumpAndSettle();
      expect(_value(tester), '2 / 7');
      expect(s.counters.sessions.length, 2);
    });

    testWidgets('practice is separate and never saved', (tester) async {
      final AppServices s = await _pump(tester, '/tools/tawaf?practice=1');
      expect(_key('counter-practice-note'), findsOneWidget);
      await _plus(tester);
      await _plus(tester);
      expect(_value(tester), '2 / 7');
      expect(s.store.readJson('counters.v1'), isNull);
      expect(s.counters.sessions, isEmpty);
    });

    testWidgets('a step that is not counted with this counter is refused', (
      tester,
    ) async {
      await _pump(tester, '/tools/tawaf?step=umrah_sai');
      expect(_screen('S19c'), findsOneWidget);
    });

    testWidgets('no guide, nothing started: choose a step', (tester) async {
      await _pump(tester, AppRoutes.tawafCounter);
      expect(_screen('S19c'), findsOneWidget);
      expect(_key('counter-choose-tamattu_farewell'), findsOneWidget);
      await _tap(tester, 'counter-choose-umrah_tawaf');
      expect(_screen('S19'), findsOneWidget);
      expect(find.text('Cumrada · Dawaafka'), findsOneWidget);
    });

    testWidgets('an unfinished count opens directly', (tester) async {
      await _pump(
        tester,
        AppRoutes.saiCounter,
        stored: {
          'counters.v1': _counters({
            'sai:qiran_sai_late': _session(
              'sai',
              'hajj_qiran',
              'qiran_sai_late',
              5,
            ),
          }),
        },
      );
      expect(_screen('S20'), findsOneWidget);
      expect(_value(tester), '5 / 7');
    });

    testWidgets('an open guide picks its next counted step', (tester) async {
      await _pump(
        tester,
        AppRoutes.tawafCounter,
        stored: {'guided.v1': _guide('hajj_qiran', 'qiran_arafah')},
      );
      expect(_screen('S19'), findsOneWidget);
      expect(find.textContaining('Xajka Qiraan · '), findsOneWidget);
      // Switching to Sa'i stays in the same ritual.
      await _tap(tester, 'counter-type');
      await tester.tap(find.text('Saciga').first);
      await tester.pumpAndSettle();
      expect(_screen('S20'), findsOneWidget);
      expect(find.textContaining('Xajka Qiraan · '), findsOneWidget);
    });

    testWidgets('Home shows an unfinished count', (tester) async {
      await _pump(
        tester,
        AppRoutes.home,
        stored: {
          'counters.v1': _counters({
            'tawaf:umrah_tawaf': _session('tawaf', 'umrah', 'umrah_tawaf', 4),
          }),
        },
      );
      await tester.scrollUntilVisible(_key('home-continue-counter'), 200);
      await Scrollable.ensureVisible(
        tester.element(_key('home-continue-counter')),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(_key('home-continue-counter'));
      await tester.pumpAndSettle();
      expect(_value(tester), '4 / 7');
    });
  });

  group('guide integration', () {
    testWidgets('guided step -> its counter -> 7/7 -> mark only on tap', (
      tester,
    ) async {
      final AppServices s = await _pump(
        tester,
        AppRoutes.guided('umrah'),
        stored: {'guided.v1': _guide('umrah', 'umrah_tawaf')},
      );
      expect(
        find.descendant(
          of: _key('guided-counter'),
          matching: find.text('Lama bilaabin'),
        ),
        findsOneWidget,
      );
      await _tap(tester, 'guided-counter');
      expect(_screen('S19'), findsOneWidget);
      for (int i = 0; i < 7; i++) {
        await _plus(tester);
      }
      expect(s.guide.session!.completed, isEmpty, reason: '7/7 marks nothing');
      await _tap(tester, 'counter-mark-step');
      expect(s.guide.session!.completed, {'umrah_tawaf'});
      expect(_key('counter-step-marked'), findsOneWidget);
      await _tap(tester, 'counter-back-to-guide');
      expect(_screen('S13'), findsOneWidget);
      expect(
        find.descendant(
          of: _key('guided-counter'),
          matching: find.text('Waa la dhammeeyay'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('learning step opens practice, not the real session', (
      tester,
    ) async {
      final AppServices s = await _pump(
        tester,
        AppRoutes.step('ifrad_sai_late'),
      );
      await tester.scrollUntilVisible(_key('step-counter'), 200);
      await _tap(tester, 'step-counter');
      expect(_screen('S20'), findsOneWidget);
      expect(_key('counter-practice-note'), findsOneWidget);
      await _plus(tester);
      expect(s.counters.sessions, isEmpty);
    });
  });

  testWidgets('production: unapproved steps cannot be counted', (tester) async {
    await _pump(tester, AppRoutes.tawafCounter, prod: true);
    expect(_screen('S19c'), findsOneWidget);
    expect(_key('counter-choose-empty'), findsOneWidget);
    expect(_key('counter-choose-practice'), findsOneWidget);
  });

  for (final (String locale, String theme) in [
    ('ar', 'dark'),
    ('en', 'light'),
    ('so', 'dark'),
  ]) {
    testWidgets('Sa\'i counter in $locale / $theme: fits, keeps direction', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(
        tester,
        '/tools/sai?step=umrah_sai',
        size: const Size(320, 568),
        stored: {'settings.v1': '{"v":1,"locale":"$locale","theme":"$theme"}'},
      );
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(_key('sai-track'), 150);
      // Safa is on the left in every language: the picture is not mirrored.
      expect(
        tester.getCenter(_key('sai-end-safa-here')).dx,
        lessThan(tester.getCenter(_key('sai-end-marwah')).dx),
      );
      expect(
        Directionality.of(tester.element(_key('counter-value'))),
        TextDirection.ltr,
      );
      await tester.scrollUntilVisible(_key('counter-instruction'), 150);
      expect(
        directionOf(tester, _key('counter-instruction')),
        locale == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
    });
  }

  testWidgets('counter controls are labelled and large', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await _pump(tester, '/tools/tawaf?step=umrah_tawaf');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(tester.getSize(_key('counter-increment')).width, 128);
    expect(
      tester.getSemantics(_key('counter-increment')),
      isSemantics(label: 'Ku dar hal wareeg', isButton: true, isEnabled: true),
    );
    handle.dispose();
  });
}
