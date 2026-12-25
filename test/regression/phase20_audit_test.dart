import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:xajjapp/app.dart';
import 'package:xajjapp/bootstrap.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

/// Opens [location] with the production publication channel, as a
/// release build would.
Future<void> _pumpProd(WidgetTester tester, String location) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final AppServices base = await bootstrap(store: InMemoryPreferencesStore());
  final AppServices s = AppServices(
    settings: base.settings,
    jsonLoader: base.jsonLoader,
    store: base.store,
    content: ContentRepository(
      base.jsonLoader,
      channel: PublicationChannel.prod,
    ),
    bookmarks: base.bookmarks,
    guide: base.guide,
    counters: base.counters,
    checklist: base.checklist,
  );
  await tester.runAsync(() => s.content.load());
  await tester.pumpWidget(HagahaApp(services: s, initialLocation: location));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'P20-01 the removed hubs lead to Home, their screens still open',
    (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.home);
      final GoRouter router = GoRouter.of(tester.element(_key('screen-S04')));
      const Map<String, String> screens = {
        AppRoutes.tools: 'screen-S04',
        AppRoutes.guides: 'screen-S04',
        AppRoutes.tawafCounter: 'screen-S19c',
        AppRoutes.saiCounter: 'screen-S20c',
        AppRoutes.checklist: 'screen-S21',
        AppRoutes.progress: 'screen-S22',
      };
      for (final MapEntry<String, String> e in screens.entries) {
        router.go(e.key);
        await tester.pumpAndSettle();
        expect(_key(e.value), findsOneWidget, reason: e.key);
        // Opened directly, a screen still has a way back to Home.
        if (e.value != 'screen-S04') {
          await tester.tap(find.byTooltip('Dib u noqo'));
          await tester.pumpAndSettle();
          expect(_key('screen-S04'), findsOneWidget, reason: e.key);
        }
      }
    },
  );

  testWidgets(
    'P20-02 production: an empty dua category shows no sample cards',
    (tester) async {
      await _pumpProd(tester, AppRoutes.duaCategory('talbiyah'));
      expect(_key('screen-S16'), findsOneWidget);
      expect(_key('pending-content'), findsNothing);
      expect(_key('dua-sample-1'), findsNothing);
    },
  );

  testWidgets(
    'P20-03 production: a sample dua id shows no sample page and no raw id',
    (tester) async {
      await _pumpProd(tester, AppRoutes.dua('general_sample_1'));
      expect(_key('screen-S17'), findsOneWidget);
      expect(find.text('Tusaale duco 1'), findsNothing);
      expect(find.textContaining('general_sample_1'), findsNothing);
      expect(_key('pending-content'), findsNothing);
    },
  );
}
