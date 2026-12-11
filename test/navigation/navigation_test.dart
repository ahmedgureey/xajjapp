import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/features/splash/presentation/splash_screen.dart';
import 'package:xajjapp/navigation/app_router.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/test_app.dart';

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));

/// Simulates the Android system back button.
Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('each tab opens its root screen', (tester) async {
    await pumpApp(tester);

    final Map<String, String> tabToScreen = {
      'Raadi': 'S26',
      'Kaydka': 'S27b',
      'Dejin': 'S28',
      'Hoyga': 'S04',
    };
    for (final MapEntry<String, String> entry in tabToScreen.entries) {
      await tester.tap(_tab(entry.key));
      await tester.pumpAndSettle();
      expect(_screen(entry.value), findsOneWidget, reason: entry.key);
    }
  });

  testWidgets('content screens open full screen with a back button', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('home-umrah')));
    await tester.pumpAndSettle();
    expect(_screen('S06'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.byTooltip('Dib u noqo'));
    await tester.pumpAndSettle();
    expect(_screen('S04'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('system back pops a pushed screen, then leaves a tab for Home', (
    tester,
  ) async {
    await pumpApp(tester);

    // Settings tab → About (full screen) → back → Settings → back → Home.
    await tester.tap(_tab('Dejin'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-about')),
      200,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('settings-about')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-about')));
    await tester.pumpAndSettle();
    expect(_screen('S30'), findsOneWidget);

    await _systemBack(tester);
    expect(_screen('S28'), findsOneWidget);

    await _systemBack(tester);
    expect(_screen('S04'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('system back on Home is not blocked (the app may close)', (
    tester,
  ) async {
    await pumpApp(tester);
    final bool handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    // Nothing to pop inside the app: the platform closes it.
    expect(handled, isFalse);
  });

  testWidgets('a tab keeps its state when switching tabs', (tester) async {
    await pumpApp(tester);

    await tester.tap(_tab('Raadi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'xyzzy');
    await tester.pump(const Duration(milliseconds: 300)); // debounce
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('search-no-results')), findsOneWidget);

    await tester.tap(_tab('Dejin'));
    await tester.pumpAndSettle();
    await tester.tap(_tab('Raadi'));
    await tester.pumpAndSettle();
    // The query and its result state are still there.
    expect(find.text('xyzzy'), findsOneWidget);
    expect(find.byKey(const ValueKey('search-no-results')), findsOneWidget);
  });

  testWidgets('counters open full screen', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.tawafCounter);

    // Nothing open yet: the counter first asks which step to count.
    expect(_screen('S19c'), findsOneWidget);
    expect(find.byKey(const ValueKey('pending-feature')), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a valid Hajj type opens', (tester) async {
    await pumpApp(tester, initialLocation: '/guides/hajj/qiran');
    expect(find.text('Xajka Qiraan'), findsWidgets);
  });

  for (final String bad in [
    '/guides/hajj/unknown',
    '/guides/evidence/zakat',
    '/duas/c/unknown',
    '/guided/unknown',
    '/no/such/page',
  ]) {
    testWidgets('invalid route $bad shows not found', (tester) async {
      await pumpApp(tester, initialLocation: bad);
      expect(find.text('Boggan lama helin.'), findsOneWidget);
    });
  }

  testWidgets('settings screen changes the language', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.settings);

    await tester.tap(find.byKey(const ValueKey('locale-en')));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsWidgets);
  });

  group('splash', () {
    // Owner's request: no language picker on first launch. The app name
    // shows briefly, then Home opens in Somali.
    testWidgets('first launch shows the name, then Home in Somali', (
      tester,
    ) async {
      final store = InMemoryPreferencesStore();
      final services = await pumpApp(
        tester,
        store: store,
        initialLocation: AppRoutes.splash,
      );
      expect(_screen('S01'), findsOneWidget);
      expect(find.text('HAGAHA XAJKA'), findsOneWidget);
      expect(_screen('S02'), findsNothing);

      await tester.pump(SplashScreen.firstLaunchPause);
      await tester.pumpAndSettle();

      expect(_screen('S04'), findsOneWidget);
      expect(_screen('S02'), findsNothing);
      expect(services.settings.onboarded, isTrue);
      expect(store.readJson('settings.v1')?['onboarded'], isTrue);
      expect(store.readJson('settings.v1')?['locale'], 'so');
    });

    testWidgets('a returning user goes straight to Home', (tester) async {
      await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'settings.v1':
              '{"v":1,"locale":"ar","theme":"dark","onboarded":true}',
        }),
        initialLocation: AppRoutes.splash,
      );
      expect(_screen('S04'), findsOneWidget);
      // Language and theme were restored before the first frame.
      expect(
        Directionality.of(tester.element(_screen('S04'))),
        TextDirection.rtl,
      );
      expect(
        Theme.of(tester.element(_screen('S04'))).brightness,
        Brightness.dark,
      );
    });

    testWidgets('the splash adds no delay for a returning user', (
      tester,
    ) async {
      await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'settings.v1':
              '{"v":1,"locale":"so","theme":"light","onboarded":true}',
        }),
        initialLocation: AppRoutes.splash,
      );
      // pumpApp settles without advancing fake time: no timer was used.
      expect(_screen('S01'), findsNothing);
      expect(_screen('S04'), findsOneWidget);
    });
  });

  test('the design system route is excluded from release builds', () {
    bool hasRoute(GoRouter router) => router.configuration.routes
        .whereType<GoRoute>()
        .any((r) => r.path == AppRoutes.designSystem);

    expect(hasRoute(createAppRouter(includeDevRoutes: true)), isTrue);
    expect(hasRoute(createAppRouter(includeDevRoutes: false)), isFalse);
  });
}
