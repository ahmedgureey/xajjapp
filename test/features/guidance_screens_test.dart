import 'package:flutter/material.dart';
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

// Phase 10 screens: men, women, prohibitions, special circumstances,
// fidya and common mistakes, and the topic detail screen (S24b).

Finder _key(String k) => find.byKey(ValueKey(k));
Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));

InMemoryPreferencesStore _settings(String locale, {String theme = 'light'}) =>
    InMemoryPreferencesStore({
      'settings.v1': '{"v":1,"locale":"$locale","theme":"$theme"}',
    });

Future<void> _reveal(WidgetTester tester, Finder f) async {
  for (int i = 0; i < 100 && f.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
  // Not below: look above (the list may already be scrolled past it).
  for (int i = 0; i < 100 && f.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await _reveal(tester, _key(key));
  await tester.tap(_key(key));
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
  testWidgets('More guidance lists no topics', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.guides);
    // "More guidance" keeps only Continue reading (owner's request); the
    // topics are linked from the Umrah, Hajj and men & women screens.
    expect(find.text('Tilmaamo dheeraad'), findsWidgets);
    for (final String id in [
      'prohibitions',
      'fidya',
      'audience',
      'special',
      'mistakes',
      'evidence-umrah',
      'evidence-hajj',
    ]) {
      expect(_key('guides-$id'), findsNothing, reason: id);
    }
  });

  testWidgets('S23 leads to the four guidance lists', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.audience);
    expect(_screen('S23'), findsOneWidget);
    for (final (String link, String screen) in [
      ('audience-men', 'S23m'),
      ('audience-women', 'S23w'),
      ('audience-prohibitions', 'S24p'),
      ('audience-fidya', 'S24f'),
    ]) {
      await _tap(tester, link);
      expect(_screen(screen), findsOneWidget, reason: link);
      expect(find.byType(ReviewStatusLabel), findsWidgets, reason: link);
      await tester.tap(find.byTooltip('Dib u noqo'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a prohibition shows every part the brief asks for', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.prohibitions);
    await _tap(tester, 'topic-proh_perfume');
    expect(_screen('S24b'), findsOneWidget);
    // No per-school ruling ("Xukunka") section (owner request).
    expect(_key('topic-ruling'), findsNothing);
    expect(find.byType(ReviewStatusLabel), findsWidgets);
    for (final String k in [
      'topic-tag',
      'topic-points',
      'topic-detail-applies_to',
      'topic-detail-exceptions',
      'topic-detail-consequence',
      'topic-detail-deliberate',
      'topic-detail-forgetful',
      'topic-detail-ignorance',
      'topic-detail-necessity',
      'topic-evidence',
    ]) {
      await _reveal(tester, _key(k));
    }
    // No "scholarly differences" section (owner's request).
    expect(_key('topic-detail-differences'), findsNothing);
    // The topic can be saved (Phase 15).
    expect(
      find.descendant(
        of: _key('topic-bookmark'),
        matching: find.byType(IconButton),
      ),
      findsOneWidget,
    );
  });

  testWidgets('evidence opens on tap; a related step link works', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.topic('sc_doubt_tawaf'));
    expect(_key('illustration-ill_cm_tawaf_count'), findsOneWidget);
    expect(_key('topic-illustration-pending'), findsNothing);
    await _tap(tester, 'topic-evidence');
    await _reveal(tester, _key('evidence-h:bukhari:401'));
    await _tap(tester, 'topic-step-umrah_tawaf');
    expect(_screen('S10'), findsOneWidget);
  });

  testWidgets('cases needing a scholar say so; general ones do not', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.topic('sc_ihsar'));
    await _reveal(tester, _key('topic-ask-scholar'));
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpApp(tester, initialLocation: AppRoutes.topic('sc_wheelchair'));
    expect(find.text('Tilmaam guud'), findsOneWidget);
    expect(_key('topic-ask-scholar'), findsNothing);
  });

  testWidgets('common mistakes are grouped in the ten categories', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.mistakes);
    expect(_screen('S25'), findsOneWidget);
    for (final String c in [
      'miqat',
      'ihram',
      'talbiyah',
      'tawaf',
      'sai',
      'arafah',
      'muzdalifah',
      'mina',
      'jamarat',
      'hair',
    ]) {
      await _reveal(tester, _key('mistakes-$c'));
    }
    final Finder card = _key('mistake-mis_hair_women_shave');
    await _reveal(tester, card);
    expect(
      find.descendant(of: card, matching: find.byType(ReviewStatusLabel)),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.byKey(
          const ValueKey('illustration-tile-ill_cm_hair_women'),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('women’s topic in Arabic, dark: right to left', (tester) async {
    await pumpApp(
      tester,
      store: _settings('ar', theme: 'dark'),
      initialLocation: AppRoutes.topic('women_menstruation'),
    );
    expect(_screen('S24b'), findsOneWidget);
    expect(find.text('الْحَيْضُ'), findsWidgets);
    expect(
      Directionality.of(tester.element(_key('topic-tag'))),
      TextDirection.rtl,
    );
    expect(
      Theme.of(tester.element(_key('topic-tag'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('English list shows translated titles', (tester) async {
    await pumpApp(
      tester,
      store: _settings('en'),
      initialLocation: AppRoutes.menGuidance,
    );
    expect(find.text('Guidance for men'), findsWidgets);
    await _reveal(tester, find.text('The talbiyah'));
  });

  testWidgets('an unknown topic shows the unavailable notice', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.topic('nope'));
    expect(_key('topic-unavailable'), findsOneWidget);
  });

  testWidgets('production hides every unreviewed topic and mistake', (
    tester,
  ) async {
    await _pumpProd(tester, AppRoutes.prohibitions);
    expect(_key('guidance-pending'), findsNothing);
    expect(_key('topic-proh_perfume'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpProd(tester, AppRoutes.mistakes);
    expect(_key('mistakes-pending'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpProd(tester, AppRoutes.topic('men_perfume'));
    expect(_key('topic-unavailable'), findsOneWidget);
  });
}
