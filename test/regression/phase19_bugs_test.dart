import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xajjapp/app.dart';
import 'package:xajjapp/bootstrap.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/state/counter_controller.dart';
import 'package:xajjapp/core/state/search_history_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/fake_audio_engine.dart';

/// Regression tests for the Phase 19 bug register (docs/BUG_REGISTER.md).
/// Stored values below are test fixtures of app state, not content.

Finder _key(String k) => find.byKey(ValueKey(k));
Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));

Map<String, Object> _session(String type, String ritual, String step, int n) =>
    {
      'id': '$type:$step',
      'type': type,
      'ritual': ritual,
      'stepId': step,
      'count': n,
      'status': 'inProgress',
      'updatedAt': '2020-05-01T05:00:00.000Z',
      'undo': <int>[],
    };

String _counters(Map<String, Object> s) => jsonEncode({
  'v': 1,
  'sessions': {s['id']! as String: s},
});

Future<AppServices> _pump(
  WidgetTester tester,
  String location,
  Map<String, String> stored,
) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final AppServices s = await bootstrap(
    store: InMemoryPreferencesStore(stored),
  );
  await tester.runAsync(() => s.content.load());
  await tester.pumpWidget(HagahaApp(services: s, initialLocation: location));
  await tester.pumpAndSettle();
  return s;
}

String _value(WidgetTester tester) =>
    tester.widget<Text>(_key('counter-value')).data ?? '';

void main() {
  group('BUG-001 counter keeps its session at 7/7 and at 0', () {
    testWidgets('default Sa\'i counter, 6 -> 7 stays on the counter', (
      tester,
    ) async {
      await _pump(tester, AppRoutes.saiCounter, {
        'counters.v1': _counters(_session('sai', 'umrah', 'umrah_sai', 6)),
      });
      expect(_screen('S20'), findsOneWidget);
      await tester.tap(_key('counter-increment'));
      await tester.pumpAndSettle();
      expect(_screen('S20'), findsOneWidget);
      expect(_screen('S20c'), findsNothing);
      expect(_value(tester).trim(), startsWith('7'));
    });

    testWidgets('ritual-only Tawaf counter, 6 -> 7 shows the same rite', (
      tester,
    ) async {
      final AppServices s = await _pump(
        tester,
        '${AppRoutes.tawafCounter}?ritual=hajj_tamattu',
        {
          'counters.v1': _counters(
            _session('tawaf', 'hajj_tamattu', 'tamattu_umrah_tawaf', 6),
          ),
        },
      );
      await tester.tap(_key('counter-increment'));
      await tester.pumpAndSettle();
      expect(_value(tester).trim(), startsWith('7'));
      expect(
        s.counters
            .session(
              const CounterRef(
                CounterType.tawaf,
                ritual: 'hajj_tamattu',
                stepId: 'tamattu_umrah_tawaf',
              ),
            )
            .count,
        7,
      );
    });

    testWidgets('default counter, 1 -> 0 stays on the counter', (tester) async {
      await _pump(tester, AppRoutes.saiCounter, {
        'counters.v1': _counters(_session('sai', 'umrah', 'umrah_sai', 1)),
      });
      await tester.tap(_key('counter-decrement'));
      await tester.pumpAndSettle();
      expect(_screen('S20'), findsOneWidget);
      expect(_screen('S20c'), findsNothing);
    });
  });

  group('BUG-002 damaged checklist data does not stop startup', () {
    test('custom of the wrong type is ignored', () async {
      final AppServices s = await bootstrap(
        store: InMemoryPreferencesStore({
          'checklist.v1': jsonEncode({
            'v': 1,
            'checked': ['x'],
            'custom': {'x': 1},
          }),
        }),
      );
      expect(s.checklist.custom, isEmpty);
      expect(s.checklist.isChecked('x'), isTrue);
    });
  });

  group('BUG-010 a stored value of another type reads as missing', () {
    test('non-string settings value', () async {
      SharedPreferences.setMockInitialValues({'settings.v1': 5});
      final SharedPreferencesStore store =
          await SharedPreferencesStore.create();
      expect(store.readJson('settings.v1'), isNull);
      final AppServices s = await bootstrap(store: store);
      expect(s.settings.settings.localeCode, isNotEmpty);
    });
  });

  group('BUG-003 top-level screens keep Back to Home', () {
    testWidgets('Umrah complete -> back to guides -> Back -> Home', (
      tester,
    ) async {
      await _pump(tester, AppRoutes.umrahComplete, {});
      await tester.tap(_key('complete-back'));
      await tester.pumpAndSettle();
      expect(_screen('S05'), findsOneWidget);
      await tester.tap(find.byTooltip('Dib u noqo'));
      await tester.pumpAndSettle();
      expect(_screen('S04'), findsOneWidget);
    });

    testWidgets('guided session -> Pause -> Back -> Home', (tester) async {
      final AppServices s = await _pump(tester, AppRoutes.home, {});
      final String first = s.content.loaded!.stepsOf('umrah').first.id;
      await tester.runAsync(() => s.guide.start('umrah', first));
      final BuildContext ctx = tester.element(_screen('S04'));
      unawaited(GoRouter.of(ctx).push(AppRoutes.guided('umrah')));
      await tester.pumpAndSettle();
      await tester.tap(_key('guided-menu'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is PopupMenuItem<String> && w.value == 'pause',
        ),
      );
      await tester.pumpAndSettle();
      expect(_screen('S13a'), findsOneWidget);
      await tester.tap(find.byTooltip('Dib u noqo'));
      await tester.pumpAndSettle();
      expect(_screen('S04'), findsOneWidget);
    });
  });

  testWidgets('BUG-005 a custom item with an unknown category stays visible', (
    tester,
  ) async {
    await _pump(tester, AppRoutes.checklist, {
      'checklist.v1': jsonEncode({
        'v': 1,
        'checked': <String>[],
        'custom': [
          {
            'id': 'c_orphan',
            'category': 'category_removed_by_update',
            'text': 'TEST FIXTURE item',
            'checked': false,
          },
        ],
      }),
    });
    final Finder item = _key('checklist-item-c_orphan');
    expect(item, findsOneWidget);
  });

  testWidgets('BUG-006 prod: an unknown step shows "not available"', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppServices base = await bootstrap(store: InMemoryPreferencesStore());
    final AppServices s = AppServices(
      settings: base.settings,
      jsonLoader: base.jsonLoader,
      store: base.store,
      content: ContentRepository(
        base.jsonLoader,
        channel: PublicationChannel.prod,
      ),
      bookmarks: base.bookmarks,
      audio: base.audio,
      guide: base.guide,
      counters: base.counters,
      checklist: base.checklist,
    );
    await tester.runAsync(() => s.content.load());
    await tester.pumpWidget(
      HagahaApp(services: s, initialLocation: AppRoutes.step('no_such_step')),
    );
    await tester.pumpAndSettle();
    expect(_key('content-unavailable'), findsOneWidget);
    expect(find.textContaining('no_such_step'), findsNothing);
  });

  testWidgets('BUG-011 an over-long sample dua id does not crash', (
    tester,
  ) async {
    await _pump(tester, AppRoutes.dua('x_sample_99999999999999999999'), {});
    expect(tester.takeException(), isNull);
    expect(_screen('S17'), findsOneWidget);
  });

  test('BUG-012 search history never splits an emoji', () async {
    final SearchHistoryController h = SearchHistoryController(
      InMemoryPreferencesStore(),
    );
    final String q = '${'a' * (SearchHistoryController.maxLength - 1)}😀';
    await h.add(q);
    final String saved = h.recent.first;
    final int last = saved.codeUnitAt(saved.length - 1);
    expect(last >= 0xD800 && last <= 0xDBFF, isFalse);
  });

  test('BUG-014 a theme change keeps the speed chosen in the player', () async {
    final AppServices s = await bootstrap(
      store: InMemoryPreferencesStore(),
      audioEngine: FakeAudioEngine.new,
    );
    await s.audio.cycleSpeed();
    final double chosen = s.audio.speed;
    expect(chosen, isNot(1.0));
    await s.settings.setThemeMode(ThemeMode.dark);
    expect(s.audio.speed, chosen);
  });
}
