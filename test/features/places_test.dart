import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/app.dart';
import 'package:xajjapp/bootstrap.dart';
import 'package:xajjapp/core/content/content_policy.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/data/asset_json_loader.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/features/places/geo.dart';
import 'package:xajjapp/features/places/location_service.dart';
import 'package:xajjapp/features/places/places_models.dart';
import 'package:xajjapp/features/places/places_repository.dart';
import 'package:xajjapp/features/places/places_search.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/test_app.dart';

/// GPS stand-in: a fixed status and position, nothing from the device.
class FakeLocationService implements LocationService {
  FakeLocationService({
    this.status = LocationStatus.allowed,
    this.afterRequest,
    this.fix,
  });

  LocationStatus status;
  final LocationStatus? afterRequest;
  final LocationFix? fix;
  int requests = 0;
  int listeners = 0;
  final StreamController<LocationFix> _ctl = StreamController.broadcast(
    sync: true,
  );

  @override
  Future<LocationStatus> check() async => status;

  @override
  Future<LocationStatus> request() async {
    requests++;
    status = afterRequest ?? status;
    return status;
  }

  @override
  Stream<LocationFix> watch() {
    listeners++;
    final LocationFix? f = fix;
    if (f == null) return _ctl.stream;
    return Stream<LocationFix>.value(f);
  }

  void emit(LocationFix f) => _ctl.add(f);

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

/// About 300 m south of the Kaaba (inside the Makkah map).
final LocationFix nearHaram = LocationFix(
  const GeoPoint(21.4198, 39.8262),
  8,
  DateTime.now(),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('places data', () {
    late PlacesData data;
    setUpAll(() async {
      data = await PlacesRepository(AssetJsonLoader()).load();
    });

    test('loads every place without issues', () {
      expect(data.issues, isEmpty);
      final int makkah = data.places
          .where((p) => p.city == PlaceCity.makkah)
          .length;
      final int madinah = data.places
          .where((p) => p.city == PlaceCity.madinah)
          .length;
      // The brief lists 17 Makkah and 11 Madinah places; Mash'ar al-Haram
      // is listed apart from Muzdalifah.
      expect(makkah, 18);
      expect(madinah, 11);
    });

    test('each place has three names, coordinates in its city and a '
        'licensed photo that exists', () {
      for (final Place p in data.places) {
        for (final String l in ['so', 'en', 'ar']) {
          expect(p.names[l], isNotNull, reason: '${p.id} $l');
        }
        final (double lat, double lng) = p.city == PlaceCity.makkah
            ? (21.4, 39.85)
            : (24.47, 39.6);
        expect(Geo.distanceM(p.point, GeoPoint(lat, lng)), lessThan(40000));
        final PlaceImage? img = p.image;
        if (img != null) {
          expect(File(img.file).existsSync(), isTrue, reason: img.file);
          expect(img.author, isNotEmpty);
          expect(img.license, isNotEmpty);
        }
      }
    });

    test('each place has a summary and titled sections in so, en, ar', () {
      for (final Place p in data.places) {
        final List<LocalizedText> texts = [
          p.summary,
          for (final PlaceSection s in p.sections) ...[
            s.title,
            ...s.paragraphs,
            ...s.bullets,
          ],
        ];
        expect(p.sections, isNotEmpty, reason: p.id);
        for (final LocalizedText t in texts) {
          for (final String l in ['so', 'en', 'ar']) {
            expect(t[l], isNotNull, reason: '${p.id} $l');
          }
        }
        // Quran wording is never written by hand (references only).
        expect(texts.any((t) => (t['ar'] ?? '').contains('﴿')), isFalse);
      }
    });

    test('no place is approved: all wait for scholarly review', () {
      for (final Place p in data.places) {
        expect(p.review.status, isNot(ReviewStatus.approved), reason: p.id);
        expect(p.review.approvals, isEmpty);
      }
    });

    test('production hides the text of unapproved places', () {
      const ContentPolicy prod = ContentPolicy(PublicationChannel.prod, {});
      const ContentPolicy dev = ContentPolicy(PublicationChannel.dev, {});
      for (final Place p in data.places) {
        expect(placeTextVisible(p, prod), isFalse, reason: p.id);
        expect(placeTextVisible(p, dev), isTrue, reason: p.id);
      }
    });

    test('every bundled map area parses and holds features', () async {
      final PlacesRepository repo = PlacesRepository(AssetJsonLoader());
      for (final String a in PlacesRepository.mapAreas) {
        final MapArea m = await repo.map(a);
        expect(m.features.length, greaterThan(50), reason: a);
        expect(m.contains(m.center), isTrue);
      }
    });
  });

  group('geo', () {
    test('distance Haram to Masjid an-Nabawi is about 338 km', () {
      final double d = Geo.distanceM(
        const GeoPoint(21.4225, 39.8262),
        const GeoPoint(24.4672, 39.6112),
      );
      expect(d, closeTo(339000, 3000));
    });

    test('bearing and compass point', () {
      const GeoPoint a = GeoPoint(21.0, 39.0);
      expect(Geo.bearingDeg(a, const GeoPoint(22.0, 39.0)), closeTo(0, 0.5));
      expect(Geo.bearingDeg(a, const GeoPoint(21.0, 40.0)), closeTo(90, 1));
      expect(Geo.compassPoint(2), 'n');
      expect(Geo.compassPoint(135), 'se');
      expect(Geo.compassPoint(350), 'n');
    });

    test('rounding switches to km from 1 km', () {
      expect(Geo.rounded(347), (350, false));
      expect(Geo.rounded(1240), (1.2, true));
      expect(Geo.rounded(996), (1.0, true));
    });
  });

  group('search', () {
    test('matches names in Somali, English and Arabic', () async {
      final PlacesData data = await PlacesRepository(AssetJsonLoader()).load();
      final Place quba = data.place('masjid_quba')!;
      expect(placeMatches(quba, 'quba'), isTrue);
      expect(placeMatches(quba, 'QUBA'), isTrue);
      expect(placeMatches(quba, 'قباء'), isTrue);
      expect(placeMatches(quba, 'Arafat'), isFalse);
      expect(normalizeForSearch('قُبَاء'), normalizeForSearch('قباء'));
    });
  });

  group('LocationController', () {
    test('listens only while held, and only when allowed', () async {
      final FakeLocationService svc = FakeLocationService();
      final LocationController c = LocationController(svc);
      expect(svc.listeners, 0);
      await c.acquire();
      expect(c.status, LocationStatus.allowed);
      expect(svc.listeners, 1);
      svc.emit(nearHaram);
      expect(c.fix, nearHaram);
      c.release();
      await c.acquire();
      expect(svc.listeners, 2);
      c.release();
    });

    test('denied: no stream until the user allows', () async {
      final FakeLocationService svc = FakeLocationService(
        status: LocationStatus.denied,
        afterRequest: LocationStatus.allowed,
      );
      final LocationController c = LocationController(svc);
      await c.acquire();
      expect(c.status, LocationStatus.denied);
      expect(svc.listeners, 0);
      await c.askPermission();
      expect(svc.requests, 1);
      expect(c.status, LocationStatus.allowed);
      expect(svc.listeners, 1);
      c.release();
    });
  });

  group('screens', () {
    testWidgets('Home entry opens Places, city card opens the list', (
      tester,
    ) async {
      // Tall surface: the intro card pushes the list down.
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpApp(tester);
      final Finder entry = find.byKey(const ValueKey('home-places'));
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('screen-P01')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('places-city-madinah')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('screen-P03')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('place-card-masjid_nabawi')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('place-card-masjid_al_haram')),
        findsNothing,
      );
    });

    testWidgets('search sits on top of Places and finds both cities', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.places);
      expect(find.byKey(const ValueKey('places-search')), findsOneWidget);
      expect(find.byKey(const ValueKey('places-city-makkah')), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'quba');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('place-card-masjid_quba')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('places-city-makkah')), findsNothing);
      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('places-empty')), findsOneWidget);
      // Removed tools are gone.
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      for (final String k in ['services', 'nearby', 'hotel', 'saved']) {
        expect(find.byKey(ValueKey('places-tool-$k')), findsNothing);
      }
    });

    testWidgets('city chips switch between Makkah and Madinah places', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.placesCity('makkah'));
      expect(find.byKey(const ValueKey('screen-P02')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('place-card-masjid_al_haram')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('places-city-madinah')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('screen-P03')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('place-card-masjid_nabawi')),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey('place-card-masjid_al_haram'),
          skipOffstage: false,
        ),
        findsNothing,
      );
    });

    testWidgets('denied location: the GPS screen still offers Allow', (
      tester,
    ) async {
      final FakeLocationService svc = FakeLocationService(
        status: LocationStatus.denied,
        afterRequest: LocationStatus.denied,
      );
      await pumpApp(
        tester,
        initialLocation: AppRoutes.placesLocation,
        location: svc,
      );
      expect(find.byKey(const ValueKey('location-banner')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('location-action')));
      await tester.pumpAndSettle();
      expect(svc.requests, 1);
    });

    testWidgets('detail: hero, photo credit and information card; '
        'summary and sections', (tester) async {
      await pumpApp(
        tester,
        initialLocation: AppRoutes.place('masjid_quba'),
        location: FakeLocationService(status: LocationStatus.denied),
      );
      expect(find.byKey(const ValueKey('screen-P06')), findsOneWidget);
      expect(find.byKey(const ValueKey('place-photo-credit')), findsOneWidget);
      expect(find.byKey(const ValueKey('place-info')), findsOneWidget);
      expect(find.text('Masaafada Masjidka Nabiga'), findsOneWidget);
      // Tests build the dev channel, which shows drafts (production
      // hides them: see placeTextVisible above).
      expect(find.byKey(const ValueKey('place-summary')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('place-section-0')),
        200,
      );
      expect(find.byKey(const ValueKey('place-section-0')), findsOneWidget);
      // Removed actions are gone.
      for (final String k in [
        'place-save',
        'place-visited',
        'place-directions',
      ]) {
        expect(find.byKey(ValueKey(k)), findsNothing);
      }
    });

    // The four places that had no photo got licensed ones (2026-12-11):
    // every place now shows a photo with its credit.
    testWidgets('Rawdah shows its licensed photo and credit', (tester) async {
      await pumpApp(
        tester,
        initialLocation: AppRoutes.place('rawdah'),
        location: FakeLocationService(status: LocationStatus.denied),
      );
      expect(find.byKey(const ValueKey('place-image-rawdah')), findsOneWidget);
      expect(find.byKey(const ValueKey('place-noimage-rawdah')), findsNothing);
      expect(find.byKey(const ValueKey('place-photo-credit')), findsOneWidget);
    });

    test('every place has a licensed photo file', () {
      final List<Object?> places =
          (jsonDecode(File('assets/data/places.json').readAsStringSync())
                  as Map<String, Object?>)['records']!
              as List<Object?>;
      for (final Object? p in places) {
        final Map<String, Object?> r = p! as Map<String, Object?>;
        final Map<String, Object?>? img = r['image'] as Map<String, Object?>?;
        expect(img, isNotNull, reason: '${r['id']}');
        expect(File(img!['file']! as String).existsSync(), isTrue);
        for (final String k in ['author', 'license', 'source']) {
          expect(img[k], isNotNull, reason: '${r['id']} $k');
        }
      }
    });

    testWidgets('offline map draws streets and markers with no tiles', (
      tester,
    ) async {
      // Asset reads finish only with real I/O, so the maps are loaded
      // before the first frame.
      final AppServices s = await bootstrap(
        store: InMemoryPreferencesStore(),
        location: FakeLocationService(fix: nearHaram),
      );
      await preloadContent(tester, s);
      await tester.runAsync(() async {
        await s.placesData.map('makkah');
        await s.placesData.map('madinah');
      });
      await tester.pumpWidget(
        HagahaApp(
          services: s,
          initialLocation: AppRoutes.placesMap(area: 'makkah', focus: 'kaaba'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byType(TileLayer), findsNothing);
      expect(find.byType(PolylineLayer), findsOneWidget);
      expect(find.byKey(const ValueKey('map-warning')), findsOneWidget);
      expect(find.byKey(const ValueKey('place-mini-kaaba')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('map-area-madinah')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('map-outside')), findsOneWidget);
    });

    testWidgets('Places mirrors in Arabic', (tester) async {
      await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'settings.v1': '{"v":1,"locale":"ar"}',
        }),
        initialLocation: AppRoutes.places,
      );
      expect(find.text('أَمَاكِنُ الزِّيَارَةِ'), findsWidgets);
      expect(
        directionOf(tester, find.byKey(const ValueKey('screen-P01'))),
        TextDirection.rtl,
      );
    });
  });
}
