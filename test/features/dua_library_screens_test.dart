import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:xajjapp/app.dart';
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

import '../helpers/test_app.dart';

// Phase 11 screens: categories, list, dua detail (evidence, copy,
// bookmark, previous / next) and bookmarks. No audio and no related
// steps (removed at the owner's request).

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

void main() {
  group('library screens', () {
    testWidgets('categories show counts; tawaf lists its note', (tester) async {
      // Tall surface: the intro card pushes the list down.
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpApp(tester, initialLocation: AppRoutes.duas);
      expect(_screen('S15'), findsOneWidget);
      expect(_key('draft-content'), findsNothing);
      expect(find.text('Marxaladaha Cumrada iyo Xajka'), findsOneWidget);
      expect(find.text('2 duco'), findsWidgets);
      await _tap(tester, 'dua-category-tawaf');
      expect(_screen('S16'), findsOneWidget);
      expect(_key('dua-category-note'), findsOneWidget);
      expect(_key('dua-dua_between_corners'), findsOneWidget);
      // Audio was removed from the app.
      expect(find.byIcon(Icons.volume_up_outlined), findsNothing);
    });

    testWidgets('stages are numbered in order; search finds a dua', (
      tester,
    ) async {
      // Tall surface: the intro card pushes the list down.
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpApp(tester, initialLocation: AppRoutes.duas);
      expect(_key('dua-search'), findsOneWidget);
      // Stage 1 is miqat and ihram, stage 5 is tawaf.
      expect(
        find.descendant(
          of: _key('dua-category-miqat_ihram'),
          matching: _key('dua-stage-1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _key('dua-category-tawaf'),
          matching: _key('dua-stage-4'),
        ),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), 'talbiya');
      await tester.pumpAndSettle();
      expect(_key('dua-dua_talbiyah'), findsOneWidget);
      expect(_key('dua-preview-dua_talbiyah'), findsOneWidget);
      expect(_key('dua-category-tawaf'), findsNothing);
      // Arabic search ignores diacritics.
      await tester.enterText(find.byType(TextField), 'لبيك');
      await tester.pumpAndSettle();
      expect(_key('dua-dua_talbiyah'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pumpAndSettle();
      expect(_key('dua-search-empty'), findsOneWidget);
    });

    testWidgets('search finds Arabic without vowels, meanings and words', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.duas);
      Future<void> search(String q) async {
        await tester.enterText(find.byType(TextField), q);
        await tester.pumpAndSettle();
      }

      await search('لبيك اللهم'); // Arabic, no vowel marks
      expect(_key('dua-dua_talbiyah'), findsOneWidget);
      await search('baaqaaga ajiibay'); // Somali meaning, any word order
      expect(_key('dua-dua_talbiyah'), findsOneWidget);
      await search('galabeesanay'); // Somali meaning of a dhikr
      expect(_key('dua-search-empty'), findsNothing);
    });

    testWidgets('detail: kind, context, evidence; no audio, no steps', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.dua('dua_safa_dhikr'));
      expect(_screen('S17'), findsOneWidget);
      expect(_key('draft-content'), findsNothing);
      expect(_key('dua-kind'), findsOneWidget);
      expect(_key('dua-general-note'), findsNothing); // ritual
      expect(_key('dua-arabic'), findsOneWidget);
      expect(find.byType(ArabicText), findsWidgets);
      await _reveal(tester, _key('dua-translation'));
      await _reveal(tester, _key('dua-context'));
      await _reveal(tester, _key('dua-evidence'));
      expect(_key('evidence-h:abu_dawud:1905'), findsNothing); // collapsed
      expect(_key('dua-audio-missing'), findsNothing);
      expect(_key('dua-step-umrah_sai'), findsNothing);
      expect(find.text('Weli cod lama hayo'), findsNothing);
    });

    testWidgets('a general dua has no "general dua" note', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.dua('dua_afw'));
      expect(_key('dua-general-note'), findsNothing);
      expect(_key('dua-step-umrah_sai'), findsNothing);
      // Expandable evidence, with its disputed grading listed.
      await _tap(tester, 'dua-evidence');
      await _reveal(tester, _key('evidence-h:tirmidhi:3513'));
    });

    // Previous / next walk the whole library and wrap around, so they
    // always work, also in a category with a single dua.
    testWidgets('previous / next always work', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.dua('dua_masjid_entry'));
      await _tap(tester, 'dua-next');
      expect(find.text('Ducada ka bixitaanka masjidka'), findsWidgets);
      await _tap(tester, 'dua-next');
      expect(find.text('Magan-galka marka masjidka la galo'), findsWidgets);
      await _tap(tester, 'dua-previous');
      expect(find.text('Ducada ka bixitaanka masjidka'), findsWidgets);
    });

    // From a guide step the page shows only that dua.
    testWidgets('a dua opened from a step has no previous / next', (
      tester,
    ) async {
      await pumpApp(
        tester,
        initialLocation: AppRoutes.dua('dua_talbiyah', fromStep: true),
      );
      expect(find.text('Talbiyada'), findsWidgets);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(_key('dua-previous'), findsNothing);
      expect(_key('dua-next'), findsNothing);
    });

    // Talbiyah is the only dua of its category: both still work.
    testWidgets('previous / next work in a one-dua category', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.dua('dua_talbiyah'));
      expect(find.text('Talbiyada'), findsWidgets);
      for (final String k in ['dua-previous', 'dua-next']) {
        await _reveal(tester, _key(k));
        final OutlinedButton b = tester.widget(_key(k));
        expect(b.onPressed, isNotNull, reason: k);
      }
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
      expect(find.text('دُعَاءُ السَّفَرِ'), findsWidgets);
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
      expect(_key('pending-content'), findsNothing);
      expect(_key('dua-arabic'), findsNothing);
    });
  });
}
