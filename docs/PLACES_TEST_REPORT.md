# Places to Visit: test report

Date: 2026-12-10. Flutter 3.47.7, Dart 3.13.5, Windows 11.

## Results

| Check | Result |
| --- | --- |
| `dart analyze` (whole project) | No issues found |
| `dart format` (lib, test) | Clean |
| `flutter test` (full suite) | **650 passed, 0 failed** |
| `test/features/places_test.dart` | 24 passed |
| `flutter build apk --debug` | Built (geolocator, flutter_map and the manifest permissions compile) |
| `flutter build web --release` (dev and prod channels) | Built |

## New tests (`test/features/places_test.dart`)

Unit tests:

- Places data loads with no issues: 18 Makkah and 11 Madinah records, more
  than 500 services, and a services data date.
- Each place has so/en/ar names, coordinates near its city, and (when it has
  one) a photo file that exists, with author and licence.
- No place is approved and none has approvals.
- The production policy hides the text of every place; the dev policy shows it.
- All five map areas parse, hold more than 50 features, and contain their centre.
- Geo: Haram to Masjid an-Nabawi distance is about 339 km; bearings and
  compass points; rounding (347 m → 350 m, 1240 m → 1.2 km, 996 m → 1.0 km).
- Search matches Somali, English and Arabic names and ignores case and
  Arabic diacritics.
- `PlacesController`: saved, to-visit and visited persist, and Hajj/Umrah
  progress (`progress.v1`) is not written. The hotel is saved, reloaded and
  removed.
- `LocationController`: the stream runs only while a screen holds it and only
  when allowed. When denied, nothing listens until the user allows.

Widget tests (with a fake `LocationService`, no device GPS):

- The Home entry opens P01, and the Madinah card opens P03 with only Madinah
  places.
- The category filter and the search narrow the list.
- With location denied, places are still listed and "Allow location" asks
  for permission.
- Nearby lists the closest place to a point beside the Haram first and shows
  "straight line".
- Place details show the photo credit, and save and visited work.
- A place with no licensed photo shows the plain tile and no credit.
- Directions show the arrow, the distance and the bearing with a compass point.
- Hotel: validation blocks an empty form; saving with typed coordinates works;
  removing asks for confirmation.
- Services show the OSM data note and the count, and the hospital filter works.
- The offline map draws `FlutterMap` with **no `TileLayer`**, plus polylines,
  the warning and the focused place card. Switching to Madinah while located
  in Makkah shows "outside this map".
- Places mirrors right-to-left in Arabic.

## Existing tests extended

- `home_screen_test.dart`: `home-places` opens P01; grid row positions updated.
- `screens_overflow_test.dart`: all 16 Places routes (P01–P15, with two place
  details) at 320 × 568 with 2× text, in so/en/ar, light and dark. This found
  three overflows (location banner, list header, map bottom panel), and all
  three were fixed.
- `screens_a11y_test.dart`: the same Places routes.
- `arb_consistency_test.dart`: found one hard-coded string in place details;
  fixed.
- `offline_guard_test.dart`: still passes (no network code added to `lib`).

Bugs found by the tests and fixed: `OfflineMap` read `AppScope` in
`initState` (moved to `didChangeDependencies`).

## Browser check (web builds, localhost)

- Dev build: P01 city cards with photos; the Makkah map with streets, place
  markers and the warning. Street names were drawn many times on top of each
  other, so label de-duplication was added and checked again. Arabic and dark
  mode place details render right-to-left.
- Release build (production channel): `/place/jabal_al_nour` shows the name,
  photo and credit, chips and actions, but no classification, summary,
  history, guidance or references. Accessibility text was still visible, so
  it is now hidden by the same rule (covered by the analyzer and tests; the
  web builds were not rebuilt after that one-line change).

## Not tested

- On a physical Android or iOS device: the real GPS, the permission dialogs,
  "Open settings" / "Turn on GPS", and accuracy in the field.
- Web geolocation (needs a secure origin).
- Map performance on low-end phones with the 1.5 MB Madinah file.
- Field accuracy of the services data (imported unchanged from OSM).
