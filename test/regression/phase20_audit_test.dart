import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/app.dart';
import 'package:xajjapp/bootstrap.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/navigation/app_routes.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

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
    audio: base.audio,
    guide: base.guide,
    counters: base.counters,
    checklist: base.checklist,
  );
  await tester.runAsync(() => s.content.load());
  await tester.pumpWidget(HagahaApp(services: s, initialLocation: location));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('P20-01 Tools hub shows no placeholder and every link works', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.tools);
    expect(_key('screen-S18'), findsOneWidget);
    expect(find.byType(PendingNotice), findsNothing);
    const Map<String, String> links = {
      'tools-tawaf': 'screen-S19c',
      'tools-sai': 'screen-S20c',
      'tools-checklist': 'screen-S21',
      'tools-progress': 'screen-S22',
    };
    for (final MapEntry<String, String> e in links.entries) {
      await tester.tap(_key(e.key));
      await tester.pumpAndSettle();
      expect(_key(e.value), findsOneWidget, reason: e.key);
      await tester.tap(find.byTooltip('Dib u noqo'));
      await tester.pumpAndSettle();
      expect(_key('screen-S18'), findsOneWidget);
    }
  });

  testWidgets(
    'P20-02 production: an empty dua category shows no sample cards',
    (tester) async {
      await _pumpProd(tester, AppRoutes.duaCategory('talbiyah'));
      expect(_key('screen-S16'), findsOneWidget);
      expect(_key('pending-content'), findsOneWidget);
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
      expect(_key('pending-content'), findsOneWidget);
    },
  );
}
