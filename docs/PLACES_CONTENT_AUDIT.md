# Places to Visit: content audit

Date: 2026-12-10. Data file: `assets/data/places.json`.

## Status in one line

All 29 place records are **draft** (`review.status: draft`, revision 2, no
approvals). None has been reviewed by a scholar. In production builds the
summary and sections of every place are hidden. Only the photo, name and
information card are shown.

## Page layout (P06)

1. Photo with the name over it (Arabic name under it), then the photo credit.
2. **Summary** card.
3. **Information** card: location (city, and Mina / Muzdalifah / Arafat
   where it applies), type (categories), straight-line distance from
   Masjid al-Haram (Makkah) or Masjid an-Nabawi (Madinah). These rows are
   computed from the data. No unsourced figures such as capacity are shown.
4. **Sections**: a heading, paragraphs, then bullet points (for example
   Significance, History, Rites performed here, Visiting).

The text is original wording in the structure the owner asked for. It was
not copied from the reference app.

## What is shown, by build

| Part | Dev build | Production build (until approved) |
| --- | --- | --- |
| Photo, photo credit, name (so/en/ar) | shown | shown |
| Information card (location, type, distance) | shown | shown |
| Summary | shown | **hidden** |
| Sections | shown | **hidden** |

The rule is `placeTextVisible(place, policy)` in
`lib/features/places/places_repository.dart`. It uses the same
`ContentPolicy.isVisible` as the rest of the app (production needs two
qualified sharia approvals plus language approval). Test:
`test/features/places_test.dart` ("production hides the text of unapproved
places").

## Removed in revision 2

The old fields `classification`, `history`, `significance`, `guidance`,
`references` and `accessibility` were dropped. Their content was rewritten
into `summary` + `sections`. The removed features (essential services,
nearby, Find My Hotel, saved, visited, categories) took `services.json`
and the `places.v1` storage key with them.

## Content awaiting scholarly approval

Every record needs a sharia review of each statement, a check of each
reference, and a language review of the Somali and Arabic text.

| id | English name | City | Sections | References in the text (hadith numbers unverified) |
| --- | --- | --- | --- | --- |
| masjid_al_haram | Masjid Al-Haram | makkah | The House of Allah, Significance, History | Al Imran 3:96; Bukhari 1189; Ibn Majah 1406; Al-Baqarah 2:125 |
| kaaba | The Holy Kaaba | makkah | Significance, History | Al-Baqarah 2:127; Al-Baqarah 2:125; Al-Hajj 22:29 |
| jabal_al_nour | Jabal Al-Nour | makkah | History, Visiting | Quran 96:1–5; Bukhari 3 |
| ghar_hira | Cave of Hira | makkah | History, Visiting | Quran 96:1–5; Bukhari 3 |
| jabal_thawr | Jabal Thawr | makkah | History, Visiting | At-Tawbah 9:40; Bukhari 3653 |
| ghar_thawr | Cave of Thawr | makkah | History, Visiting | At-Tawbah 9:40 |
| jannat_al_mualla | Jannat Al-Mualla | makkah | History, Visiting | Muslim 977 |
| mina | Mina | makkah | Rites performed here, History | Al-Baqarah 2:203; Muslim 1218 |
| jamarat | Jamarat | makkah | Rites performed here, History | Muslim 1297 |
| masjid_al_khayf | Masjid Al-Khayf | makkah | History, Visiting | none |
| muzdalifah | Muzdalifah | makkah | Rites performed here | Al-Baqarah 2:198; Muslim 1218 |
| mashar_al_haram | Al-Mash'ar Al-Haram Mosque | makkah | Rites performed here | Al-Baqarah 2:198; Muslim 1218 |
| arafat | Arafat | makkah | Rites performed here, History | Tirmidhi 889; Abu Dawud 1949; Al-Baqarah 2:198–199; Muslim 1218 |
| jabal_al_rahmah | Jabal Al-Rahmah | makkah | History, Visiting | Muslim 1218 |
| masjid_namirah | Masjid Namirah | makkah | Significance | Muslim 1218 |
| masjid_aisha | Masjid Aisha (Al-Taneem) | makkah | History | Bukhari 1784 |
| masjid_al_jinn | Masjid Al-Jinn | makkah | History, Visiting | Al-Jinn 72:1; Muslim 450 |
| hudaybiyyah | Hudaybiyyah | makkah | History, Visiting | Al-Fath 48:18; Bukhari 2731 |
| masjid_nabawi | Al-Masjid An-Nabawi | madinah | Significance, Visiting, History | Bukhari 1189; Bukhari 1190; Muslim 1394 |
| rawdah | Al-Rawdah | madinah | Significance, Visiting | Bukhari 1196; Muslim 1391 |
| masjid_quba | Masjid Quba | madinah | Significance, History | Bukhari 1193; Muslim 1399; Tirmidhi 324; Ibn Majah 1412 |
| masjid_qiblatayn | Masjid Al-Qiblatayn | madinah | History, Visiting | Al-Baqarah 2:144; Bukhari 40 |
| jannat_al_baqi | Jannat Al-Baqi | madinah | History, Visiting | Muslim 974; Muslim 977 |
| jabal_uhud | Mount Uhud | madinah | History, Visiting | Bukhari 4083; Al Imran 3:121 onwards |
| uhud_martyrs | Uhud Martyrs Cemetery | madinah | History, Visiting | Muslim 977 |
| seven_mosques | The Seven Mosques area | madinah | History, Visiting | Al-Ahzab 33:9–27 |
| masjid_ghamamah | Masjid Al-Ghamamah | madinah | History, Visiting | none |
| masjid_jumuah | Masjid Al-Jumu'ah | madinah | History, Visiting | none |
| dhul_hulayfah | Dhul-Hulayfah (Abyar Ali) | madinah | Significance | Bukhari 1524; Muslim 1181 |

Count: 18 Makkah records (the brief's 17 plus Al-Mash'ar Al-Haram, listed
apart from Muzdalifah) and 11 Madinah records.

## Rules applied while drafting

- **Quran:** the meaning is given in plain words with a `surah ayah`
  reference. No ayah text is stored. If ayah text is wanted later it must
  come from the Tanzil import. A test fails if the Arabic text contains the
  Quran brackets ﴿ ﴾.
- **Hadith:** meaning plus collection and number, inline. No hadith wording
  is quoted. The numbers follow common numbering written from memory and
  **must** be checked against the edition the reviewers use.
- **Tradition versus evidence:** sites known only from history (Masjid
  al-Jinn, Masjid al-Qiblatayn, Masjid al-Ghamamah, Masjid al-Jumu'ah, the
  Seven Mosques) say "by tradition" or "the books of sirah report".
- **No invented virtues:** historical places carry a "Visiting" section that
  says no authentic evidence establishes a special worship or virtue for
  visiting, and that the visit is not part of Hajj or Umrah.
- **Practical warnings:** bullets warn against touching rocks or graves for
  blessing, writing on rocks, and pushing in crowds. The wording needs
  review like the rest.
- **Sources of the text:** `tool/places_data/places_content_makkah.cjs`,
  `places_content_madinah.cjs`; `places_content_apply.cjs` writes them into
  `places.json` and checks that every value has so, en and ar.
