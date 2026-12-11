# Places to Visit: sources and licences

Date of all downloads: 2026-12-09. The owner approved each source before it
was downloaded. The scripts that fetched and converted the data are in
`tool/places_data/`.

## Map data and coordinates: OpenStreetMap

- **Licence:** Open Database License (ODbL) 1.0.
  © OpenStreetMap contributors, https://www.openstreetmap.org/copyright
- **How it was obtained:** Overpass API queries (`tool/places_data/*.overpass`,
  runner `op.cjs` with mirror fallback), converted by `convert.cjs` to
  simplified GeoJSON (Douglas-Peucker, tolerance 0.00002°).
- **Files:**

| File | Area | Size |
| --- | --- | --- |
| `assets/maps/makkah.geojson` | Makkah (21.370–21.470 N, 39.790–39.870 E) | 654 KB |
| `assets/maps/mina.geojson` | Mina | 310 KB |
| `assets/maps/muzdalifah.geojson` | Muzdalifah | 119 KB |
| `assets/maps/arafat.geojson` | Arafat | 125 KB |
| `assets/maps/madinah.geojson` | Madinah | 1.5 MB |

  Each file records its `source`, `bbox` and data date. Feature properties
  keep the OSM id (`osm`) and the Arabic and English names.
- **Attribution in the app:** every map shows
  "© OpenStreetMap contributors (ODbL) · data 2026-12-09".
- **Share-alike:** the bundled GeoJSON is a derived database under ODbL. If
  the app is distributed, the derived data must remain available under ODbL
  (keeping the files and scripts in this repository meets that).

## Coordinate cross-check: Wikidata

Place coordinates come from the OSM object named in each record
(`coordinates.source`). Where a Wikidata item exists, it was compared
(`coordinates.checkedAgainst`). Wikidata data is CC0. Places with no Wikidata
item (OSM only): mashar_al_haram, masjid_aisha, masjid_al_jinn, hudaybiyyah,
uhud_martyrs, masjid_jumuah.

## Photos: Wikimedia Commons

Files are 900 px Commons thumbnails, 4.9 MB in total, in
`assets/images/places/`. Each place detail shows "Photo: author · licence ·
Wikimedia Commons". CC BY and CC BY-SA licences require that credit, which
the detail page shows. CC BY-SA images were not modified apart from
resizing.

| Place | File | Author | Licence | Source |
| --- | --- | --- | --- | --- |
| masjid_al_haram | masjid_al_haram.jpg | مريم محمد الغلبان | CC0 | https://commons.wikimedia.org/wiki/File:Masjid_al-Haram_2022.jpg |
| kaaba | kaaba.jpg | Aiman titi | CC BY-SA 3.0 | https://commons.wikimedia.org/wiki/File:Kaaba2.JPG |
| jabal_al_nour | jabal_al_nour.jpg | Adiput | Public domain | https://commons.wikimedia.org/wiki/File:Jabal_Nur.JPG |
| ghar_hira | ghar_hira.jpg | User Nazli | Public domain | https://commons.wikimedia.org/wiki/File:Cave_Hira.jpg |
| jabal_thawr | jabal_thawr.jpg | Abdul Razzaq Phulpot… (name cut short in the Commons metadata; take the full name from the file page) | CC BY-SA 3.0 | https://commons.wikimedia.org/wiki/File:Jabele_thor_-_panoramio.jpg |
| jannat_al_mualla | jannat_al_mualla.jpg | Md iet | CC BY-SA 3.0 | https://commons.wikimedia.org/wiki/File:Jannat-ul-Maualla_at_present.JPG |
| mina | mina.jpg | Mubeen Rahman | CC BY 3.0 | https://commons.wikimedia.org/wiki/File:Mina_Overview.JPG |
| jamarat | jamarat.jpg | Al Jazeera English | CC BY-SA 2.0 | https://commons.wikimedia.org/wiki/File:The_sprawling_Jamarat_bridge_-_Flickr_-_Al_Jazeera_English.jpg |
| masjid_al_khayf | masjid_al_khayf.jpg | الشيخ هيثم الدخين | CC BY 4.0 | Commons file "مسجد الخيف.jpg" |
| muzdalifah | muzdalifah.jpg | Arisdp | CC BY-SA 3.0 | https://commons.wikimedia.org/wiki/File:Mabit_in_Muzdalifah.JPG |
| mashar_al_haram | mashar_haram.jpg | الشيخ هيثم الدخين | CC BY 4.0 | Commons file "المشعر الحرام.jpg" |
| arafat | arafat.jpg | Ali | CC BY-SA 2.5 | https://commons.wikimedia.org/wiki/File:Day_of_Hajj._Mecca,_Saudi_Arabia.jpg |
| jabal_al_rahmah | jabal_al_rahmah.jpg | Edibiz | CC0 | Commons file "Mount Arafat(Jabal ar-Raḥmah).jpg" |
| masjid_namirah | masjid_namirah.jpg | Ilhamnobi | CC BY-SA 4.0 | https://commons.wikimedia.org/wiki/File:Masjid_al-Namira.jpg |
| masjid_aisha | masjid_aisha.jpg | Imam Khairul Annas | CC BY-SA 4.0 | https://commons.wikimedia.org/wiki/File:Masjid_Aisha_(1).jpg |
| masjid_al_jinn | masjid_al_jinn.jpg | Richard Mortel | CC BY 2.0 | https://commons.wikimedia.org/wiki/File:Mosque_of_the_Jinn,_Mecca,_Saudi_Arabia_(1).jpg |
| hudaybiyyah | hudaybiyyah.jpg | Sadrettin | CC BY-SA 4.0 | https://commons.wikimedia.org/wiki/File:Masjid_al-Hudaibiyah_06.jpg |
| masjid_nabawi | masjid_nabawi.jpg | Bluemangoa2z (Malayalam Wikipedia) | Public domain | https://commons.wikimedia.org/wiki/File:Madeena_masjid_nabavi_12122008230.jpg |
| masjid_quba | masjid_quba.jpg | Kaliper1 | CC BY-SA 4.0 | https://commons.wikimedia.org/wiki/File:Quba_Mosque_from_Afar_(2024).jpg |
| masjid_qiblatayn | masjid_qiblatayn.jpg | Aiman titi | CC BY-SA 3.0 | https://commons.wikimedia.org/wiki/File:Masjid_al-Qiblatain.jpg |
| jannat_al_baqi | jannat_al_baqi.jpg | Saleh Al Hussain | CC BY 4.0 | https://commons.wikimedia.org/wiki/File:Al-Baqi_Cemetery_2021.jpg |
| jabal_uhud | jabal_uhud.jpg | Adiput | Public domain | https://commons.wikimedia.org/wiki/File:Mount_Uhud.JPG |
| seven_mosques | seven_mosques.jpg | Imam Khairul Annas | CC BY-SA 3.0 | Commons file "Sab'u Masajid.jpg" |
| masjid_ghamamah | masjid_ghamamah.jpg | Diego Delso | CC BY-SA 4.0 | Commons file "Mezquita de Al-Ghamama, Medina, Arabia Saudita, 2025-05-22, DD 03.jpg" |
| dhul_hulayfah | dhul_hulayfah.jpg | Aiman titi | CC BY-SA 3.0 | https://commons.wikimedia.org/wiki/File:Abiar_Ali.jpg |
| ghar_thawr | ghar_thawr.jpg | Abdelrhman 1990 | CC BY-SA 3.0 | https://commons.wikimedia.org/wiki/File:Mecca_9.jpg |
| masjid_jumuah | masjid_jumuah.jpg | Imam Khairul Annas | CC BY-SA 3.0 | https://commons.wikimedia.org/wiki/File:Masjid_Jum%27ah.jpg |
| rawdah | rawdah.jpg | Uleke | CC BY-SA 3.0 | https://commons.wikimedia.org/wiki/File:Rawdah_by_Uleke.jpg |
| uhud_martyrs | uhud_martyrs.jpg | khadim-un-nabi Rao | CC BY-SA 3.0 | https://commons.wikimedia.org/wiki/File:Maqbara_sayyed_us_Shuhada_(_Uhud_Battle_field)_-_panoramio.jpg |

The exact source URL of every photo, including the percent-encoded Arabic
file names, is stored in each record's `image.source` field and in
`tool/places_data/imgmeta.json`.

**Photos added 2026-12-11.** The four places that had no photo (`ghar_thawr`,
`rawdah`, `uhud_martyrs`, `masjid_jumuah`) now have one. The owner approved the
download. Each original was fetched from upload.wikimedia.org, checked by eye
(it shows the named place), resized to 960 px wide and re-encoded as JPEG
(quality 80, EXIF and GPS data dropped); nothing else was changed. Every
place now has a licensed photo.

Three first choices were replaced for quality: a 19th-century Haram photo, a
blurred Muzdalifah photo and a 1965 Jabal al-Rahmah photo.

## Icons

- `assets/icons/home/places.svg`: original line icon in the app's existing
  icon style (folded map with a marker).
- Category icons inside Places are Material Icons (Apache 2.0,
  bundled with Flutter).

## Packages added

| Package | Version | Licence | Use |
| --- | --- | --- | --- |
| flutter_map | ^8.4.0 | BSD-3-Clause | Draws the offline vector map (no tile layer is used) |
| latlong2 | ^0.10.1 | Apache-2.0 | Coordinates for flutter_map |
| geolocator | ^14.2.0 | MIT | Device GPS (on-device only) |

None adds a database or analytics. flutter_map can load tiles, but the app
never adds a `TileLayer`; a test checks this. geolocator asks the operating
system for the position (on Android this is the system or Google Play
services location provider). The app itself sends the position nowhere and
does not store it.

## Reference application

The brief's reference app was used only as functional inspiration (the list
of features). No source code, text, images, branding or UI design were copied.
The details page follows the section structure the owner showed in
screenshots (summary, information, titled sections). Its text is original
wording; see `PLACES_CONTENT_AUDIT.md`.
