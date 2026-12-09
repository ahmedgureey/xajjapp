import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/app.dart';
import 'package:xajjapp/bootstrap.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/test_app.dart';

/// Every screen (Phase 05 routes included), in every language, both themes, on a small phone at
/// 200% text. Any overflow or exception fails.
void main() {
  const List<String> routes = [
    AppRoutes.home,
    // Places to Visit (P01–P15).
    '/places',
    '/places/city/makkah',
    '/places/city/madinah',
    '/places/browse',
    '/places/browse?mode=search',
    '/places/browse?mode=nearby',
    '/place/masjid_al_haram',
    '/place/rawdah',
    '/places/map?area=makkah&focus=kaaba',
    '/places/services',
    '/places/directions/kaaba',
    '/places/hotel',
    '/places/hotel/edit',
    '/places/saved',
    '/places/visited',
    '/places/location',
    AppRoutes.search,
    AppRoutes.bookmarks,
    AppRoutes.settings,
    AppRoutes.about,
    AppRoutes.privacy,
    AppRoutes.sources,
    AppRoutes.reviewers,
    AppRoutes.licences,
    AppRoutes.onboardingLanguage,
    AppRoutes.guides,
    AppRoutes.umrah,
    AppRoutes.hajj,
    '/guides/hajj/tamattu',
    '/guides/hajj/qiran',
    '/guides/hajj/ifrad',
    AppRoutes.hajjCompare,
    '/step/tamattu_ihram_umrah',
    '/step/tamattu_arafah',
    '/step/qiran_sai_early',
    '/step/ifrad_day13',
    '/step/qiran_farewell',
    '/step/umrah_tawaf',
    '/step/umrah_sai',
    '/dua/dua_between_corners',
    '/dua/dua_talbiyah',
    AppRoutes.duas,
    '/dua/sample_dua',
    AppRoutes.tools,
    AppRoutes.tawafCounter,
    AppRoutes.saiCounter,
    '/tools/tawaf?practice=1',
    '/tools/sai?practice=1',
    '/tools/tawaf?step=umrah_tawaf',
    '/tools/sai?step=qiran_sai_late',
    AppRoutes.checklist,
    AppRoutes.progress,
    AppRoutes.progressSteps,
    '/ref/h:bukhari:1549',
    '/mistake/mis_tawaf_direction',
    '/step/sample_step',
    '/ref/sample_ref',
    '/topic/sample_topic',
    AppRoutes.guidedMode,
    '/guided/umrah',
    '/guided/hajj_tamattu/review',
    '/guided/hajj_ifrad/complete',
    AppRoutes.audience,
    AppRoutes.special,
    AppRoutes.mistakes,
    AppRoutes.menGuidance,
    AppRoutes.womenGuidance,
    AppRoutes.prohibitions,
    AppRoutes.fidya,
    '/topic/proh_intimacy',
    '/topic/sc_ihsar',
    '/topic/women_menstruation',
    '/topic/fid_hady',
    '/topic/sc_doubt_sai',
    '/guides/evidence/umrah',
    '/duas/c/talbiyah',
    '/dua/talbiyah_sample_1',
    '/step/umrah_prep',
    '/step/umrah_miqat',
    '/step/umrah_ihram',
    '/step/umrah_talbiyah',
    '/step/umrah_arrival',
    '/step/umrah_tawaf',
    '/step/umrah_sai',
    '/step/umrah_hair',
    AppRoutes.umrahComplete,
    '/dua/dua_masjid_entry',
    AppRoutes.privacy,
    '/not-found',
  ];

  for (final String code in ['so', 'en', 'ar']) {
    for (final String theme in ['light', 'dark']) {
      testWidgets('all screens fit: $code, $theme, 320x568, text 2.0x', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        for (final String route in routes) {
          final AppServices services = await bootstrap(
            store: InMemoryPreferencesStore({
              'settings.v1': '{"v":1,"locale":"$code","theme":"$theme"}',
            }),
          );
          await preloadContent(tester, services);
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            HagahaApp(services: services, initialLocation: route),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: route);

          // Lay out the rest of long screens too.
          final Finder scrollable = find.byType(Scrollable);
          if (scrollable.evaluate().isNotEmpty) {
            await tester.drag(scrollable.first, const Offset(0, -2000));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: route);
          }
        }
      });
    }
  }
}
