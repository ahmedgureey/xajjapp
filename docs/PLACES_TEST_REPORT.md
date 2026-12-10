# Places to Visit: test report

Date: 2026-12-10 (redesign). Flutter 3.47.7, Dart 3.13.5, Windows 11.

## Redesign covered by this report

- Removed: essential services, nearby, Find My Hotel, saved, visited,
  categories (screens, routes, data, the `places.v1` storage and 79 unused
  strings).
- P01: search on top, then the Makkah and Madinah cards, offline map, GPS.
- P02/P03: chips "Goobaha Makka" / "Goobaha Madiina" instead of the category
  chips; list/map toggle kept.
- P06: photo with name, Summary card, Information card, titled sections.
- `places.json` revision 2: summary + sections for all 29 places (draft).

## Results

| Check | Result |
| --- | --- |
| `dart analyze` (whole project) | No issues found |
| `dart format` (lib, test) | Clean |
| `flutter test` (full suite) | **646 passed, 0 failed** |
| `test/features/places_test.dart` | 20 passed |
| `flutter build web --release` (prod and dev channels) | Built |

The Android APK was not rebuilt after the redesign (no native change).

## Places tests (`test/features/places_test.dart`)

Unit tests:

- Places data loads with no issues: 18 Makkah and 11 Madinah records.
- Each place has so/en/ar names, coordinates near its city, and (when it has
  one) a photo file that exists, with author and licence.
- Each place has a summary and at least one section, and every title,
  paragraph and bullet has so, en and ar. No Arabic text contains the Quran
  brackets ﴿ ﴾ (Quran wording is never written by hand).
- No place is approved and none has approvals.
- The production policy hides the text of every place; the dev policy shows it.
- All five map areas parse, hold more than 50 features, and contain their centre.
- Geo: distance, bearings and rounding.
- Search matches Somali, English and Arabic names and ignores case and
  Arabic diacritics.
- `LocationController`: the stream runs only while a screen holds it and only
  when allowed.

Widget tests (with a fake `LocationService`, no device GPS):

- The Home entry opens P01, and the Madinah card opens P03 with only Madinah
  places.
- The search field is on P01; typing finds places across both cities and
  replaces the city cards; no match shows the empty note; the removed tool
  entries are absent.
- The city chips switch P02 to P03 and the list to Madinah places.
- With location denied, the GPS screen still offers "Allow location".
- Place details show the photo credit, the Information card with
  "Masaafada Masjidka Nabiga", the summary and the first section (tests run
  the dev channel); save, visited and directions buttons are gone.
- A place with no licensed photo shows the plain tile and no credit.
- The offline map draws `FlutterMap` with **no `TileLayer`**.
- Places mirrors right-to-left in Arabic.

`screens_overflow_test.dart` and `screens_a11y_test.dart` now cover the six
remaining Places routes (P01, P02, P03, P07, P15 and two details) at
320 × 568 with 2× text, in so/en/ar, light and dark.

## Browser check (web builds, localhost, 375 × 812)

- Dev build (port 8093): P01 shows the search field first, then the Makkah
  and Madinah cards. `/place/masjid_al_haram` shows the photo with the name,
  Soo koobid, Macluumaad (Goobta, Nooca), then Baytka Alle and Muhiimadda.
  `/places/city/makkah` shows the two city chips and the list/map toggle.
- Release build (port 8092): `/place/masjid_al_haram` shows the photo, name,
  credit and the Information card only. The summary and sections are hidden
  until approved.

## Not tested

- On a physical Android or iOS device: the real GPS and permission dialogs.
- Web geolocation (needs a secure origin).
- The religious accuracy of the new text and every hadith number: this needs
  scholarly review (see `PLACES_CONTENT_AUDIT.md`).
