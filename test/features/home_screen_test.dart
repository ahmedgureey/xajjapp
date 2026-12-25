import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import '../helpers/test_app.dart';

/// Every Home entry and the screen it opens.
const Map<String, String> _entries = {
  'home-hajj': 'screen-S07',
  'home-umrah': 'screen-S06',
  // No reading yet: Continue reading opens the Umrah guide.
  'home-continue-reading': 'screen-S06',
  'home-map': 'screen-P07',
  'home-dhikr': 'screen-S19d',
  'home-places': 'screen-P01',
  'home-duas': 'screen-S15',
  'home-tawaf': 'screen-S19c',
  'home-sai': 'screen-S20c',
  'home-checklist': 'screen-S21',
};

void main() {
  // The verse header was removed at the owner's request (after Phase 20).
  testWidgets('Home shows no verse header', (tester) async {
    await pumpApp(tester);
    final Map<String, Object?> data = (jsonDecode(
      File('assets/data/home_hero.json').readAsStringSync(),
    ) as Map).cast<String, Object?>();
    expect(find.text(data['textAr']! as String), findsNothing);
    expect(find.text(data['referenceAr']! as String), findsNothing);
  });

  testWidgets('every Home entry opens its screen and Back returns', (
    tester,
  ) async {
    await pumpApp(tester);
    for (final MapEntry<String, String> e in _entries.entries) {
      final Finder entry = find.byKey(ValueKey(e.key));
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey(e.value)), findsOneWidget, reason: e.key);

      await tester.tap(find.byTooltip('Dib u noqo'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('screen-S04')), findsOneWidget);
    }
  });

  testWidgets('Continue learning is hidden without progress', (tester) async {
    await pumpApp(tester);
    expect(find.byKey(const ValueKey('home-continue')), findsNothing);
  });

  // "Continue" and "Choose a mode" were removed from Home at the owner's
  // request (after Phase 20); the two modes are in the quick-access grid.
  testWidgets('saved progress shows no Continue section on Home', (
    tester,
  ) async {
    await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'progress.v1':
            '{"v":1,"rituals":{"hajj_qiran":{"a":"done","b":"done"}}}',
      }),
    );
    expect(find.byKey(const ValueKey('home-continue')), findsNothing);
    expect(find.text('Xajka Qiraan'), findsNothing);
  });

  // Home refinement: app name, the two guide cards, then "Tools"
  // (checklist first, owner's request) and "Guides", three tiles each, two
  // per row on a phone as before (the third tile starts a second row). Guided mode and progress left Home (owner's
  // request).
  testWidgets('Home sections: Tools two per row, Guides in one row', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);

    expect(find.text('HAGAHA XAJKA'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-tools')), findsNothing);
    expect(find.text('Gelitaan degdeg ah'), findsNothing);

    double y(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dy;
    double x(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dx;
    // Order: title < cards < continue < Tools < Guides. No search field on Home
    // (the Search tab is in the bottom bar).
    expect(find.byKey(const ValueKey('home-search')), findsNothing);
    expect(y('home-title'), lessThan(y('home-hajj')));
    expect(y('home-hajj'), lessThan(y('home-continue-reading')));
    expect(y('home-continue-reading'), lessThan(y('home-section-tools')));
    expect(y('home-section-tools'), lessThan(y('home-checklist')));
    expect(find.byKey(const ValueKey('home-mode-learning')), findsNothing);
    expect(find.byKey(const ValueKey('home-progress')), findsNothing);
    expect(find.byKey(const ValueKey('home-mode-guided')), findsNothing);

    // Tools: checklist first, two per row.
    expect(y('home-tawaf'), y('home-checklist'));
    expect(x('home-checklist'), lessThan(x('home-tawaf')));
    expect(y('home-sai'), greaterThan(y('home-checklist')));
    expect(x('home-sai'), x('home-checklist'));
    expect(y('home-map'), y('home-sai'));
    // Guides: one row of three. (That Home fits one phone screen is
    // checked in a browser: the test font is wider than the real one.)
    expect(y('home-sai'), lessThan(y('home-section-guides')));
    expect(y('home-section-guides'), lessThan(y('home-duas')));
    expect(y('home-places'), y('home-duas'));
    expect(y('home-dhikr'), y('home-duas'));
    expect(x('home-duas'), lessThan(x('home-places')));
    expect(x('home-places'), lessThan(x('home-dhikr')));
    // Home never scrolls (owner's request): no scrollable inside it.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('home-screen')),
        matching: find.byType(Scrollable),
      ),
      findsNothing,
    );
  });

  testWidgets('Home tiles keep a 48 dp touch target and one label size', (
    tester,
  ) async {
    await pumpApp(tester);
    for (final String k in _entries.keys) {
      final Finder f = find.byKey(ValueKey(k));
      final Size s = tester.getSize(f);
      expect(s.height, greaterThanOrEqualTo(48), reason: k);
      expect(s.width, greaterThanOrEqualTo(48), reason: k);
    }
    final Set<double?> sizes = {
      for (final Text t in tester.widgetList<Text>(
        find.descendant(
          of: find.byType(FeatureGrid),
          matching: find.byType(Text),
        ),
      ))
        t.style?.fontSize,
    };
    expect(sizes, hasLength(1), reason: '$sizes');
  });

  testWidgets('My progress is still reachable from Search', (tester) async {
    await pumpApp(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Raadi'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Horumarkayga');
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('search-result-page:/tools')),
      findsNothing,
    );
    final Finder hit = find.byKey(
      const ValueKey('search-result-page:/tools/progress'),
    );
    await tester.tap(hit);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('screen-S22')), findsOneWidget);
  });

  testWidgets('Home mirrors in Arabic and labels are translated', (
    tester,
  ) async {
    final AppServices services = await pumpApp(tester);
    await services.settings.setLocale('ar');
    await tester.pumpAndSettle();

    // Xaj card comes first, so in RTL it sits on the right.
    final double hajj = tester
        .getCenter(find.byKey(const ValueKey('home-hajj')))
        .dx;
    final double umrah = tester
        .getCenter(find.byKey(const ValueKey('home-umrah')))
        .dx;
    expect(hajj, greaterThan(umrah));
    expect(find.text('دَلِيلُ الْحَجِّ'), findsOneWidget);
    expect(find.byType(FeatureTile), findsWidgets);
  });
}
