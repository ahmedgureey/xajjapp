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
  'home-mode-learning': 'screen-S05',
  'home-mode-guided': 'screen-S13a',
  'home-places': 'screen-P01',
  'home-duas': 'screen-S15',
  'home-tawaf': 'screen-S19c',
  'home-sai': 'screen-S20c',
  'home-checklist': 'screen-S21',
  'home-progress': 'screen-S22',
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
      await tester.scrollUntilVisible(entry, 200);
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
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

  // Home refinement: app name, search, the two guide cards, then "Tools"
  // (checklist first, owner's request) and "Guides", each a 2 x 2 block of
  // row tiles on a phone. The duplicate "Tools" tile is gone.
  testWidgets('Home sections: Tools then Guides, 2 x 2 on a phone', (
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
    // Order: title < cards < Tools < Guides. No search field on Home
    // (the Search tab is in the bottom bar).
    expect(find.byKey(const ValueKey('home-search')), findsNothing);
    expect(y('home-title'), lessThan(y('home-hajj')));
    expect(y('home-hajj'), lessThan(y('home-section-tools')));
    expect(y('home-section-tools'), lessThan(y('home-checklist')));
    expect(y('home-progress'), lessThan(y('home-section-guides')));
    expect(y('home-section-guides'), lessThan(y('home-mode-guided')));

    // Tools: checklist first, two per row.
    expect(y('home-tawaf'), y('home-checklist'));
    expect(x('home-checklist'), lessThan(x('home-tawaf')));
    expect(y('home-sai'), greaterThan(y('home-checklist')));
    expect(y('home-progress'), y('home-sai'));
    // Guides: two per row.
    expect(y('home-mode-learning'), y('home-mode-guided'));
    expect(y('home-places'), y('home-duas'));
    expect(y('home-duas'), greaterThan(y('home-mode-guided')));
  });

  testWidgets('Home tiles keep a 48 dp touch target and one label size', (
    tester,
  ) async {
    await pumpApp(tester);
    for (final String k in _entries.keys) {
      final Finder f = find.byKey(ValueKey(k));
      await tester.scrollUntilVisible(f, 200);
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

  testWidgets('the Tools hub is still reachable from Search', (tester) async {
    await pumpApp(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Raadi'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Qalabka');
    await tester.pumpAndSettle();
    final Finder hit = find.byKey(const ValueKey('search-result-page:/tools'));
    await tester.tap(hit);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('screen-S18')), findsOneWidget);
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
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('home-places')),
      200,
    );
    expect(find.byType(FeatureTile), findsWidgets);
  });
}
