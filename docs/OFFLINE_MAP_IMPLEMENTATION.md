# Offline maps and location: implementation

Date: 2026-12-10.

## Approach

There are **no map tiles**. Each area is a bundled GeoJSON extract of
OpenStreetMap: roads, paths, mosque outlines, cemeteries and parks, with
street names. `flutter_map` draws it with `PolygonLayer`, `PolylineLayer`,
`CircleLayer` and `MarkerLayer` only. Nothing is fetched at run time, so the
maps work fully offline and nothing reveals the user's position to a tile
server.

Areas (`PlacesRepository.mapAreas`): `makkah`, `mina`, `muzdalifah`,
`arafat`, `madinah`. Files in `assets/maps/`, 2.7 MB in total. A file is read
and parsed the first time its map opens, then cached (`PlacesRepository.map`).

## Code

| File | Role |
| --- | --- |
| `lib/features/places/places_models.dart` | `Place`, `PlaceSection`, `MapArea`, `MapFeature`, `GeoPoint`, enums |
| `lib/features/places/places_repository.dart` | Loads `places.json` and maps; `placeTextVisible` |
| `lib/features/places/places_search.dart` | Name search (so/en/ar; Arabic diacritics ignored) |
| `lib/features/places/location_service.dart` | `LocationService` (abstract), `DeviceLocationService` (geolocator), `LocationController` |
| `lib/features/places/geo.dart` | Haversine distance, initial bearing, compass point, rounding |
| `presentation/offline_map.dart` | `OfflineMap` widget |
| `presentation/place_widgets.dart` | Shared widgets: loaders, cards, location banner |
| `presentation/places_home_screen.dart` | P01 |
| `presentation/places_browse_screen.dart` | P02, P03 |
| `presentation/place_detail_screen.dart` | P06 |
| `presentation/places_map_screen.dart` | P07 |
| `presentation/location_status_screen.dart` | P15 |

## Screens and routes

| ID | Route | Screen |
| --- | --- | --- |
| P01 | `/places` | Places to Visit: search on top (results across both cities while typing), Makkah and Madinah cards, offline map, GPS status |
| P02 | `/places/city/makkah` | Makkah places |
| P03 | `/places/city/madinah` | Madinah places |
| P06 | `/place/:id` | Place details: photo with name, summary, information card, sections |
| P07 | `/places/map?area=…&focus=…` | Offline map |
| P15 | `/places/location` | Location permission and GPS status |

P02 and P03 are one screen: the chips "Goobaha Makka" / "Goobaha Madiina"
switch the city, and a toggle shows the list or the map. The screens
P04, P05 and P08 to P14 (categories, separate search, nearby, essential
services, directions, Find My Hotel, saved, visited) were removed at the
owner's request on 2026-12-10, with their routes, data and storage. The Home grid has a new entry,
"Goobaha la booqdo" (`home-places`).

## Drawing

- Background: warm sand in light mode (`#F4EFE3`), dark green-grey in dark
  mode (`#1B2420`).
- Major roads gold, other roads white (light) or grey (dark), each with a thin
  edge. Mosque outlines use the app's primary colour; cemeteries and parks are
  soft green.
- **Street names** appear from zoom 14.5 (major roads), 15.5 (medium) and
  16.8 (all). They are placed major-first, one per screen cell (about 150 px
  wide), and each name at most once per neighbourhood, so names do not pile
  up. Arabic names are used in Arabic; English (falling back to Arabic)
  otherwise.
- Markers: places in green with their category icon. The selected marker
  is larger.
- Rotation is disabled, so north is always up.
- Controls: zoom in, zoom out, and centre on my location (shown when a fix
  exists). All have tooltips and 48 dp touch targets.
- The attribution "© OpenStreetMap contributors (ODbL) · data 2026-12-09" is
  always visible.
- The map screen always shows a warning that it does not show temporary
  closures, crowd-control arrangements or restricted areas, and tells the
  user to follow official instructions.

## Location

- `DeviceLocationService` wraps geolocator. It **checks** status without
  asking. Permission is requested only when the user taps "Allow location".
- `LocationController` shares one position stream (`distanceFilter: 10 m`).
  It listens only while at least one place screen is open (`acquire` /
  `release` via `LocationScope`), so GPS is off everywhere else.
- States shown by the location banner: GPS off (with "Turn on GPS"), not
  granted ("Allow location"), blocked ("Open settings"), unsupported, waiting
  for a signal, stale (older than 2 minutes) and ready with accuracy
  (±m). Accuracy worse than 50 m adds "distances are approximate".
- When location is not available, every place and map can still be
  browsed. Only the "distance from you" labels and the map's position dot
  need a fix.
- The position is kept in memory only. It is never stored and never sent
  anywhere. Places stores nothing on the phone.
- Platform setup:
  - Android: `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION` in
    `AndroidManifest.xml`. No background location.
  - iOS: `NSLocationWhenInUseUsageDescription` in `Info.plist`, in Somali and
    English.

## Distance

Haversine, great-circle, rounded (10 m steps under 1 km, 0.1 km above),
always labelled "straight line". The details page shows the distance from
Masjid al-Haram (Makkah places) or Masjid an-Nabawi (Madinah places);
cards show the distance from the user when a fix exists. There is no
turn-by-turn routing.

## Large text and RTL

The list screens scroll their header together with the cards, and on the map
the header and the bottom panel are each limited in height, so text at 2×
fits a 320 × 568 screen (covered by `screens_overflow_test.dart` for all
Places routes in so/en/ar, light and dark). The UI mirrors in Arabic.

## Known limits

- The maps are extracts with simplified geometry. They are not suitable for
  navigation inside the Haram buildings, tunnels or the Jamarat levels.
- The road network inside the Haram area is sparse (mostly pedestrian).
- On web, browser location works only on secure origins; tests use a fake
  `LocationService`.
- Not tested on a physical Android or iOS device in this session (GPS,
  permission dialogs and the system settings buttons).

## Rebuilding the data

`tool/places_data/` holds the scripts used on 2026-12-09:

- `op.cjs <query.overpass> <out.json>`: runs an Overpass query, with mirror
  fallback. Queries: `roads_*.overpass` and `q1`–`q3.overpass`.
- `convert.cjs`: turns the Overpass road output into the simplified
  `<area>.geojson` files (areas from `areas.json`).
- `wd2.cjs`: fetches Wikidata coordinates into `wd.json` for the cross-check.
- `img.cjs`: downloads the Commons thumbnails into `img/` and writes
  `imgmeta.json` (author, licence, source).
- `places_gen.cjs <out>`: writes `places.json` from the drafted records and
  `imgmeta.json` (revision 1).
- `places_content_makkah.cjs`, `places_content_madinah.cjs` and
  `places_content_apply.cjs`: the revision 2 summary + sections, written
  into `places.json` (run `node tool/places_data/places_content_apply.cjs`).
- `places_l10n.cjs`: adds the original Places strings to the three ARB files
  (strings of removed screens were pruned afterwards). Run it
  from the project root, then run `flutter gen-l10n`.

Run them with Node. Downloads need network access and the owner's approval.
The raw Overpass outputs (about 8 MB) are not kept in the repository.
