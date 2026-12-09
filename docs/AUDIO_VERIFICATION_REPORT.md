# Audio Verification Report (Phase 17)

Date: 2026-12-09 · Content version 0.2.0-dev

## 1. State

| Item | Value |
|---|---|
| Recordings in `assets/data/audio_manifest.json` → `records` | **0** |
| Planned recordings (`planned`) | 26 (one per dua and adhkar) |
| Audio files under `assets/audio/` | none (each folder holds only `README.txt`) |
| Duas or adhkar with `audioId` set | 0 |
| Recordings verified | 0 |
| Recordings approved | 0 |
| **Missing recordings** | **26 of 26** (RCI-014) |

No recording was downloaded or generated in Phase 17. No synthetic recitation is used. The audio player shows its "no recording yet" state on every dua (tested in Phase 11 and Phase 16).

## 2. Missing recordings

| Dua / adhkar | Planned file |
|---|---|
| dua_talbiyah | assets/audio/talbiyah/dua_talbiyah.m4a |
| dua_between_corners | assets/audio/umrah/dua_between_corners.m4a |
| dua_maqam | assets/audio/umrah/dua_maqam.m4a |
| dua_safa | assets/audio/umrah/dua_safa.m4a |
| dua_arafah | assets/audio/hajj/dua_arafah.m4a |
| dua_masjid_entry | assets/audio/umrah/dua_masjid_entry.m4a |
| dua_travel | assets/audio/duas/dua_travel.m4a |
| dua_farewell_traveller | assets/audio/duas/dua_farewell_traveller.m4a |
| dua_ihram_condition | assets/audio/umrah/dua_ihram_condition.m4a |
| dua_masjid_exit | assets/audio/umrah/dua_masjid_exit.m4a |
| dua_masjid_protection | assets/audio/umrah/dua_masjid_protection.m4a |
| dua_safa_dhikr | assets/audio/umrah/dua_safa_dhikr.m4a |
| dua_mashar | assets/audio/hajj/dua_mashar.m4a |
| dua_tashreeq | assets/audio/hajj/dua_tashreeq.m4a |
| dua_taqabbal | assets/audio/duas/dua_taqabbal.m4a |
| dua_la_tuakhidhna | assets/audio/duas/dua_la_tuakhidhna.m4a |
| dua_la_tuzigh | assets/audio/duas/dua_la_tuzigh.m4a |
| dua_zalamna | assets/audio/duas/dua_zalamna.m4a |
| dua_dhikr_shukr | assets/audio/duas/dua_dhikr_shukr.m4a |
| dua_afw | assets/audio/duas/dua_afw.m4a |
| dua_return | assets/audio/duas/dua_return.m4a |
| adh_sayyid_istighfar | assets/audio/adhkar/adh_sayyid_istighfar.m4a |
| adh_bismillah | assets/audio/adhkar/adh_bismillah.m4a |
| adh_morning | assets/audio/adhkar/adh_morning.m4a |
| adh_evening | assets/audio/adhkar/adh_evening.m4a |
| adh_afiyah | assets/audio/adhkar/adh_afiyah.m4a |

## 3. Checks

| Check | Result |
|---|---|
| Every planned entry names an existing dua or adhkar | pass (validator C03 broken references) |
| Every planned path is in a bundled folder with an allowed extension | pass |
| No record points to a missing file | pass (there are no records) |
| Speed, repeat and volume preferences apply when audio exists | tested with a fake engine (Phase 16) |

## 4. What is needed before release

Each recording needs: a licence or written permission, the reciter's name, a check by a qualified reciter that it matches the Arabic shown, and its own review record. See `docs/AUDIO_RECORDING_GUIDELINES.md`.
