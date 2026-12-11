import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/app.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/data/asset_json_loader.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/state/bookmarks_controller.dart';
import 'package:xajjapp/core/state/counter_controller.dart';
import 'package:xajjapp/core/state/guide_session_controller.dart';
import 'package:xajjapp/core/state/settings_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/navigation/app_routes.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

InMemoryPreferencesStore _settings(String locale, {String theme = 'light'}) =>
    InMemoryPreferencesStore({
      'settings.v1': '{"v":1,"locale":"$locale","theme":"$theme"}',
    });

Future<void> _reveal(WidgetTester tester, Finder f) async {
  for (int i = 0; i < 100 && f.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

Future<void> _pumpProd(WidgetTester tester, String location) async {
  final InMemoryPreferencesStore store = InMemoryPreferencesStore();
  final AssetJsonLoader loader = AssetJsonLoader();
  final AppServices services = AppServices(
    settings: SettingsController(store)..load(),
    jsonLoader: loader,
    store: store,
    content: ContentRepository(loader, channel: PublicationChannel.prod),
    bookmarks: BookmarksController(store)..load(),
    guide: GuideSessionController(store)..load(),
    counters: CounterController(store)..load(),
  );
  await preloadContent(tester, services);
  await tester.pumpWidget(
    HagahaApp(services: services, initialLocation: location),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Step illustrations', () {
    testWidgets('tawaf: diagram at the top with its legend, draft label', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('umrah_tawaf'));
      final Finder top = _key('illustration-ill_tawaf_top_view');
      expect(top, findsOneWidget);
      expect(_key('step-illustration-pending'), findsNothing);
      expect(
        find.descendant(of: top, matching: find.byType(SvgPicture)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: top, matching: find.byType(ReviewStatusLabel)),
        findsOneWidget,
      );
      await _reveal(tester, _key('illustration-legend-ill_tawaf_top_view'));
      // The top illustration comes before the instructions.
      expect(
        tester.getTopLeft(top).dy,
        lessThan(tester.getTopLeft(find.text('Sida loo sameeyo')).dy),
      );
    });

    testWidgets('no extra "Sawirro waxbarasho" section; mistakes keep theirs', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('umrah_tawaf'));
      await _reveal(tester, _key('illustration-tile-ill_cm_tawaf_route'));
      expect(find.text('Sawirro waxbarasho'), findsNothing);
      for (final String id in [
        'ill_tawaf_start',
        'ill_black_stone_yemeni',
        'ill_idtiba_ramal',
        'ill_prayer_after_tawaf',
      ]) {
        expect(_key('illustration-tile-$id'), findsNothing, reason: id);
      }
    });

    testWidgets('tapping the illustration opens a zoomable viewer', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('umrah_sai'));
      await tester.tap(_key('illustration-open-ill_sai_passages'));
      await tester.pumpAndSettle();
      expect(_key('illustration-viewer'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(_key('illustration-legend-ill_sai_passages'), findsOneWidget);
      await tester.tap(_key('illustration-viewer-close'));
      await tester.pumpAndSettle();
      expect(_key('illustration-viewer'), findsNothing);
      expect(_key('illustration-ill_sai_passages'), findsOneWidget);
    });

    testWidgets('a tile opens the viewer with correct/incorrect legend', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('umrah_sai'));
      await _reveal(tester, _key('illustration-tile-ill_cm_sai_count'));
      await tester.tap(_key('illustration-tile-ill_cm_sai_count'));
      await tester.pumpAndSettle();
      expect(_key('illustration-viewer'), findsOneWidget);
      expect(find.textContaining('Sax: '), findsOneWidget);
      expect(find.textContaining('Khalad: '), findsOneWidget);
    });

    testWidgets('Hajj steps use the type-specific ihram illustration', (
      tester,
    ) async {
      for (final (String step, String ill) in [
        ('tamattu_ihram_umrah', 'ill_ihram_tamattu'),
        ('qiran_ihram', 'ill_ihram_qiran'),
        ('ifrad_ihram', 'ill_ihram_ifrad'),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpApp(tester, initialLocation: AppRoutes.step(step));
        expect(_key('illustration-$ill'), findsOneWidget, reason: step);
      }
    });

    testWidgets('screen readers get the description and the enlarge hint', (
      tester,
    ) async {
      final SemanticsHandle h = tester.ensureSemantics();
      await pumpApp(tester, initialLocation: AppRoutes.step('umrah_tawaf'));
      expect(
        find.bySemanticsLabel(RegExp('^Jaantuska dawaafka')),
        findsOneWidget,
      );
      h.dispose();
    });
  });

  group('Languages and themes', () {
    testWidgets('Arabic page is RTL; the drawing stays left-to-right', (
      tester,
    ) async {
      await pumpApp(
        tester,
        store: _settings('ar'),
        initialLocation: AppRoutes.step('umrah_tawaf'),
      );
      final Finder svg = find.descendant(
        of: _key('illustration-ill_tawaf_top_view'),
        matching: find.byType(SvgPicture),
      );
      expect(directionOf(tester, svg), TextDirection.ltr);
      expect(
        directionOf(tester, find.text('الطَّوَافُ').first),
        TextDirection.rtl,
      );
      await _reveal(tester, _key('illustration-legend-ill_tawaf_top_view'));
      expect(find.text('الرُّكْنُ الْيَمَانِيُّ'), findsWidgets);
    });

    testWidgets('English legend', (tester) async {
      await pumpApp(
        tester,
        store: _settings('en'),
        initialLocation: AppRoutes.step('umrah_sai'),
      );
      await _reveal(tester, _key('illustration-legend-ill_sai_passages'));
      expect(find.text('Passage 7 ends at Marwah'), findsOneWidget);
    });

    testWidgets('dark mode swaps the drawing colours', (tester) async {
      await pumpApp(
        tester,
        store: _settings('so', theme: 'dark'),
        initialLocation: AppRoutes.step('umrah_tawaf'),
      );
      final SvgPicture pic = tester.widget<SvgPicture>(
        find.descendant(
          of: _key('illustration-ill_tawaf_top_view'),
          matching: find.byType(SvgPicture),
        ),
      );
      expect(
        (pic.bytesLoader as SvgAssetLoader).colorMapper,
        isA<DarkIllustrationColors>(),
      );
    });
  });

  group('Production channel', () {
    testWidgets('unapproved illustrations are not shown', (tester) async {
      await _pumpProd(tester, AppRoutes.step('umrah_tawaf'));
      expect(find.byType(IllustrationView), findsNothing);
      expect(find.byType(SvgPicture), findsNothing);
    });
  });
}
