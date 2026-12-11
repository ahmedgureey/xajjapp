import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/constants/storage_keys.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/core/theme/design_tokens.dart';
import 'package:xajjapp/navigation/app_routes.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import '../helpers/test_app.dart';

Finder _navLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  testWidgets('first launch is in Somali', (tester) async {
    final AppServices services = await pumpApp(tester);

    expect(services.settings.locale.languageCode, 'so');
    expect(_navLabel('Hoyga'), findsOneWidget);
  });

  testWidgets('switching language is instant and keeps the current screen', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.settings);

    await tester.tap(find.byKey(const ValueKey('locale-ar')));
    await tester.pumpAndSettle();
    // Same screen, new language and direction, no restart.
    expect(find.text('الْإِعْدَادَاتُ'), findsWidgets);
    expect(_navLabel('الرَّئِيسِيَّةُ'), findsOneWidget);
    expect(directionOf(tester, find.byType(ListView)), TextDirection.rtl);

    await tester.tap(find.byKey(const ValueKey('locale-en')));
    await tester.pumpAndSettle();
    expect(_navLabel('Home'), findsOneWidget);
    expect(directionOf(tester, find.byType(ListView)), TextDirection.ltr);

    await tester.tap(find.byKey(const ValueKey('locale-so')));
    await tester.pumpAndSettle();
    expect(_navLabel('Hoyga'), findsOneWidget);
  });

  testWidgets('the chosen language survives an app restart', (tester) async {
    final InMemoryPreferencesStore store = InMemoryPreferencesStore();
    await pumpApp(tester, store: store, initialLocation: AppRoutes.settings);
    await tester.tap(find.byKey(const ValueKey('locale-ar')));
    await tester.pumpAndSettle();
    expect(store.rawValue(StorageKeys.settings), contains('"locale":"ar"'));

    // "Restart": throw the widget tree away, bootstrap again from storage.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, store: store);

    expect(_navLabel('الرَّئِيسِيَّةُ'), findsOneWidget);
    expect(directionOf(tester, find.byType(NavigationBar)), TextDirection.rtl);
  });

  testWidgets('the onboarding language screen switches language', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.onboardingLanguage);
    expect(find.text('Dooro luqadda'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('locale-en')));
    await tester.pumpAndSettle();
    expect(find.text('Choose language'), findsOneWidget);
  });

  testWidgets('language selector shows native and translated names', (
    tester,
  ) async {
    // Onboarding keeps the selector with translated names; Settings shows
    // the native names only (owner's design).
    await pumpApp(tester, initialLocation: AppRoutes.onboardingLanguage);

    // Somali UI: "Soomaali" needs no subtitle; others show the Somali name.
    expect(find.text('Soomaali'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Ingiriisi'), findsOneWidget);
    expect(find.text('الْعَرَبِيَّةُ'), findsOneWidget);
    expect(find.text('Carabi'), findsOneWidget);

    // The Arabic name is tagged as Arabic for shaping and screen readers.
    final Text arabicName = tester.widget(find.text('الْعَرَبِيَّةُ'));
    expect(arabicName.locale, const Locale('ar'));

    // Exactly one option is selected, and screen readers are told so.
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byKey(const ValueKey('locale-so'))),
      matchesSemantics(
        isSelected: true,
        hasSelectedState: true,
        isInMutuallyExclusiveGroup: true,
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        label: 'Soomaali',
      ),
    );
    handle.dispose();
  });

  testWidgets('directional icons mirror in Arabic; content stays put', (
    tester,
  ) async {
    final AppServices services = await pumpApp(
      tester,
      initialLocation: AppRoutes.umrah,
    );
    await services.settings.setLocale('ar');
    await tester.pumpAndSettle();

    final Finder back = find.byIcon(AppIcons.back);
    expect(back, findsOneWidget);
    expect(AppIcons.back.matchTextDirection, isTrue);
    expect(AppIcons.chevron.matchTextDirection, isTrue);
    expect(directionOf(tester, back), TextDirection.rtl);
    // In RTL the back button sits on the right side of the screen.
    expect(
      tester.getCenter(back).dx,
      greaterThan(
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
      ),
    );
  });

  testWidgets('mixed Arabic and Latin text renders in every language', (
    tester,
  ) async {
    final AppServices services = await pumpApp(tester);
    for (final String code in ['so', 'en', 'ar']) {
      await services.settings.setLocale(code);
      await tester.pumpWidget(
        AppScope(
          services: services,
          child: MaterialApp(
            locale: Locale(code),
            theme: AppTheme.light(),
            home: const Scaffold(
              body: Column(
                children: [
                  Text('Talbiyada (التلبية) waa 4 eray — step 3 / 14'),
                  ArabicText(
                    'لَبَّيْكَ',
                  ), // Diacritics shaping only, not content.
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final Finder arabic = find.descendant(
        of: find.byType(ArabicText),
        matching: find.byType(Text),
      );
      expect(directionOf(tester, arabic), TextDirection.rtl);
    }
  });
}
