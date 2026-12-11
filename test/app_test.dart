import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/theme/design_tokens.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('starts on Home in Somali with the 4 reference tabs', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.byType(NavigationBar), findsOneWidget);
    for (final String label in ['Hoyga', 'Raadi', 'Kaydka', 'Dejin']) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
    expect(directionOf(tester, find.byType(NavigationBar)), TextDirection.ltr);
  });

  testWidgets('Arabic switches the whole UI to RTL', (tester) async {
    final AppServices services = await pumpApp(tester);

    await services.settings.setLocale('ar');
    await tester.pumpAndSettle();

    expect(find.text('الرَّئِيسِيَّةُ'), findsWidgets);
    expect(directionOf(tester, find.byType(NavigationBar)), TextDirection.rtl);
  });

  testWidgets('English and dark theme apply at runtime', (tester) async {
    final AppServices services = await pumpApp(tester);

    await services.settings.setLocale('en');
    await services.settings.setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    final MaterialApp app = tester.widget(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.darkTheme?.extension<AppPalette>()?.isDark, isTrue);
    expect(app.theme?.textTheme.bodyLarge?.fontFamily, AppFonts.ui);
  });
}
