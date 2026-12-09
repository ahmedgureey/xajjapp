import 'dart:async';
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
import 'package:xajjapp/features/places/places_controller.dart';
import 'package:xajjapp/features/places/places_models.dart';
import 'package:xajjapp/features/places/places_repository.dart';
import 'package:xajjapp/features/places/presentation/places_browse_screen.dart';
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

    test('loads every place and service without issues', () {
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
      expect(data.services.length, greaterThan(500));
      expect(data.servicesDate, isNotNull);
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

    test('no place is approved: all wait for scholarly review', () {
      for (final Place p in data.places) {
        expect(p.review.status, isNot(ReviewStatus.approved), reason: p.id);
        expect(p.review.approvals, isEmpty);
      }
    });

    test('production hides religious text of unapproved places', () {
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

  group('PlacesController', () {
    test('saved, to-visit and visited persist locally only', () async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final PlacesController c = PlacesController(store)..load();
      await c.toggleSaved('kaaba');
      await c.togglePlan('masjid_quba');
      await c.toggleVisited('masjid_quba');
      final PlacesController again = PlacesController(store)..load();
      expect(again.isSaved('kaaba'), isTrue);
      expect(again.isPlanned('masjid_quba'), isTrue);
      expect(again.isVisited('masjid_quba'), isTrue);
      // Only the places key is written: Hajj/Umrah progress is untouched.
      expect(store.rawValue('progress.v1'), isNull);
      await again.toggleSaved('kaaba');
      expect(again.isSaved('kaaba'), isFalse);
    });

    test('hotel is saved, edited and removed', () async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final PlacesController c = PlacesController(store)..load();
      await c.saveHotel(
        SavedHotel(
          name: 'Hotel A',
          point: const GeoPoint(21.42, 39.82),
          savedAt: DateTime(2026, 12, 10),
          note: 'Room 5',
        ),
      );
      expect(PlacesController(store).hotel, isNull); // not loaded yet
      final PlacesController loaded = PlacesController(store)..load();
      expect(loaded.hotel!.name, 'Hotel A');
      expect(loaded.hotel!.note, 'Room 5');
      await loaded.removeHotel();
      expect((PlacesController(store)..load()).hotel, isNull);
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
      await pumpApp(tester);
      await tester.tap(find.byKey(const ValueKey('home-places')));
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

    testWidgets('category filter and search narrow the list', (tester) async {
      await pumpApp(
        tester,
        initialLocation: AppRoutes.placesBrowse(cat: 'cemetery'),
      );
      expect(
        find.byKey(
          const ValueKey('place-card-jannat_al_baqi'),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('place-card-kaaba'), skipOffstage: false),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('places-filter-all')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'quba');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('place-card-masjid_quba')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('place-card-kaaba'), skipOffstage: false),
        findsNothing,
      );
    });

    testWidgets('denied location still lists places and offers Allow', (
      tester,
    ) async {
      final FakeLocationService svc = FakeLocationService(
        status: LocationStatus.denied,
        afterRequest: LocationStatus.denied,
      );
      await pumpApp(
        tester,
        initialLocation: AppRoutes.placesNearby,
        location: svc,
      );
      expect(find.byKey(const ValueKey('location-banner')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('place-card-masjid_al_haram')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('location-action')));
      await tester.pumpAndSettle();
      expect(svc.requests, 1);
    });

    testWidgets('nearby sorts by straight-line distance', (tester) async {
      await pumpApp(
        tester,
        initialLocation: AppRoutes.placesNearby,
        location: FakeLocationService(fix: nearHaram),
      );
      await tester.pumpAndSettle();
      // The first card is the closest place to a point beside the Haram.
      final List<String> order = [
        for (final Element e
            in find
                .byWidgetPredicate(
                  (w) =>
                      w.key is ValueKey<String> &&
                      (w.key! as ValueKey<String>).value.startsWith(
                        'place-card-',
                      ),
                )
                .evaluate())
          (e.widget.key! as ValueKey<String>).value,
      ];
      expect(order, isNotEmpty);
      expect(
        order.first,
        anyOf('place-card-masjid_al_haram', 'place-card-kaaba'),
      );
      expect(find.textContaining('xariiq toos ah'), findsWidgets);
    });

    testWidgets('detail: photo credit, save and visited stay local', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        initialLocation: AppRoutes.place('masjid_quba'),
        location: FakeLocationService(status: LocationStatus.denied),
      );
      expect(find.byKey(const ValueKey('screen-P06')), findsOneWidget);
      expect(find.byKey(const ValueKey('place-photo-credit')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('place-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('place-save')));
      await tester.pumpAndSettle();
      expect(s.places.isSaved('masjid_quba'), isTrue);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('place-visited')),
        100,
      );
      await tester.tap(find.byKey(const ValueKey('place-visited')));
      await tester.pumpAndSettle();
      expect(s.places.isVisited('masjid_quba'), isTrue);
    });

    testWidgets('place without a licensed photo shows a plain tile', (
      tester,
    ) async {
      await pumpApp(
        tester,
        initialLocation: AppRoutes.place('rawdah'),
        location: FakeLocationService(status: LocationStatus.denied),
      );
      expect(
        find.byKey(const ValueKey('place-noimage-rawdah')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('place-photo-credit')), findsNothing);
    });

    testWidgets('directions show arrow, distance and the no-route note', (
      tester,
    ) async {
      await pumpApp(
        tester,
        initialLocation: AppRoutes.placeDirections('kaaba'),
        location: FakeLocationService(fix: nearHaram),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('directions-arrow')), findsOneWidget);
      expect(find.byKey(const ValueKey('directions-distance')), findsOneWidget);
      expect(find.byKey(const ValueKey('directions-bearing')), findsOneWidget);
      expect(find.textContaining('Woqooyi'), findsWidgets);
    });

    testWidgets('hotel: save with manual coordinates, then remove', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        initialLocation: AppRoutes.placesHotel,
        location: FakeLocationService(status: LocationStatus.denied),
      );
      expect(find.byKey(const ValueKey('hotel-none')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('hotel-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('hotel-save')));
      await tester.pumpAndSettle();
      expect(s.places.hotel, isNull); // validation stops an empty form
      await tester.enterText(
        find.byKey(const ValueKey('hotel-name')),
        'Hotel A',
      );
      await tester.enterText(
        find.byKey(const ValueKey('hotel-lat')),
        '21.4201',
      );
      await tester.enterText(
        find.byKey(const ValueKey('hotel-lng')),
        '39.8250',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('hotel-save')));
      await tester.tap(find.byKey(const ValueKey('hotel-save')));
      await tester.pumpAndSettle();
      expect(s.places.hotel!.name, 'Hotel A');
      expect(find.byKey(const ValueKey('hotel-card')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('hotel-remove')));
      await tester.tap(find.byKey(const ValueKey('hotel-remove')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tirtir hoteelka').last);
      await tester.pumpAndSettle();
      expect(s.places.hotel, isNull);
    });

    testWidgets('services list shows the data date and no opening hours', (
      tester,
    ) async {
      await pumpApp(
        tester,
        initialLocation: AppRoutes.placesServices,
        location: FakeLocationService(fix: nearHaram),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('screen-P09')), findsOneWidget);
      expect(find.textContaining('OpenStreetMap'), findsWidgets);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('services-count')),
        200,
      );
      expect(find.byKey(const ValueKey('services-count')), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('services-type-hospital')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('services-type-hospital')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Isbitaal'), findsWidgets);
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
      expect(find.text('أماكن الزيارة'), findsWidgets);
      expect(
        directionOf(tester, find.byKey(const ValueKey('screen-P01'))),
        TextDirection.rtl,
      );
    });
  });
}
