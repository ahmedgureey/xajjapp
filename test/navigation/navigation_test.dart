import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:xajjapp/navigation/app_router.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/test_app.dart';

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  testWidgets('each tab opens its root screen', (tester) async {
    await pumpApp(tester);

    final Map<String, String> tabToScreen = {
      'Raadi': 'S26',
      'Kaydi': 'S27b',
      'Dejin': 'S28',
    };
    for (final MapEntry<String, String> entry in tabToScreen.entries) {
      await tester.tap(_tab(entry.key));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(entry.value),
        findsOneWidget,
        reason: entry.key,
      );
    }
    await tester.tap(_tab('Hoyga'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
  });

  testWidgets('content screens open full screen with a back button', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('home-umrah')));
    await tester.pumpAndSettle();
    expect(find.textContaining('S06'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.byTooltip('Dib u noqo'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a tab keeps its state when switching tabs', (tester) async {
    await pumpApp(tester);

    await tester.tap(_tab('Dejin'));
    await tester.pumpAndSettle();
    await tester.tap(_tab('Raadi'));
    await tester.pumpAndSettle();
    await tester.tap(_tab('Dejin'));
    await tester.pumpAndSettle();
    expect(find.textContaining('S28'), findsOneWidget);
  });

  testWidgets('counters open full screen', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.tawafCounter);

    expect(find.textContaining('S19'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a valid Hajj type opens', (tester) async {
    await pumpApp(tester, initialLocation: '/guides/hajj/qiran');
    expect(find.text('Xajka Qiraan'), findsWidgets);
  });

  testWidgets('an unknown Hajj type shows not found', (tester) async {
    await pumpApp(tester, initialLocation: '/guides/hajj/unknown');
    expect(find.text('Boggan lama helin.'), findsOneWidget);
  });

  testWidgets('settings screen changes the language', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.settings);

    await tester.tap(find.byKey(const ValueKey('locale-en')));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsWidgets);
  });

  test('the design system route is excluded from release builds', () {
    bool hasRoute(GoRouter router) => router.configuration.routes
        .whereType<GoRoute>()
        .any((r) => r.path == AppRoutes.designSystem);

    expect(hasRoute(createAppRouter(includeDevRoutes: true)), isTrue);
    expect(hasRoute(createAppRouter(includeDevRoutes: false)), isFalse);
  });
}
