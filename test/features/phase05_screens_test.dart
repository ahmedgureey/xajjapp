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
      200,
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
  group('Umrah guide', () {
    testWidgets('lists the six sections in order', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.umrah);
      expect(_key('pending-content'), findsOneWidget);
      const List<String> titles = [
        'Miiqaatka',
        'Ihraamka',
        'Talbiyada',
        'Dawaafka',
        'Saciga',
        'Xiirashada ama gaabinta timaha',
      ];
      for (int i = 0; i < titles.length; i++) {
        final Finder tile = _key('umrah-step-${AppRoutes.umrahSteps[i]}');
        await _reveal(tester, tile);
        expect(
          find.descendant(of: tile, matching: find.text(titles[i])),
          findsOneWidget,
        );
        expect(tester.widget<StepTile>(tile).number, i + 1);
      }
    });

    testWidgets('step screen: pending content, next / previous, back', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.umrah);
      await _tapKey(tester, 'umrah-step-umrah_tawaf');

      expect(_screen('S10'), findsOneWidget);
      expect(find.text('Tallaabada 4 ee 6'), findsOneWidget);
      expect(_key('pending-content'), findsOneWidget);
      expect(find.byType(ReviewStatusLabel), findsWidgets);
      // No evidence or Arabic text is invented.
      expect(find.byType(EvidenceCard), findsNothing);
      expect(find.byType(ArabicText), findsNothing);

      await _tapKey(tester, 'step-next');
      expect(find.text('Tallaabada 5 ee 6'), findsOneWidget);
      await _tapKey(tester, 'step-previous');
      expect(find.text('Tallaabada 4 ee 6'), findsOneWidget);

      // Next/previous replace the page, so Back returns to the overview.
      await _back(tester);
      expect(_screen('S06'), findsOneWidget);
    });

    testWidgets('the first step has no previous button', (tester) async {
      await pumpApp(tester, initialLocation: '/step/umrah_miqat');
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
        expect(_key('pending-content'), findsOneWidget, reason: link);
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

      // A category without duas yet shows labelled samples.
      await _tapKey(tester, 'dua-category-general');
      expect(_screen('S16'), findsOneWidget);
      for (int n = 1; n <= 3; n++) {
        await _reveal(tester, _key('dua-sample-$n'));
        expect(
          find.descendant(
            of: _key('dua-sample-$n'),
            matching: find.text('TUSAALE — MA AHA NUXUR LA ANSIXIYAY'),
          ),
          findsOneWidget,
        );
      }

      await _tapKey(tester, 'dua-sample-1');
      expect(_screen('S17'), findsOneWidget);
      expect(find.text('Tusaale duco 1'), findsOneWidget);
      expect(_key('pending-content'), findsOneWidget);
      expect(find.byType(ArabicText), findsNothing);

      // Bookmark is visibly disabled with a "coming soon" tooltip.
      final IconButton bookmark = tester.widget(_key('dua-bookmark'));
      expect(bookmark.onPressed, isNull);
      expect(bookmark.tooltip, 'Kaydintu dhawaan ayay iman doontaa');

      // Audio controls are shown but cannot be used.
      final Finder audio = _key('dua-audio-disabled');
      await _reveal(tester, audio);
      expect(
        find.ancestor(of: audio, matching: find.byType(IgnorePointer)),
        findsWidgets,
      );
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
      await _reveal(tester, _key('evidence-h:bukhari:1549'));
    });
  });

  group('Search', () {
    testWidgets('start state lists main pages and they open', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.search);
      expect(_key('search-start'), findsOneWidget);
      await _tapKey(tester, 'search-result-${AppRoutes.umrah}');
      expect(_screen('S06'), findsOneWidget);
    });

    testWidgets('typing filters results; filters narrow them', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.search);
      await tester.enterText(find.byType(TextField), 'dawaaf');
      await tester.pumpAndSettle();
      expect(_key('search-count'), findsOneWidget);
      expect(_key('search-result-${AppRoutes.tawafCounter}'), findsOneWidget);
      expect(_key('search-result-/step/umrah_tawaf'), findsOneWidget);

      await tester.tap(_key('search-filter-tools'));
      await tester.pumpAndSettle();
      expect(_key('search-result-${AppRoutes.tawafCounter}'), findsOneWidget);
      expect(_key('search-result-/step/umrah_tawaf'), findsNothing);
    });

    testWidgets('no results state names the query', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.search);
      await tester.enterText(find.byType(TextField), 'qqqq');
      await tester.pumpAndSettle();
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
      await tester.enterText(find.byType(TextField), 'القران');
      await tester.pumpAndSettle();
      expect(
        _key('search-result-${AppRoutes.hajjType('qiran')}'),
        findsOneWidget,
      );
    });
  });

  testWidgets('Bookmarks shows the empty state under every filter', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.bookmarks);
    for (final String f in ['all', 'duas', 'evidence', 'hajj', 'umrah']) {
      await tester.tap(_key('bookmark-filter-$f'));
      await tester.pumpAndSettle();
      expect(_key('bookmarks-empty'), findsOneWidget, reason: f);
    }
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

  testWidgets('Guided mode offers Umrah and Hajj sessions', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.guidedMode);
    await _tapKey(tester, 'guided-umrah');
    expect(_screen('S13'), findsOneWidget);
    expect(_key('pending-feature'), findsOneWidget);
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
