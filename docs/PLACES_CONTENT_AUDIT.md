# Places to Visit: content audit

Date: 2026-12-10. Data file: `assets/data/places.json` (contentVersion `0.1.0-dev`).

## Status in one line

All 29 place records are **draft** (`review.status: draft`, revision 1, no
approvals). None has been reviewed by a scholar. In production builds the
religious and historical text of every place is hidden; only the name, city,
category, photo, coordinates and the practical actions are shown.

## What is shown, by build

| Field | Dev build | Production build (until approved) |
| --- | --- | --- |
| Names (so/en/ar), city, category chips | shown | shown |
| Photo and photo credit | shown | shown |
| Coordinates, OSM source, distance, map, directions | shown | shown |
| Save, to-visit, visited, copy location | shown | shown |
| Classification line (ritual / Sunnah visit / historical) | shown | **hidden** |
| Summary, history, significance | shown | **hidden** |
| "No authentic evidence of a special virtue" note | shown | **hidden** |
| Guidance (Sunnah, etiquette, mistakes, safety) | shown | **hidden** |
| References | shown | **hidden** |
| Accessibility notes | shown | **hidden** |

The rule is `placeTextVisible(place, policy)` in
`lib/features/places/places_repository.dart`, which uses the same
`ContentPolicy.isVisible` as the rest of the app (production: two qualified
sharia approvals plus language approval). Test: `test/features/places_test.dart`
("production hides religious text of unapproved places"). Checked in the
browser on the release web build: `/place/jabal_al_nour` showed no
classification, summary, history, guidance, references or accessibility text.

The "no special virtue" statement is attached per place (`noSpecialWorship`)
and is itself a religious judgement, so it is gated too.

## Content awaiting scholarly approval

Every record below needs: sharia review of the classification, summary,
history, significance and guidance; checking of each reference; and language
review of the Somali and Arabic text.

| id | English name | City | Categories | Classification | No-special-virtue note | References (hadith numbers unverified) |
| --- | --- | --- | --- | --- | --- | --- |
| masjid_al_haram | Masjid Al-Haram | makkah | mosque | sunnah_visit | no | bukhari 1189, bukhari 1190, ibn_majah 1406; Quran 17:1 |
| kaaba | The Holy Kaaba | makkah | ritual | hajj_ritual | no | Quran 2:125, 2:127, 3:96, 22:29; bukhari 1597 |
| jabal_al_nour | Jabal Al-Nour | makkah | historical | historical | yes | bukhari 3 |
| ghar_hira | Cave of Hira | makkah | historical | historical | yes | bukhari 3; Quran 96:1–5 |
| jabal_thawr | Jabal Thawr | makkah | historical | historical | yes | Quran 9:40; bukhari 3653 |
| ghar_thawr | Cave of Thawr | makkah | historical | historical | yes | Quran 9:40; bukhari 3653 |
| jannat_al_mualla | Jannat Al-Mualla | makkah | cemetery, historical | historical | no | muslim 977; Ibn Saad (book) |
| mina | Mina | makkah | ritual | hajj_ritual | no | Quran 2:203; muslim 1218 |
| jamarat | Jamarat | makkah | ritual | hajj_ritual | no | muslim 1297, muslim 1218 |
| masjid_al_khayf | Masjid Al-Khayf | makkah | mosque, historical | historical | yes | none |
| muzdalifah | Muzdalifah | makkah | ritual | hajj_ritual | no | Quran 2:198; muslim 1218 |
| mashar_al_haram | Al-Mash'ar Al-Haram Mosque | makkah | mosque, ritual | hajj_ritual | no | Quran 2:198; muslim 1218 |
| arafat | Arafat | makkah | ritual | hajj_ritual | no | Quran 2:198–199; tirmidhi 889, abu_dawud 1949, muslim 1218 |
| jabal_al_rahmah | Jabal Al-Rahmah | makkah | ritual, historical | historical | yes | muslim 1218 |
| masjid_namirah | Masjid Namirah | makkah | mosque, ritual | hajj_ritual | no | muslim 1218 |
| masjid_aisha | Masjid Aisha (Al-Taneem) | makkah | mosque, miqat | hajj_ritual | no | bukhari 1784 |
| masjid_al_jinn | Masjid Al-Jinn | makkah | mosque, historical | historical | yes | Quran 72:1; muslim 450 |
| hudaybiyyah | Hudaybiyyah | makkah | historical | historical | yes | Quran 48:18; bukhari 2731 |
| masjid_nabawi | Al-Masjid An-Nabawi | madinah | mosque | sunnah_visit | no | bukhari 1189, bukhari 1190 |
| rawdah | Al-Rawdah | madinah | mosque | sunnah_visit | no | bukhari 1196 |
| masjid_quba | Masjid Quba | madinah | mosque | sunnah_visit | no | bukhari 1193, muslim 1399, ibn_majah 1412; Quran 9:108 |
| masjid_qiblatayn | Masjid Al-Qiblatayn | madinah | mosque, historical | historical | yes | Quran 2:144; bukhari 40 |
| jannat_al_baqi | Jannat Al-Baqi | madinah | cemetery | sunnah_visit | no | muslim 974, muslim 977 |
| jabal_uhud | Mount Uhud | madinah | historical | historical | yes | Quran 3:121; bukhari 4083 |
| uhud_martyrs | Uhud Martyrs Cemetery | madinah | cemetery, historical | sunnah_visit | no | bukhari 1343, muslim 977 |
| seven_mosques | The Seven Mosques area | madinah | mosque, historical | historical | yes | Quran 33:9–10 |
| masjid_ghamamah | Masjid Al-Ghamamah | madinah | mosque, historical | historical | yes | bukhari 956 |
| masjid_jumuah | Masjid Al-Jumu'ah | madinah | mosque, historical | historical | yes | Ibn Hisham (book) |
| dhul_hulayfah | Dhul-Hulayfah (Abyar Ali) | madinah | mosque, miqat | hajj_ritual | no | bukhari 1524, muslim 1181, bukhari 1534 |

Count: 18 Makkah records (the brief's 17 plus Al-Mash'ar Al-Haram, listed apart
from Muzdalifah) and 11 Madinah records.

## Rules applied while drafting

- **Quran:** references only (`surah:ayah`). No ayah text is stored in
  `places.json`. If ayah text is wanted later it must come from the Tanzil
  import, as for the rest of the app.
- **Hadith:** stored as references only (collection and number) with
  `toVerify: true`. No hadith wording is stored, and the UI labels each one
  "(to be verified)". The numbers were written from memory of common
  numbering and **must** be checked against the edition the reviewers use.
- **Books:** Ibn Saad (al-Tabaqat al-Kubra) and Ibn Hisham (al-Sirah
  al-Nabawiyyah) are named without volume or page; the UI marks them "(to be
  verified)".
- **No invented virtues:** places with no established act of worship carry
  `noSpecialWorship: true`. The drafted text for those places says they are
  historical and names no reward. Examples: Jabal al-Nour, Cave of Hira,
  Jabal Thawr, Jabal al-Rahmah, Masjid al-Qiblatayn, the Seven Mosques,
  Masjid al-Ghamamah.
- **Mistakes and misconceptions:** guidance of kind `mistake` names practices
  that people commonly do at these sites (wiping walls or rocks for blessing,
  tying cloth, writing on rocks, climbing as worship), so readers are warned.
  The wording needs scholarly review like the rest.
- **Services** (`assets/data/services.json`) carry no religious text and are
  not gated. They state the OSM data date and claim no opening hours.

## Not affected

Saving, the to-visit list and the visited list are stored under the
`places.v1` key and do not touch Hajj/Umrah progress (`progress.v1`). Test:
"saved, to-visit and visited persist locally only".
