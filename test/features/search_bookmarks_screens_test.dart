import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));
Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));

String _saved(List<String> keys) => jsonEncode({
  'v': 2,
  'items': [
    for (int i = 0; i < keys.length; i++)
      {
        'id': keys[i],
        'addedAt': DateTime.utc(2027, 5, 10 - i).toIso8601String(),
      },
  ],
});

Future<void> _reveal(WidgetTester tester, Finder f) async {
  final Finder list = find.byType(Scrollable).first;
  if (f.evaluate().isEmpty) {
    try {
      await tester.scrollUntilVisible(
        f,
        -250,
        scrollable: list,
        maxScrolls: 30,
      );
    } on StateError {
      await tester.scrollUntilVisible(f, 250, scrollable: list, maxScrolls: 80);
    }
  }
  await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await _reveal(tester, _key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String text, {Finder? field}) async {
  await tester.enterText(field ?? find.byType(TextField).first, text);
  await tester.pump(const Duration(milliseconds: 300)); // debounce
  await tester.pumpAndSettle();
}

void main() {
  group('search screen', () {
    testWidgets('debounced: nothing is searched until typing pauses', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.search);
      await tester.enterText(find.byType(TextField), 'dawaaf');
      await tester.pump(const Duration(milliseconds: 100));
      expect(_key('search-count'), findsNothing);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(_key('search-count'), findsOneWidget);
    });

    testWidgets('English and Arabic queries find the Somali step', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.search);
      for (final String q in ['tawaf', 'طواف', 'الطَّوَاف']) {
        await _type(tester, q);
        expect(
          _key('search-result-step:umrah_tawaf'),
          findsOneWidget,
          reason: q,
        );
      }
    });

    testWidgets('a result shows type, category, highlight and preview', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.search);
      await _type(tester, 'idtibaac');
      final Finder card = _key('search-result-step:umrah_tawaf');
      await _reveal(tester, card);
      expect(
        find.descendant(of: card, matching: find.text('Tallaabo · Cumro')),
        findsOneWidget,
      );
      final RichText preview = tester
          .widgetList<RichText>(
            find.descendant(of: card, matching: find.byType(RichText)),
          )
          .firstWhere((r) => r.text.toPlainText().contains('idtibaac'));
      final List<TextStyle?> styles = [];
      preview.text.visitChildren((s) {
        if (s is TextSpan &&
            (s.text ?? '').toLowerCase().contains('idtibaac')) {
          styles.add(s.style);
        }
        return true;
      });
      expect(styles.single?.fontWeight, FontWeight.w700);
    });

    testWidgets('no filter chips, start text or suggested words', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.search);
      expect(_key('search-filter-all'), findsNothing);
      expect(_key('search-start'), findsNothing);
      expect(_key('search-suggestion-0'), findsNothing);
      expect(find.text('Maxaad raadinaysaa?'), findsNothing);
      await _type(tester, 'talbiyah');
      expect(_key('search-result-dua:dua_talbiyah'), findsOneWidget);
    });

    testWidgets('open a result; back keeps the query, results and place', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        initialLocation: AppRoutes.search,
      );
      await _type(tester, 'dawaaf');
      final Finder list = find.byType(Scrollable).first;
      await _reveal(tester, _key('search-result-step:tamattu_farewell'));
      final double offset = tester.state<ScrollableState>(list).position.pixels;
      expect(offset, greaterThan(0));
      await tester.tap(_key('search-result-step:tamattu_farewell'));
      await tester.pumpAndSettle();
      expect(_screen('S10'), findsOneWidget);
      expect(s.guide.session, isNull, reason: 'no guide session is started');
      Navigator.of(tester.element(_screen('S10'))).pop();
      await tester.pumpAndSettle();
      expect(_key('search-result-step:tamattu_farewell'), findsOneWidget);
      expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .pixels,
        offset,
      );
      await _reveal(tester, _key('search-field'));
      expect(find.text('dawaaf'), findsOneWidget);
      final double back = tester.state<ScrollableState>(list).position.pixels;
      expect(back, lessThan(offset));
      expect(s.searchHistory.recent, ['dawaaf']);
    });

    testWidgets('opening a result never changes Guided Mode progress', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'guided.v1': jsonEncode({
            'v': 2,
            'mode': 'guided',
            'currentId': 'u1',
            'sessions': [
              {
                'id': 'u1',
                'ritual': 'umrah',
                'status': 'active',
                'stepId': 'umrah_miqat',
                'completed': ['umrah_prep'],
              },
            ],
          }),
        }),
        initialLocation: AppRoutes.search,
      );
      await _type(tester, 'saci');
      await _tap(tester, 'search-result-step:umrah_sai');
      expect(_screen('S10'), findsOneWidget);
      expect(s.guide.session!.stepId, 'umrah_miqat');
      expect(s.guide.session!.completed, {'umrah_prep'});
    });

    testWidgets('recent searches: reuse, remove, clear after confirmation', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'search.v1': '{"v":1,"recent":["ihram","saci"]}',
        }),
        initialLocation: AppRoutes.search,
      );
      expect(find.text('Raadintii u dambeysay'), findsOneWidget);
      await _tap(tester, 'search-recent-1');
      await _reveal(tester, _key('search-count'));
      expect(s.searchHistory.recent.first, 'saci');
      await _reveal(tester, _key('search-field'));
      expect(find.text('saci'), findsOneWidget);
      await tester.tap(find.byTooltip('Tirtir').first);
      await tester.pumpAndSettle();
      await _tap(tester, 'search-recent-remove-1');
      expect(s.searchHistory.recent, ['saci']);
      await tester.tap(find.text('Tirtir taariikhda'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ka noqo'));
      await tester.pumpAndSettle();
      expect(s.searchHistory.recent, ['saci']);
      await tester.tap(find.text('Tirtir taariikhda'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tirtir').last);
      await tester.pumpAndSettle();
      expect(s.searchHistory.recent, isEmpty);
      expect(find.text('Raadintii u dambeysay'), findsNothing);
    });

    testWidgets('matches inside a verse are named, not cut', (tester) async {
      // A tall screen, so every result is built without scrolling.
      tester.view.physicalSize = const Size(800, 40000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpApp(tester, initialLocation: AppRoutes.search);
      await _type(tester, 'الصفا');
      expect(
        find.text('Waxaa laga helay qoraalka aayadda, xadiiska ama ducada'),
        findsWidgets,
      );
    });
  });

  group('bookmarks', () {
    testWidgets('save from a result; Saved shows it at once', (tester) async {
      final AppServices s = await pumpApp(
        tester,
        initialLocation: AppRoutes.search,
      );
      await _type(tester, 'saci');
      await _tap(tester, 'bookmark-toggle-step:umrah_sai');
      expect(s.bookmarks.contains('step:umrah_sai'), isTrue);
      GoRouter.of(tester.element(_screen('S26'))).go(AppRoutes.bookmarks);
      await tester.pumpAndSettle();
      expect(_key('bookmark-step:umrah_sai'), findsOneWidget);
      expect(find.text('1 shay oo la kaydiyay'), findsOneWidget);
    });

    testWidgets('step bookmark state is shared', (tester) async {
      final AppServices s = await pumpApp(
        tester,
        initialLocation: AppRoutes.step('umrah_tawaf'),
      );
      await tester.tap(_key('step-bookmark'));
      await tester.pumpAndSettle();
      // No ruling section, so no ruling bookmark (owner request).
      expect(_key('ruling-bookmark'), findsNothing);
      expect(s.bookmarks.keys, ['step:umrah_tawaf']);
      final IconButton b = tester.widget(
        find.descendant(
          of: _key('step-bookmark'),
          matching: find.byType(IconButton),
        ),
      );
      expect(b.isSelected, isTrue);
      expect(b.tooltip, 'Ka saar kaydka');
    });

    testWidgets('S11 evidence and S25b mistake can be opened and saved', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        initialLocation: AppRoutes.reference('h:bukhari:1549'),
      );
      expect(_screen('S11'), findsOneWidget);
      expect(_key('evidence-h:bukhari:1549'), findsOneWidget);
      await tester.tap(_key('reference-bookmark'));
      await tester.pumpAndSettle();
      GoRouter.of(tester.element(_screen('S11')))
          .go(AppRoutes.mistake('mis_tawaf_direction'));
      await tester.pumpAndSettle();
      expect(_screen('S25b'), findsOneWidget);
      expect(_key('mistake-mis_tawaf_direction'), findsOneWidget);
      await tester.tap(_key('mistake-bookmark'));
      await tester.pumpAndSettle();
      expect(s.bookmarks.keys, [
        'mistake:mis_tawaf_direction',
        'evidence:h:bukhari:1549',
      ]);
    });

    testWidgets('a missing reference is reported, not invented', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'bookmarks.v1': _saved(['evidence:gone']),
        }),
        initialLocation: AppRoutes.reference('gone'),
      );
      expect(_key('content-unavailable'), findsOneWidget);
      await tester.tap(find.text('Ka saar kaydka'));
      await tester.pumpAndSettle();
      expect(s.bookmarks.items, isEmpty);
    });

    testWidgets('search within, newest first, open, remove', (tester) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'bookmarks.v1': _saved([
            'topic:women_menstruation',
            'dua:dua_talbiyah',
            'step:umrah_tawaf',
          ]),
        }),
        initialLocation: AppRoutes.bookmarks,
      );
      expect(find.text('3 shay oo la kaydiyay'), findsOneWidget);
      // Filters and sorting were removed at the owner's request.
      expect(_key('bookmark-filter-all'), findsNothing);
      expect(_key('bookmarks-sort-title'), findsNothing);

      await _reveal(tester, _key('bookmarks-search'));
      await _type(tester, 'dawaaf', field: find.byType(TextField).first);
      await _reveal(tester, _key('bookmark-step:umrah_tawaf'));
      expect(_key('bookmark-dua:dua_talbiyah'), findsNothing);
      await _reveal(tester, _key('bookmarks-search'));
      await _type(tester, '', field: find.byType(TextField).first);

      List<String> order() => [
        for (final Element e
            in find
                .byWidgetPredicate(
                  (w) =>
                      w.key is ValueKey<String> &&
                      (w.key! as ValueKey<String>).value.startsWith(
                        'bookmark-',
                      ) &&
                      (w.key! as ValueKey<String>).value.contains(':') &&
                      !(w.key! as ValueKey<String>).value.startsWith(
                        'bookmark-remove',
                      ) &&
                      !(w.key! as ValueKey<String>).value.startsWith(
                        'bookmark-toggle',
                      ),
                )
                .evaluate())
          (e.widget.key! as ValueKey<String>).value,
      ];
      // Newest first: Xayd.
      expect(order().first, 'bookmark-topic:women_menstruation');

      await _tap(tester, 'bookmark-topic:women_menstruation');
      expect(_screen('S24b'), findsOneWidget);
      Navigator.of(tester.element(_screen('S24b'))).pop();
      await tester.pumpAndSettle();
      await _tap(tester, 'bookmark-remove-step:umrah_tawaf');
      expect(s.bookmarks.contains('step:umrah_tawaf'), isFalse);
      await _reveal(tester, _key('bookmarks-count'));
      expect(find.text('2 shay oo la kaydiyay'), findsOneWidget);
    });

    testWidgets('clear all asks first', (tester) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'bookmarks.v1': _saved(['step:umrah_tawaf', 'dua:dua_talbiyah']),
        }),
        initialLocation: AppRoutes.bookmarks,
      );
      await _tap(tester, 'bookmarks-clear');
      await tester.tap(find.text('Ka noqo'));
      await tester.pumpAndSettle();
      expect(s.bookmarks.items, hasLength(2));
      await _tap(tester, 'bookmarks-clear');
      await tester.tap(find.text('Tirtir dhammaan').last);
      await tester.pumpAndSettle();
      expect(s.bookmarks.items, isEmpty);
      expect(_key('bookmarks-empty'), findsOneWidget);
    });

    testWidgets('unavailable items are hidden and can be removed', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'bookmarks.v1': _saved(['step:removed_step', 'step:umrah_tawaf']),
        }),
        initialLocation: AppRoutes.bookmarks,
      );
      expect(find.text('1 shay oo la kaydiyay'), findsOneWidget);
      expect(_key('bookmarks-unavailable'), findsOneWidget);
      expect(_key('bookmark-step:removed_step'), findsNothing);
      await _tap(tester, 'bookmarks-remove-unavailable');
      expect(s.bookmarks.keys, ['step:umrah_tawaf']);
      expect(_key('bookmarks-unavailable'), findsNothing);
    });

    testWidgets('Phase 11 bookmarks survive the update and a language change', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'bookmarks.v1': '{"version":1,"items":["dua:dua_talbiyah"]}',
        }),
        initialLocation: AppRoutes.bookmarks,
      );
      expect(_key('bookmark-dua:dua_talbiyah'), findsOneWidget);
      await s.settings.setLocale('en');
      await s.settings.setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(_key('bookmark-dua:dua_talbiyah'), findsOneWidget);
      expect(find.text('1 saved item'), findsOneWidget);
    });
  });

  testWidgets('the bottom bar opens the Search tab', (tester) async {
    await pumpApp(tester);
    expect(_key('home-search'), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Raadi'),
      ),
    );
    await tester.pumpAndSettle();
    expect(_screen('S26'), findsOneWidget);
  });

  for (final (String locale, String theme) in [
    ('ar', 'dark'),
    ('en', 'light'),
  ]) {
    testWidgets('search and saved in $locale / $theme', (tester) async {
      await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'settings.v1':
              '{"v":1,"locale":"$locale","theme":"$theme","onboarded":true}',
          'bookmarks.v1': _saved(['step:umrah_tawaf']),
        }),
        initialLocation: AppRoutes.search,
      );
      await _type(tester, locale == 'ar' ? 'طواف' : 'tawaf');
      expect(_key('search-result-step:umrah_tawaf'), findsOneWidget);
      expect(
        directionOf(tester, _key('search-result-step:umrah_tawaf')),
        locale == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(tester.takeException(), isNull);
      GoRouter.of(tester.element(_screen('S26'))).go(AppRoutes.bookmarks);
      await tester.pumpAndSettle();
      expect(_key('bookmark-step:umrah_tawaf'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('search results and bookmark buttons are accessible', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpApp(tester, initialLocation: AppRoutes.search);
    await _type(tester, 'saci');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(find.byTooltip('Kaydi'), findsWidgets);
    handle.dispose();
  });
}
