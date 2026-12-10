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
  'home-tools': 'screen-S18',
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

  testWidgets('quick access grid uses 3 columns on a phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('home-tools')),
      200,
    );

    double y(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dy;
    // The checklist comes first (owner's request).
    expect(y('home-mode-learning'), y('home-checklist'));
    expect(y('home-mode-guided'), y('home-checklist'));
    expect(y('home-places'), greaterThan(y('home-checklist')));
    expect(y('home-duas'), y('home-places'));
    expect(y('home-tawaf'), y('home-places'));
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('home-checklist'))).dx,
      lessThan(
        tester.getTopLeft(find.byKey(const ValueKey('home-mode-learning'))).dx,
      ),
    );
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
      find.byKey(const ValueKey('home-tools')),
      200,
    );
    expect(find.byType(FeatureTile), findsWidgets);
  });
}
