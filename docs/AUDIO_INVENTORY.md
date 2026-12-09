# Audio Inventory (Phase 11)

> **No recording is bundled.** No sheikh recording was available with a licence or written permission. As the brief requires, no recording was downloaded and no synthetic recitation was generated. The app shows a "No recording yet" notice instead of player controls, so no button suggests a recording that does not exist.

## 1. State

| Item | Value |
|---|---|
| Recordings in `audio_manifest.json` → `records` | **0** |
| Duas and adhkar with `audioId` set | **0** |
| Planned recordings (`planned`) | 26 (one per dua and adhkar record) |
| Audio files in `assets/audio/**` | none (each folder holds only a `README.txt`) |

## 2. Folders

| Folder | Used for |
|---|---|
| `assets/audio/duas/` | travel, return, general supplications |
| `assets/audio/adhkar/` | morning and evening adhkar |
| `assets/audio/talbiyah/` | the talbiyah |
| `assets/audio/hajj/` | Arafah, Muzdalifah, Mina and Jamarat |
| `assets/audio/umrah/` | miqat/ihram, mosque, tawaf, Safa and Marwah (rites shared by Umrah and Hajj are stored once, here) |

All five folders are listed in `pubspec.yaml`. Allowed extensions are `.mp3` and `.m4a`.

## 3. Missing recordings (planned paths)

| Dua ID | Planned file |
|---|---|
| dua_talbiyah | assets/audio/talbiyah/dua_talbiyah.m4a |
| dua_between_corners | assets/audio/umrah/dua_between_corners.m4a |
| dua_maqam | assets/audio/umrah/dua_maqam.m4a |
| dua_safa | assets/audio/umrah/dua_safa.m4a |
| dua_safa_dhikr | assets/audio/umrah/dua_safa_dhikr.m4a |
| dua_ihram_condition | assets/audio/umrah/dua_ihram_condition.m4a |
| dua_masjid_entry | assets/audio/umrah/dua_masjid_entry.m4a |
| dua_masjid_exit | assets/audio/umrah/dua_masjid_exit.m4a |
| dua_masjid_protection | assets/audio/umrah/dua_masjid_protection.m4a |
| dua_arafah | assets/audio/hajj/dua_arafah.m4a |
| dua_mashar | assets/audio/hajj/dua_mashar.m4a |
| dua_tashreeq | assets/audio/hajj/dua_tashreeq.m4a |
| dua_travel | assets/audio/duas/dua_travel.m4a |
| dua_farewell_traveller | assets/audio/duas/dua_farewell_traveller.m4a |
| dua_return | assets/audio/duas/dua_return.m4a |
| dua_taqabbal | assets/audio/duas/dua_taqabbal.m4a |
| dua_la_tuakhidhna | assets/audio/duas/dua_la_tuakhidhna.m4a |
| dua_la_tuzigh | assets/audio/duas/dua_la_tuzigh.m4a |
| dua_zalamna | assets/audio/duas/dua_zalamna.m4a |
| dua_dhikr_shukr | assets/audio/duas/dua_dhikr_shukr.m4a |
| dua_afw | assets/audio/duas/dua_afw.m4a |
| adh_sayyid_istighfar | assets/audio/adhkar/adh_sayyid_istighfar.m4a |
| adh_bismillah | assets/audio/adhkar/adh_bismillah.m4a |
| adh_morning | assets/audio/adhkar/adh_morning.m4a |
| adh_evening | assets/audio/adhkar/adh_evening.m4a |
| adh_afiyah | assets/audio/adhkar/adh_afiyah.m4a |

A test checks that the planned list names every dua exactly once, uses only allowed folders and extensions, has no duplicate paths, and that none of these files exists yet. That last check makes the test fail if a file is added without a manifest record, which is intentional.

## 4. Adding a recording

1. Get the recording and a **written licence or permission** from the reciter or rights holder (see `AUDIO_RECORDING_GUIDELINES.md`).
2. Save it under its planned path.
3. Add a record to `audio_manifest.json` → `records`:

   ```json
   {
     "id": "aud_dua_talbiyah",
     "duaId": "dua_talbiyah",
     "path": "assets/audio/talbiyah/dua_talbiyah.m4a",
     "reciter": {"so": "…", "en": "…", "ar": "…"},
     "durationMs": 21000,
     "license": {"type": "written permission", "holder": "…", "permission": "PERM-2027-001"},
     "segments": [],
     "review": {"status": "pending_review", "revision": 1, "approvals": [], "history": [ … ]}
   }
   ```

4. Set `"audioId": "aud_dua_talbiyah"` on the dua, remove it from `planned`, and run the validator and tests.

The validator rejects:

- a path outside the folders or with another extension;
- two records with the same path or the same dua;
- a dua that does not name the recording;
- a duration that is missing or not positive;
- segments out of order, or outside the recording or the text.

It also rejects a missing licence and missing approvals, as an error once the record is approved or in production.
