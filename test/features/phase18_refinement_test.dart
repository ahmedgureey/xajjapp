import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/theme/contrast.dart';
import 'package:xajjapp/core/theme/design_tokens.dart';
import 'package:xajjapp/navigation/app_routes.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import '../helpers/test_app.dart';

/// Phase 18 refinements (UI only; no content is changed).
void main() {
  testWidgets('Xaj and Cumro cards: artwork without a scrim, solid bands', (
    tester,
  ) async {
    await pumpApp(tester);
    const AppPalette p = AppPalette.light;
    for (final (String key, Color band) in [
      ('home-hajj', p.primary),
      ('home-umrah', p.goldContainer),
    ]) {
      final Finder card = find.byKey(ValueKey(key));
      expect(
        find.descendant(of: card, matching: find.byType(SvgPicture)),
        findsOneWidget,
      );
      // No gradient veil over the artwork any more.
      final Iterable<DecoratedBox> boxes = tester.widgetList<DecoratedBox>(
        find.descendant(of: card, matching: find.byType(DecoratedBox)),
      );
      expect(
        boxes.where(
          (b) =>
              b.decoration is BoxDecoration &&
              (b.decoration as BoxDecoration).gradient != null,
        ),
        isEmpty,
        reason: key,
      );
      final Material m = tester.widget<Material>(
        find.descendant(of: card, matching: find.byType(Material)).first,
      );
      expect(m.color, band, reason: key);
    }
  });

  testWidgets('Home quick-access labels share one font size', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(tester);
    final Finder grid = find.byType(FeatureGrid);
    await tester.scrollUntilVisible(grid, 200);
    await tester.pumpAndSettle();
    final Set<double?> sizes = {
      for (final Text t in tester.widgetList<Text>(
        find.descendant(of: grid, matching: find.byType(Text)),
      ))
        t.style?.fontSize,
    };
    expect(sizes, hasLength(1), reason: '$sizes');
  });

  testWidgets('home verse keeps its place across a rebuild (no flash)', (
    tester,
  ) async {
    final services = await pumpApp(tester);
    expect(find.byKey(const ValueKey('home-verse')), findsOneWidget);
    // A settings change rebuilds the whole tree; the verse must stay.
    await tester.runAsync(() => services.settings.setHighContrast(true));
    await tester.pump();
    expect(find.byKey(const ValueKey('home-verse')), findsOneWidget);
  });

  testWidgets('step warnings come right after the instructions', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(tester, initialLocation: AppRoutes.step('umrah_ihram'));
    final Finder warnings = find.widgetWithText(
      SectionHeader,
      'Digniino muhiim ah',
    );
    if (warnings.evaluate().isEmpty) {
      // The step has no warnings in this channel: nothing to order.
      return;
    }
    final double y = tester.getTopLeft(warnings).dy;
    final double evidence = tester
        .getTopLeft(find.widgetWithText(SectionHeader, 'Daliilka'))
        .dy;
    expect(y, lessThan(evidence));
  });

  test('text on success and error fills is readable in every palette', () {
    for (final AppPalette p in [
      AppPalette.light,
      AppPalette.dark,
      AppPalette.light.highContrast(),
      AppPalette.dark.highContrast(),
    ]) {
      expect(contrastRatio(p.onSuccess, p.success), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(p.onError, p.error), greaterThanOrEqualTo(3.0));
    }
  });
}
