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
| `lib/features/places/places_models.dart` | `Place`, `ServicePoint`, `MapArea`, `MapFeature`, `GeoPoint`, enums |
| `lib/features/places/places_repository.dart` | Loads `places.json`, `services.json` and maps; `placeTextVisible` |
| `lib/features/places/places_controller.dart` | Saved, to-visit, visited and hotel (key `places.v1`) |
| `lib/features/places/location_service.dart` | `LocationService` (abstract), `DeviceLocationService` (geolocator), `LocationController` |
| `lib/features/places/geo.dart` | Haversine distance, initial bearing, compass point, rounding |
| `presentation/offline_map.dart` | `OfflineMap` widget |
| `presentation/place_widgets.dart` | Shared widgets: loaders, cards, location banner, bearing arrow |
| `presentation/places_home_screen.dart` | P01 |
| `presentation/places_browse_screen.dart` | P02, P03, P04, P05, P08 |
| `presentation/place_detail_screen.dart` | P06 |
| `presentation/places_map_screen.dart` | P07 |
| `presentation/places_tools_screens.dart` | P09 to P15 |

## Screens and routes

| ID | Route | Screen |
| --- | --- | --- |
| P01 | `/places` | Places to Visit: city cards, maps and tools |
| P02 | `/places/city/makkah` | Makkah places |
| P03 | `/places/city/madinah` | Madinah places |
| P04 | `/places/browse?cat=…` | Categories (All, Mosques, Historical, Hajj ritual, Miqat, Cemeteries, Essential services, Nearby, Saved) |
| P05 | `/places/browse?mode=search` | Search (so/en/ar names; Arabic diacritics and transliteration marks ignored) |
| P06 | `/place/:id` | Place details |
| P07 | `/places/map?area=…&focus=…` | Offline map |
| P08 | `/places/browse?mode=nearby` | Nearby places (sorted by straight-line distance) |
| P09 | `/places/services` | Essential services |
| P10 | `/places/directions/:target` | Direction and distance (place id, `svc:<id>` or `hotel`) |
| P11 | `/places/hotel` | Find My Hotel |
| P12 | `/places/hotel/edit` | Save or edit hotel |
| P13 | `/places/saved` | Saved places and my list to visit |
| P14 | `/places/visited` | Visited places |
| P15 | `/places/location` | Location permission and GPS status |

Each list screen has a list/map toggle. The Home grid has a new entry,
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
- Markers: places in green with their category icon; services and the hotel
  in gold. The selected marker is larger.
- Rotation is disabled, so north is always up. This matches the direction
  arrow.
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
- When location is not available, every place, map and service can still be
  browsed. Only distances, nearby sorting and directions need a fix.
- The position is kept in memory only. It is never stored and never sent
  anywhere. The hotel's coordinates are stored locally (`places.v1`) only
  when the user saves a hotel.
- Platform setup:
  - Android: `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION` in
    `AndroidManifest.xml`. No background location.
  - iOS: `NSLocationWhenInUseUsageDescription` in `Info.plist`, in Somali and
    English.

## Distance and direction

- Distance: haversine, great-circle, rounded (10 m steps under 1 km, 0.1 km
  above). It is always labelled "straight line", with the note that the
  walking path can be longer.
- Direction: initial bearing from true north, shown as an arrow on a
  north-up dial, with degrees and the compass point. The arrow does **not**
  follow the phone's heading, because no compass package was approved. The
  screen says so.
- "No verified walking route is available" is always shown on the
  directions screen. There is no turn-by-turn routing.

## Find My Hotel

Save by GPS ("Use my current location", with the accuracy noted) or by
typing latitude and longitude (validated: |lat| ≤ 90, |lng| ≤ 180; comma or
dot decimals). Name is required; a note (room, floor, gate) is optional.
The hotel can be edited, removed (with confirmation), shown on the map and
used as a direction target. It is stored on the phone only.

## Large text and RTL

The list screens scroll their header together with the cards, and on the map
the header and the bottom panel are each limited in height, so text at 2×
fits a 320 × 568 screen (covered by `screens_overflow_test.dart` for all
P01–P15 routes in so/en/ar, light and dark). The UI mirrors in Arabic; the
bearing arrow does not mirror, because bearings are geographic.

## Known limits

- The maps are extracts with simplified geometry. They are not suitable for
  navigation inside the Haram buildings, tunnels or the Jamarat levels.
- The road network inside the Haram area is sparse (mostly pedestrian).
- Services are imported unchanged from OSM and have not been checked on site.
  Some carry generic OSM names such as "toilet"; unnamed ones show "(unnamed)".
- No device heading (compass), so the arrow is relative to north.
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
- `svc.cjs <out>`: builds `services.json` from the Overpass output.
- `wd2.cjs`: fetches Wikidata coordinates into `wd.json` for the cross-check.
- `img.cjs`: downloads the Commons thumbnails into `img/` and writes
  `imgmeta.json` (author, licence, source).
- `places_gen.cjs <out>`: writes `places.json` from the drafted records and
  `imgmeta.json`.
- `places_l10n.cjs`: adds the Places strings to the three ARB files. Run it
  from the project root, then run `flutter gen-l10n`.

Run them with Node. Downloads need network access and the owner's approval.
The raw Overpass outputs (about 8 MB) are not kept in the repository.
