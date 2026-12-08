import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/constants/app_locales.dart';
import 'package:xajjapp/core/theme/design_tokens.dart';
import 'package:xajjapp/features/dev/presentation/design_system_screen.dart';
import 'package:xajjapp/l10n/l10n.dart';

/// Renders every component (both themes) on small and large screens, in
/// all three languages, at 100% and 200% text. Any overflow fails the test.
void main() {
  const Map<String, Size> screens = {
    'small phone 320x568': Size(320, 568),
    'iPhone 390x844': Size(390, 844),
    'tablet 768x1024': Size(768, 1024),
  };

  Future<void> pumpShowcase(
    WidgetTester tester, {
    required Locale locale,
    required Size size,
    required double scale,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: AppLocales.all,
        localizationsDelegates: appLocalizationsDelegates,
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const DesignSystemScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Scrolls through the whole showcase so every component is laid out.
  Future<void> scrollThrough(WidgetTester tester) async {
    final Finder list = find.byType(Scrollable).first;
    for (int i = 0; i < 80; i++) {
      await tester.drag(list, const Offset(0, -500));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  }

  for (final Locale locale in AppLocales.all) {
    for (final MapEntry<String, Size> screen in screens.entries) {
      for (final double scale in [1.0, 2.0]) {
        testWidgets(
          'no overflow: ${locale.languageCode}, ${screen.key}, text ${scale}x',
          (tester) async {
            await pumpShowcase(
              tester,
              locale: locale,
              size: screen.value,
              scale: scale,
            );
            expect(tester.takeException(), isNull);
            await scrollThrough(tester);
          },
        );
      }
    }
  }

  testWidgets('RTL toggle mirrors the layout of the galleries', (tester) async {
    await pumpShowcase(
      tester,
      locale: AppLocales.somali,
      size: const Size(390, 844),
      scale: 1,
    );
    await tester.tap(find.text('RTL'));
    await tester.pumpAndSettle();

    final Finder firstCard = find.text('Primary · Xiga').first;
    expect(Directionality.of(tester.element(firstCard)), TextDirection.rtl);
    expect(tester.takeException(), isNull);
  });
}
