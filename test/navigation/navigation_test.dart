import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('each tab opens its root screen', (tester) async {
    await pumpApp(tester);

    final Map<String, String> tabToScreen = {
      'Hagaha': 'S05',
      'Ducooyinka': 'S15',
      'Qalabka': 'S18',
      'Wax kale': 'S27',
      'Hoyga': 'S04',
    };
    for (final MapEntry<String, String> entry in tabToScreen.entries) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(entry.key),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining(entry.value),
        findsOneWidget,
        reason: entry.key,
      );
    }
  });

  testWidgets('a tab keeps its own stack when switching tabs', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Hagaha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Umrah'));
    await tester.pumpAndSettle();
    expect(find.textContaining('S06'), findsOneWidget);

    await tester.tap(find.text('Ducooyinka'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hagaha'));
    await tester.pumpAndSettle();
    expect(find.textContaining('S06'), findsOneWidget);
  });

  testWidgets('counters open full screen, above the bottom bar', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: '/tools/tawaf');

    expect(find.textContaining('S19'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a valid Hajj type opens', (tester) async {
    await pumpApp(tester, initialLocation: '/guides/hajj/qiran');
    expect(find.text('Hajj: qiran'), findsOneWidget);
  });

  testWidgets('an unknown Hajj type shows not found', (tester) async {
    await pumpApp(tester, initialLocation: '/guides/hajj/unknown');
    expect(find.text('Boggan lama helin.'), findsOneWidget);
  });

  testWidgets('settings screen changes the language', (tester) async {
    await pumpApp(tester, initialLocation: '/more/settings');

    await tester.tap(find.byKey(const ValueKey('locale-en')));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
  });
}
