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
import 'package:xajjapp/core/theme/design_tokens.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));
Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));

const Map<String, (int, String, String)> _rituals = {
  // ritual: (steps, first step, a step that belongs only to it)
  'hajj_tamattu': (19, 'tamattu_prep', 'tamattu_umrah_tawaf'),
  'hajj_qiran': (17, 'qiran_prep', 'qiran_remain_ihram'),
  'hajj_ifrad': (17, 'ifrad_prep', 'ifrad_sacrifice'),
  'umrah': (8, 'umrah_prep', 'umrah_miqat'),
};

Future<void> _reveal(WidgetTester tester, Finder f) async {
  for (int i = 0; i < 60 && f.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
  await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await _reveal(tester, _key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

/// Taps a button in the fixed bottom bar (always on screen).
Future<void> _bar(WidgetTester tester, String key) async {
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

String _stored(AppServices s) => s.guide.session!.stepId;

String _guide(String ritual, String step, {List<String> done = const []}) =>
    jsonEncode({
      'v': 1,
      'mode': 'guided',
      'guide': {
        'ritual': ritual,
        'status': 'active',
        'stepId': step,
        'completed': done,
        'startedAt': '2027-05-01T00:00:00.000Z',
        'updatedAt': '2027-05-01T00:00:00.000Z',
      },
    });

void main() {
  testWidgets('hub offers the four rituals and their step counts', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.guidedMode);
    expect(_screen('S13a'), findsOneWidget);
    expect(_key('guided-marking-note'), findsOneWidget);
    expect(_key('guided-active'), findsNothing);
    for (final MapEntry<String, (int, String, String)> r in _rituals.entries) {
      await _reveal(tester, _key('guided-${r.key}'));
      expect(
        find.descendant(
          of: _key('guided-${r.key}'),
          matching: find.textContaining('${r.value.$1} tallaabo'),
        ),
        findsOneWidget,
      );
    }
  });

  for (final MapEntry<String, (int, String, String)> r in _rituals.entries) {
    testWidgets('${r.key}: review shows only its own sequence, then starts', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        initialLocation: AppRoutes.guidedReview(r.key),
      );
      expect(_screen('S13b'), findsOneWidget);
      await _reveal(tester, _key('guided-review-${r.value.$3}'));
      // No step of another ritual is listed.
      for (final MapEntry<String, (int, String, String)> o
          in _rituals.entries) {
        if (o.key != r.key) {
          expect(_key('guided-review-${o.value.$3}'), findsNothing);
        }
      }
      expect(s.guide.session, isNull, reason: 'review starts nothing');
      await _bar(tester, 'guided-start');
      expect(_screen('S13'), findsOneWidget);
      expect(s.guide.session!.ritual, r.key);
      expect(_stored(s), r.value.$2);
      expect(find.text('Tallaabada 1 ee ${r.value.$1}'), findsOneWidget);
      expect(_key('guided-previous'), findsOneWidget);
      expect(
        tester.widget<ButtonStyleButton>(_key('guided-previous')).onPressed,
        isNull,
      );
    });
  }

  testWidgets('review of an open guide shows progress and marked steps', (
    tester,
  ) async {
    final AppServices s = await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide(
          'umrah',
          'umrah_ihram',
          done: ['umrah_prep', 'umrah_miqat'],
        ),
      }),
      initialLocation: AppRoutes.guidedReview('umrah'),
    );
    expect(find.text('Horumarka: 2 / 8 (25%)'), findsOneWidget);
    expect(find.text('Sii wad hagaha'), findsOneWidget);
    await _reveal(tester, _key('guided-review-umrah_prep'));
    expect(
      find.descendant(
        of: _key('guided-review-umrah_prep'),
        matching: find.byIcon(AppIcons.checkCircle),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: _key('guided-review-umrah_ihram'),
        matching: find.byIcon(AppIcons.checkCircle),
      ),
      findsNothing,
    );
    // A row opens that step in the guide.
    await _tap(tester, 'guided-review-umrah_tawaf');
    expect(_screen('S13'), findsOneWidget);
    expect(_stored(s), 'umrah_tawaf');
  });

  testWidgets('review without a guide: a row only opens the step to read', (
    tester,
  ) async {
    final AppServices s = await pumpApp(
      tester,
      initialLocation: AppRoutes.guidedReview('hajj_qiran'),
    );
    expect(_key('guided-review-progress'), findsNothing);
    await _tap(tester, 'guided-review-qiran_arafah');
    expect(_screen('S10'), findsOneWidget);
    expect(s.guide.session, isNull);
  });

  testWidgets('next and previous move through steps without marking them', (
    tester,
  ) async {
    final AppServices s = await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('umrah', 'umrah_prep'),
      }),
      initialLocation: AppRoutes.guided('umrah'),
    );
    await _bar(tester, 'guided-next');
    expect(_stored(s), 'umrah_miqat');
    expect(find.text('Tallaabada 2 ee 8'), findsOneWidget);
    await _bar(tester, 'guided-next');
    await _bar(tester, 'guided-next');
    expect(_stored(s), 'umrah_talbiyah');
    await _bar(tester, 'guided-previous');
    expect(_stored(s), 'umrah_ihram');
    expect(s.guide.session!.completed, isEmpty);
    expect(s.store.readJson('progress.v1')?['rituals'], {
      'umrah': <String, Object?>{},
    });
  });

  testWidgets('mark as completed is a toggle chosen by the pilgrim', (
    tester,
  ) async {
    final AppServices s = await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('hajj_tamattu', 'tamattu_arafah'),
      }),
      initialLocation: AppRoutes.guided('hajj_tamattu'),
    );
    expect(find.text('Calaamadee inay dhammaatay'), findsOneWidget);
    await _bar(tester, 'guided-complete');
    expect(s.guide.session!.completed, {'tamattu_arafah'});
    expect(find.text('Waa la dhammeeyay'), findsOneWidget);
    expect(
      find.text('1 ka mid ah 19 tallaabo ayaa la calaamadeeyay'),
      findsOneWidget,
    );
    await _bar(tester, 'guided-complete');
    expect(s.guide.session!.completed, isEmpty);
  });

  testWidgets('the step list jumps to any step (order may vary)', (
    tester,
  ) async {
    final AppServices s = await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('hajj_qiran', 'qiran_prep'),
      }),
      initialLocation: AppRoutes.guided('hajj_qiran'),
    );
    await tester.tap(_key('guided-steps'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      _key('guided-goto-qiran_ifadah'),
      200,
      scrollable: find.descendant(
        of: _key('guided-steps-sheet'),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(_key('guided-goto-qiran_ifadah'));
    await tester.pumpAndSettle();
    expect(_stored(s), 'qiran_ifadah');
    expect(find.text('Tallaabada 12 ee 17'), findsOneWidget);
  });

  testWidgets('the guided step shows essentials; detail is collapsed', (
    tester,
  ) async {
    await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('umrah', 'umrah_tawaf'),
      }),
      initialLocation: AppRoutes.guided('umrah'),
    );
    expect(_key('guided-step-number'), findsOneWidget);
    expect(_key('guided-progress'), findsOneWidget);
    expect(_key('guided-day-location'), findsOneWidget);
    await _reveal(tester, _key('guided-actions'));
    await _reveal(tester, _key('guided-dua-dua_between_corners'));
    await _reveal(tester, _key('guided-details'));
    await _reveal(tester, _key('guided-evidence'));
    // Counters arrive in Phase 13: no button or count yet.
    expect(_key('step-counter'), findsNothing);
    expect(find.textContaining('/7'), findsNothing);
  }, skip: false);

  testWidgets('evidence opens on demand', (tester) async {
    await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('umrah', 'umrah_ihram'),
      }),
      initialLocation: AppRoutes.guided('umrah'),
    );
    await _tap(tester, 'guided-evidence');
    final Finder tile = _key('guided-evidence');
    expect(
      tester.widget<ExpansionTile>(
        find.descendant(of: tile, matching: find.byType(ExpansionTile)).first,
      ),
      isNotNull,
    );
  });

  testWidgets('a saved guide is restored after restart and continues', (
    tester,
  ) async {
    await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide(
          'hajj_ifrad',
          'ifrad_arafah',
          done: ['ifrad_prep', 'ifrad_ihram'],
        ),
      }),
      initialLocation: AppRoutes.guidedMode,
    );
    expect(_key('guided-active'), findsOneWidget);
    expect(
      find.text('2 ka mid ah 17 tallaabo ayaa la calaamadeeyay'),
      findsOneWidget,
    );
    await _tap(tester, 'guided-continue');
    expect(_screen('S13'), findsOneWidget);
    expect(find.text('Tallaabada 7 ee 17'), findsOneWidget);
  });

  testWidgets('home shows the open guide and continues it', (tester) async {
    await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('umrah', 'umrah_sai'),
      }),
    );
    await _tap(tester, 'home-continue-guide');
    expect(_screen('S13'), findsOneWidget);
    expect(find.text('Tallaabada 7 ee 8'), findsOneWidget);
  });

  testWidgets('reset needs confirmation', (tester) async {
    final AppServices s = await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('umrah', 'umrah_sai', done: ['umrah_prep']),
      }),
      initialLocation: AppRoutes.guidedMode,
    );
    await _tap(tester, 'guided-reset');
    expect(find.text('Hagahan dib ma loo dejiyaa?'), findsOneWidget);
    await tester.tap(find.text('Ka noqo'));
    await tester.pumpAndSettle();
    expect(s.guide.session, isNotNull);
    await _tap(tester, 'guided-reset');
    await tester.tap(find.text('Dib u deji').last);
    await tester.pumpAndSettle();
    expect(s.guide.session, isNull);
    expect(_key('guided-active'), findsNothing);
    expect(
      s.store.readJson('progress.v1')?['rituals'] ?? const <String, Object?>{},
      isEmpty,
    );
  });

  testWidgets('changing the ritual asks first and keeps the other guide', (
    tester,
  ) async {
    final AppServices s = await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('umrah', 'umrah_sai', done: ['umrah_prep']),
      }),
      initialLocation: AppRoutes.guidedReview('hajj_tamattu'),
    );
    await _bar(tester, 'guided-start');
    expect(find.text('Cibaadada ma la beddelaa?'), findsOneWidget);
    await tester.tap(find.text('Ka noqo'));
    await tester.pumpAndSettle();
    expect(s.guide.session!.ritual, 'umrah');
    expect(s.guide.session!.completed, {'umrah_prep'});
    await _bar(tester, 'guided-start');
    await tester.tap(find.text('Beddel'));
    await tester.pumpAndSettle();
    expect(s.guide.session!.ritual, 'hajj_tamattu');
    expect(s.guide.session!.completed, isEmpty);
    expect(_screen('S13'), findsOneWidget);
    // Phase 14: the Umrah guide is paused and kept, not deleted.
    expect(s.guide.openFor('umrah')!.completed, {'umrah_prep'});
    expect(s.guide.openFor('umrah')!.status, GuideStatus.paused);
  });

  testWidgets('pause returns to the hub; resume continues', (tester) async {
    final AppServices s = await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('umrah', 'umrah_ihram'),
      }),
      initialLocation: AppRoutes.guided('umrah'),
    );
    await tester.tap(_key('guided-menu'));
    await tester.pumpAndSettle();
    await tester.tap(_key('guided-menu-pause'));
    await tester.pumpAndSettle();
    expect(_screen('S13a'), findsOneWidget);
    expect(s.guide.session!.status, GuideStatus.paused);
    expect(_key('guided-status'), findsOneWidget);
    expect(find.text('Dib u bilow hagaha'), findsOneWidget);
    await _tap(tester, 'guided-continue');
    expect(s.guide.session!.status, GuideStatus.active);
    expect(_stored(s), 'umrah_ihram');
  });

  testWidgets('exit keeps the guide for later', (tester) async {
    final AppServices s = await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('umrah', 'umrah_ihram'),
      }),
      initialLocation: AppRoutes.guided('umrah'),
    );
    await tester.tap(_key('guided-menu'));
    await tester.pumpAndSettle();
    await tester.tap(_key('guided-menu-exit'));
    await tester.pumpAndSettle();
    expect(_screen('S04'), findsOneWidget);
    expect(s.guide.hasOpenGuide, isTrue);
  });

  testWidgets('the last step leads to the end screen, which makes no claim', (
    tester,
  ) async {
    final AppServices s = await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('umrah', 'umrah_hair', done: ['umrah_prep']),
      }),
      initialLocation: AppRoutes.guided('umrah'),
    );
    expect(_key('guided-next'), findsNothing);
    await _bar(tester, 'guided-finish');
    expect(_screen('S13c'), findsOneWidget);
    expect(s.guide.session!.status, GuideStatus.completed);
    expect(s.guide.session!.completed, {'umrah_prep'});
    expect(
      find.textContaining('Ma sheegi karo in Xajkaaga ama Cumradaadu sax'),
      findsOneWidget,
    );
    // The seven unmarked steps are listed and lead back into the guide.
    expect(_key('guided-open-umrah_prep'), findsNothing);
    await _tap(tester, 'guided-open-umrah_tawaf');
    expect(_screen('S13'), findsOneWidget);
    expect(_stored(s), 'umrah_tawaf');
    expect(s.guide.session!.status, GuideStatus.active);
  });

  testWidgets('guided -> learning detail -> back keeps the guide step', (
    tester,
  ) async {
    final AppServices s = await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('hajj_tamattu', 'tamattu_mina8'),
      }),
      initialLocation: AppRoutes.guided('hajj_tamattu'),
    );
    await _tap(tester, 'guided-open-learning');
    expect(_screen('S10'), findsOneWidget);
    expect(s.guide.mode, AppMode.learning);
    // Reading in Learning Mode moves nothing in the guide.
    await _tap(tester, 'step-next');
    expect(_stored(s), 'tamattu_mina8');
    expect(s.guide.learning!.stepId, 'tamattu_arafah');
    expect(s.guide.session!.completed, isEmpty);
    await _tap(tester, 'step-to-guided');
    expect(_screen('S13'), findsOneWidget);
    expect(s.guide.mode, AppMode.guided);
    // Back on the same guide page, scrolled where it was.
    expect(_stored(s), 'tamattu_mina8');
    expect(_key('guided-complete'), findsOneWidget);
  });

  testWidgets('learning mode: free reading, no completion, continue card', (
    tester,
  ) async {
    final AppServices s = await pumpApp(
      tester,
      initialLocation: AppRoutes.step('umrah_sai'),
    );
    await _reveal(tester, _key('learning-no-completion'));
    expect(_key('step-to-guided'), findsNothing, reason: 'no open guide');
    expect(_key('guided-complete'), findsNothing);
    expect(s.guide.learning!.stepId, 'umrah_sai');
    expect(s.store.readJson('progress.v1'), isNull);
    GoRouter.of(tester.element(_screen('S10'))).go(AppRoutes.guides);
    await tester.pumpAndSettle();
    await _tap(tester, 'guides-continue');
    expect(_screen('S10'), findsOneWidget);
    GoRouter.of(tester.element(_screen('S10').last)).go(AppRoutes.home);
    await tester.pumpAndSettle();
    await _reveal(tester, _key('home-continue-learning'));
    expect(_key('home-continue'), findsNothing);
  });

  testWidgets('learning hub links to guided mode', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.guides);
    await _tap(tester, 'guides-to-guided');
    expect(_screen('S13a'), findsOneWidget);
    await _tap(tester, 'guided-to-learning');
    expect(_screen('S05'), findsOneWidget);
  });

  testWidgets('unknown ritual in the route is not found', (tester) async {
    await pumpApp(tester, initialLocation: '/guided/hajj');
    expect(find.text('Boggan lama helin.'), findsOneWidget);
  });

  testWidgets('production build: unapproved guides cannot be started', (
    tester,
  ) async {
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
        initialLocation: AppRoutes.guidedReview('umrah'),
      ),
    );
    await tester.pumpAndSettle();
    expect(_key('guided-no-content'), findsOneWidget);
    expect(_key('guided-start'), findsNothing);
    expect(_key('guided-review-umrah_prep'), findsNothing);
  });

  for (final (String locale, String theme) in [
    ('ar', 'dark'),
    ('en', 'light'),
    ('so', 'dark'),
  ]) {
    testWidgets('guided step in $locale / $theme fits a small phone', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'settings.v1': '{"v":1,"locale":"$locale","theme":"$theme"}',
          'guided.v1': _guide('umrah', 'umrah_tawaf'),
        }),
        initialLocation: AppRoutes.guided('umrah'),
      );
      expect(tester.takeException(), isNull);
      expect(_screen('S13'), findsOneWidget);
      expect(
        directionOf(tester, _key('guided-step-number')),
        locale == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
      for (final String k in ['guided-complete', 'guided-next']) {
        expect(tester.getSize(_key(k)).height, greaterThanOrEqualTo(48));
      }
    });
  }

  testWidgets('guided buttons have labels and large tap targets', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'guided.v1': _guide('umrah', 'umrah_ihram'),
      }),
      initialLocation: AppRoutes.guided('umrah'),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(
      tester.getSemantics(_key('guided-steps')),
      isSemantics(tooltip: 'Dhammaan tallaabooyinka', isButton: true),
    );
    handle.dispose();
  });
}
