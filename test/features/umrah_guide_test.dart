import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));
Finder _key(String k) => find.byKey(ValueKey(k));

InMemoryPreferencesStore _locale(String code) =>
    InMemoryPreferencesStore({'settings.v1': '{"v":1,"locale":"$code"}'});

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

/// The real app reading the production channel: draft content is hidden.
Future<void> _pumpProd(WidgetTester tester, String location) async {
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
    HagahaApp(services: services, initialLocation: location),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Umrah overview', () {
    testWidgets('intro, sections and the eight steps in order', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.umrah);
      expect(_screen('S06'), findsOneWidget);
      expect(_key('draft-content'), findsOneWidget);
      expect(_key('guide-intro'), findsOneWidget);
      for (final String section in ['prep', 'miqat', 'makkah']) {
        await _reveal(tester, _key('section-$section'));
      }
      for (int i = 0; i < AppRoutes.umrahSteps.length; i++) {
        final Finder tile = _key('step-${AppRoutes.umrahSteps[i]}');
        await _reveal(tester, tile);
        expect(tester.widget<StepTile>(tile).number, i + 1);
      }
      // Guidance links (Phase 10 screens) stay at the end.
      for (final String link in [
        'link-audience',
        'link-mistakes',
        'link-special',
        'link-evidence',
      ]) {
        await _reveal(tester, _key(link));
      }
    });

    testWidgets('a step opens from the timeline', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.umrah);
      await _tap(tester, 'step-umrah_ihram');
      expect(_screen('S10'), findsOneWidget);
      expect(find.text('Tallaabada 3 ee 8'), findsOneWidget);
    });
  });

  group('Umrah step detail', () {
    testWidgets('tawaf: location, ruling, duas, evidence, mistakes', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('umrah_tawaf'));
      expect(_key('draft-content'), findsOneWidget);
      expect(_key('step-day-location'), findsOneWidget);
      // The illustration stays a placeholder until Phase 09.
      expect(find.byType(IllustrationContainer), findsOneWidget);
      for (final String k in [
        'step-actions',
        'step-counter',
        'step-dua-dua_between_corners',
        'step-dua-dua_maqam',
        'step-ruling',
        'evidence-q:22:29',
        'evidence-h:bukhari:1603',
        'step-mistake-mis_umrah_round_duas',
        'step-mistake-mis_umrah_tawaf_count',
        'step-next',
        'step-previous',
      ]) {
        await _reveal(tester, _key(k));
        expect(_key(k), findsOneWidget, reason: k);
      }
    });

    testWidgets('a disputed grading is shown as such', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('umrah_tawaf'));
      final Finder card = _key('evidence-h:abu_dawud:1883');
      await _reveal(tester, card);
      expect(
        find.descendant(of: card, matching: _key('evidence-grading')),
        findsOneWidget,
      );
    });

    testWidgets('the tawaf counter opens from its step', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('umrah_tawaf'));
      await _tap(tester, 'step-counter');
      expect(find.byKey(const ValueKey('screen-S19')), findsOneWidget);
    });

    testWidgets("the sa'i step links the sa'i counter", (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('umrah_sai'));
      await _tap(tester, 'step-counter');
      expect(find.byKey(const ValueKey('screen-S20')), findsOneWidget);
    });

    testWidgets('talbiyah shows its dua with a draft translation', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('umrah_talbiyah'));
      await _tap(tester, 'step-dua-dua_talbiyah');
      expect(_screen('S17'), findsOneWidget);
      expect(_key('dua-arabic'), findsOneWidget);
      await _reveal(tester, _key('dua-translation'));
    });

    testWidgets('previous and next walk the eight steps', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('umrah_prep'));
      expect(_key('step-previous'), findsNothing);
      for (int i = 2; i <= 8; i++) {
        await _tap(tester, 'step-next');
        expect(find.text('Tallaabada $i ee 8'), findsOneWidget);
      }
      await _reveal(tester, _key('step-complete'));
      expect(_key('step-next'), findsNothing);
    });

    testWidgets('Hajj counted steps get the practice counter too', (
      tester,
    ) async {
      await pumpApp(
        tester,
        initialLocation: AppRoutes.step('tamattu_umrah_tawaf'),
      );
      await _tap(tester, 'step-counter');
      expect(find.byKey(const ValueKey('screen-S19')), findsOneWidget);
      expect(_key('counter-practice-note'), findsOneWidget);
    });
  });

  group('Umrah completion', () {
    testWidgets('finish opens the completion screen; back to guides', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('umrah_hair'));
      await _tap(tester, 'step-complete');
      expect(_screen('S06c'), findsOneWidget);
      expect(_key('umrah-complete-body'), findsOneWidget);
      for (final String id in AppRoutes.umrahSteps) {
        await _reveal(tester, _key('complete-step-$id'));
      }
      await _tap(tester, 'complete-mistakes');
      expect(_screen('S25'), findsOneWidget);
      await tester.tap(find.byTooltip('Dib u noqo'));
      await tester.pumpAndSettle();
      await _tap(tester, 'complete-back');
      expect(_screen('S05'), findsOneWidget);
    });
  });

  group('Languages', () {
    testWidgets('English', (tester) async {
      await pumpApp(
        tester,
        store: _locale('en'),
        initialLocation: AppRoutes.step('umrah_sai'),
      );
      expect(find.text('Step 7 of 8'), findsOneWidget);
    });

    testWidgets('Arabic is right-to-left and keeps the step order', (
      tester,
    ) async {
      await pumpApp(
        tester,
        store: _locale('ar'),
        initialLocation: AppRoutes.step('umrah_tawaf'),
      );
      final Finder title = find.text('الطواف');
      expect(title, findsWidgets);
      expect(directionOf(tester, title.first), TextDirection.rtl);
      await _tap(tester, 'step-next');
      expect(find.text('السعي'), findsWidgets);
    });

    testWidgets('Arabic dua page shows the original wording alone', (
      tester,
    ) async {
      await pumpApp(
        tester,
        store: _locale('ar'),
        initialLocation: AppRoutes.dua('dua_masjid_entry'),
      );
      expect(_key('dua-arabic'), findsOneWidget);
      expect(_key('dua-translation'), findsNothing);
    });
  });

  group('Production channel', () {
    testWidgets('the overview lists step titles as pending', (tester) async {
      await _pumpProd(tester, AppRoutes.umrah);
      expect(_key('draft-content'), findsNothing);
      expect(_key('pending-content'), findsOneWidget);
      await _reveal(tester, _key('umrah-step-umrah_tawaf'));
    });

    testWidgets('a step shows the pending layout, no evidence', (tester) async {
      await _pumpProd(tester, AppRoutes.step('umrah_tawaf'));
      expect(_key('pending-content'), findsOneWidget);
      expect(_key('step-ruling'), findsNothing);
      expect(find.byType(ArabicText), findsNothing);
    });
  });
}
