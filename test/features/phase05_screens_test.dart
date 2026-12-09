import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/navigation/app_routes.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import '../helpers/test_app.dart';

Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));
Finder _key(String k) => find.byKey(ValueKey(k));

/// Scrolls the page's list until [f] is built, then fully on screen.
/// (The first Scrollable is the page list; a TextField has its own.)
Future<void> _reveal(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    // Back to the top, then down until it is built.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 5000));
    await tester.pumpAndSettle();
  }
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      400,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  await _reveal(tester, _key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Dib u noqo'));
  await tester.pumpAndSettle();
}

void main() {
  // Phase 08: the Umrah guide reads assets/data/umrah.json (details in
  // test/features/umrah_guide_test.dart).
  group('Umrah guide', () {
    testWidgets('lists the eight steps in order, with the draft label', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.umrah);
      expect(_key('draft-content'), findsOneWidget);
      for (int i = 0; i < AppRoutes.umrahSteps.length; i++) {
        final Finder tile = _key('step-${AppRoutes.umrahSteps[i]}');
        await _reveal(tester, tile);
        expect(tester.widget<StepTile>(tile).number, i + 1);
      }
    });

    testWidgets('step screen: next / previous, back', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.umrah);
      await _tapKey(tester, 'step-umrah_tawaf');

      expect(_screen('S10'), findsOneWidget);
      expect(find.text('Tallaabada 6 ee 8'), findsOneWidget);
      expect(_key('draft-content'), findsOneWidget);

      await _tapKey(tester, 'step-next');
      expect(find.text('Tallaabada 7 ee 8'), findsOneWidget);
      await _tapKey(tester, 'step-previous');
      expect(find.text('Tallaabada 6 ee 8'), findsOneWidget);

      // Next/previous replace the page, so Back returns to the overview.
      await _back(tester);
      expect(_screen('S06'), findsOneWidget);
    });

    testWidgets('the first step has no previous button', (tester) async {
      await pumpApp(tester, initialLocation: '/step/umrah_prep');
      await _reveal(tester, _key('step-next'));
      expect(_key('step-previous'), findsNothing);
    });

    testWidgets('the last step has no next button', (tester) async {
      await pumpApp(tester, initialLocation: '/step/umrah_hair');
      await _reveal(tester, _key('step-previous'));
      expect(_key('step-next'), findsNothing);
    });
  });

  group('Hajj guide', () {
    testWidgets('shows the three types with their Arabic names', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.hajj);
      for (final (String type, String so, String ar) in [
        ('tamattu', 'Xajka Tamattuc', 'التمتّع'),
        ('qiran', 'Xajka Qiraan', 'القِران'),
        ('ifrad', 'Xajka Ifraad', 'الإفراد'),
      ]) {
        final Finder card = _key('hajj-type-$type');
        await _reveal(tester, card);
        expect(find.descendant(of: card, matching: find.text(so)), findsOne);
        expect(find.descendant(of: card, matching: find.text(ar)), findsOne);
      }
    });

    testWidgets('guidance links open their screens', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.hajj);
      for (final (String link, String screen) in [
        ('link-audience', 'S23'),
        ('link-mistakes', 'S25'),
        ('link-special', 'S24'),
        ('link-evidence', 'S11b'),
      ]) {
        await _tapKey(tester, link);
        expect(_screen(screen), findsOneWidget, reason: link);
        // Phase 10 filled S23, S24 and S25 with draft guidance.
        if (screen == 'S11b') {
          expect(_key('pending-content'), findsOneWidget, reason: link);
        }
        await _back(tester);
      }
    });

    // Phase 07: the type screen lists its draft steps in the dev channel
    // (details in test/features/hajj_guides_test.dart).
    testWidgets('a type screen shows its draft steps with the label', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.hajjType('tamattu'));
      expect(_screen('S08'), findsOneWidget);
      expect(find.text('التمتّع'), findsOneWidget); // overline
      expect(_key('draft-content'), findsOneWidget);
      expect(find.byType(StepTile), findsWidgets);
    });
  });

  group('Duas & Adhkar', () {
    testWidgets('categories → list → detail, all marked as pending', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.duas);
      expect(_screen('S15'), findsOneWidget);
      for (final String c in AppRoutes.duaCategories) {
        await _reveal(tester, _key('dua-category-$c'));
      }

      // Every category lists draft duas (Phase 11), so no samples are
      // shown; the last one is still on screen after the loop.
      await _tapKey(tester, 'dua-category-return_travel');
      expect(_screen('S16'), findsOneWidget);
      expect(_key('dua-dua_return'), findsOneWidget);
      expect(_key('dua-sample-1'), findsNothing);
    });

    testWidgets('a sample dua page stays pending', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.dua('general_sample_1'));
      expect(_screen('S17'), findsOneWidget);
      expect(find.text('Tusaale duco 1'), findsOneWidget);
      expect(_key('pending-content'), findsOneWidget);
      expect(find.byType(ArabicText), findsNothing);

      // Nothing to save on a sample page (Phase 15).
      expect(_key('dua-bookmark'), findsNothing);

      // Phase 11: no recording, so a notice and no player controls.
      await _reveal(tester, _key('dua-audio-missing'));
      expect(find.byType(AudioPlayerControls), findsNothing);
    });
  });

  group('Duas from the content files', () {
    testWidgets('a category lists its draft duas', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.duaCategory('talbiyah'));
      expect(_key('dua-dua_talbiyah'), findsOneWidget);
      expect(_key('dua-sample-1'), findsNothing);
      await _tapKey(tester, 'dua-dua_talbiyah');
      expect(_screen('S17'), findsOneWidget);
      // Wording cut by tooling from the imported hadith text.
      expect(_key('dua-arabic'), findsOneWidget);
      await _tapKey(tester, 'dua-evidence');
      await _reveal(tester, _key('evidence-h:bukhari:1549'));
    });
  });

  // Phase 15 replaced the page-name search with the offline content
  // search; these checks follow it (details in search_bookmarks tests).
  group('Search', () {
    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 300)); // debounce
      await tester.pumpAndSettle();
    }

    testWidgets('start state offers suggestions that search', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.search);
      expect(_key('search-start'), findsOneWidget);
      await _tapKey(tester, 'search-suggestion-0'); // Dawaaf
      expect(_key('search-count'), findsOneWidget);
      await _tapKey(tester, 'search-result-step:umrah_tawaf');
      expect(_screen('S10'), findsOneWidget);
    });

    testWidgets('typing finds content and pages; filters narrow them', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.search);
      await type(tester, 'dawaaf');
      expect(_key('search-count'), findsOneWidget);
      expect(_key('search-result-step:umrah_tawaf'), findsOneWidget);
      await _reveal(
        tester,
        _key('search-result-page:${AppRoutes.tawafCounter}'),
      );

      await tester.scrollUntilVisible(
        _key('search-filter-umrah'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await _tapKey(tester, 'search-filter-umrah');
      expect(_key('search-result-step:umrah_tawaf'), findsOneWidget);
      expect(
        _key('search-result-page:${AppRoutes.tawafCounter}'),
        findsNothing,
      );
    });

    testWidgets('no results state names the query', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.search);
      await type(tester, 'qqqq');
      expect(_key('search-no-results'), findsOneWidget);
      expect(find.textContaining('“qqqq”'), findsOneWidget);
    });

    testWidgets('Arabic search ignores diacritics', (tester) async {
      final AppServices services = await pumpApp(
        tester,
        initialLocation: AppRoutes.search,
      );
      await services.settings.setLocale('ar');
      await tester.pumpAndSettle();
      // "القران" without the kasra still finds "حج القِران".
      await type(tester, 'القران');
      await _reveal(
        tester,
        _key('search-result-page:${AppRoutes.hajjType('qiran')}'),
      );
    });
  });

  testWidgets('Bookmarks shows the empty state', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.bookmarks);
    expect(_key('bookmarks-empty'), findsOneWidget);
    expect(find.text('Wax la kaydiyay ma jiro'), findsOneWidget);
  });

  group('Settings', () {
    testWidgets('theme rows switch Light / Dark / System', (tester) async {
      final AppServices services = await pumpApp(
        tester,
        initialLocation: AppRoutes.settings,
      );
      for (final ThemeMode mode in [
        ThemeMode.dark,
        ThemeMode.light,
        ThemeMode.system,
      ]) {
        await _tapKey(tester, 'theme-${mode.name}');
        expect(services.settings.themeMode, mode);
      }
    });

    testWidgets('text size and audio are marked coming soon', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.settings);
      for (final String k in ['settings-text-size', 'settings-audio']) {
        await _reveal(tester, _key(k));
        final AppListCard card = tester.widget(_key(k));
        expect(card.onTap, isNull, reason: k);
        expect(
          find.descendant(of: _key(k), matching: find.byType(ComingSoonBadge)),
          findsOneWidget,
        );
      }
    });

    testWidgets('privacy screen opens', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.settings);
      await _tapKey(tester, 'settings-privacy');
      expect(_screen('S30d'), findsOneWidget);
      expect(find.text('Raadraac ma jiro'), findsOneWidget);
    });
  });

  testWidgets('Guided mode offers the three Hajj types and Umrah', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.guidedMode);
    await _tapKey(tester, 'guided-umrah');
    expect(_screen('S13b'), findsOneWidget);
  });

  testWidgets('grid labels shrink instead of breaking a long word', (
    tester,
  ) async {
    const TextStyle style = TextStyle(fontSize: 20);
    Future<double> sizeFor(double maxWidth) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(),
        ),
      );
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: WordSafeText('Horumarkayga', style: style, maxWidth: maxWidth),
        ),
      );
      return tester.widget<Text>(find.text('Horumarkayga')).style!.fontSize!;
    }

    expect(await sizeFor(1000), 20);
    final double narrow = await sizeFor(150);
    expect(narrow, lessThan(20));
    expect(narrow, greaterThanOrEqualTo(15)); // minScale 0.75
  });
}
