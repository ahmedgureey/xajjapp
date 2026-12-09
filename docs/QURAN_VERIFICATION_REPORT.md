# Quran Verification Report (Phase 17)

Date: 2026-12-09 · Content version 0.2.0-dev

> **No Quran record is verified or approved.** The checks below compare the stored text with an imported copy of the Tanzil quran-uthmani text by script. A match proves that the text was copied faithfully from that source. It is **not** a scholarly verification, and a qualified reviewer must still check each record against a printed mushaf.

## 1. Method

| Item | Detail |
|---|---|
| Reference text | Tanzil quran-uthmani, fetched from api.alquran.cloud into the session scratchpad (with the user's permission). Treated as data; not bundled. |
| Script | `p17tools/audit.cjs` (scratchpad). It finds each stored ayah by surah and number and compares the stored Arabic with the reference. |
| Bismillah | Removed from ayah 1 of the reference before comparing (Tanzil prefixes it). |
| Match levels | `exact` (identical); `exact_excerpt` (identical continuous part); `letters_only` (identical after removing diacritics and unifying letter forms); `different`. |
| Also checked | Surah and ayah numbers exist; the reference string (`Quran, Surat …`) names the same surah and ayah; excerpt flag agrees with the text; which steps, duas and screens use the record. |

## 2. Results

| Result | Records |
|---|---|
| Records | 21 |
| Exact match with Tanzil (whole ayah) | 18 |
| Identical except the leading rub' al-hizb mark (۞) | 2 (q:2:158, q:2:203) — LOW, RCI-006 |
| Letters match an excerpt, but different script | 1 (q:3:97, home verse) — MEDIUM, RCI-005 |
| Different wording | **0** |
| Wrong surah or ayah number | **0** |
| Somali translation | **0 of 21** — RCI-007 |
| English translation | **0 of 21** — RCI-007 |
| Status | 21 `pending_review`; 0 verified; 0 approved; 0 rejected |

| ID | Comparison | Arabic source | Whole / excerpt | Status |
|---|---|---|---|---|
| q:3:97 | letters match an excerpt; simplified script | src_owner_home_verse | excerpt | pending_review |
| q:2:125 | exact | src_tanzil | whole | pending_review |
| q:2:158 | exact after removing "۞ " | src_tanzil | whole | pending_review |
| q:2:196 | exact | src_tanzil | whole | pending_review |
| q:2:197 | exact | src_tanzil | whole | pending_review |
| q:2:198 | exact | src_tanzil | whole | pending_review |
| q:2:199 | exact | src_tanzil | whole | pending_review |
| q:2:201 | exact | src_tanzil | whole | pending_review |
| q:2:203 | exact after removing "۞ " | src_tanzil | whole | pending_review |
| q:22:28 | exact | src_tanzil | whole | pending_review |
| q:22:29 | exact | src_tanzil | whole | pending_review |
| q:48:27 | exact | src_tanzil | whole | pending_review |
| q:5:95 | exact | src_tanzil | whole | pending_review |
| q:5:96 | exact | src_tanzil | whole | pending_review |
| q:2:286 | exact | src_tanzil | whole | pending_review |
| q:64:16 | exact | src_tanzil | whole | pending_review |
| q:2:127 | exact | src_tanzil | whole | pending_review |
| q:3:8 | exact | src_tanzil | whole | pending_review |
| q:7:23 | exact | src_tanzil | whole | pending_review |
| q:43:13 | exact | src_tanzil | whole | pending_review |
| q:43:14 | exact | src_tanzil | whole | pending_review |

## 3. Quran excerpts used as duas

Seven duas quote part of a verse (`dua_between_corners` q:2:201, `dua_maqam` q:2:125, `dua_safa` q:2:158, `dua_mashar` q:2:198, `dua_tashreeq` q:2:203, `dua_taqabbal` q:2:127, plus the general Quranic duas). Each dua's Arabic was checked by script to be an exact continuous part of its evidence record. All match.

## 4. Diacritics and rendering

- The stored Uthmani text keeps the Tanzil marks (small high letters, pause marks, the tanwin forms `ًۭ`). The app shows it with the bundled Arabic font. Rendering was checked on screen in earlier phases (Phase 05 and Phase 15 screenshots); it was not re-checked in Phase 17.
- q:3:97 uses simplified (imla'i) spelling and a different set of marks from the other 20 records. The reviewer should decide on one script (RCI-005).

## 5. Relevance

Each verse was read against the step or dua that cites it (for example q:2:158 for sa'i, q:2:196 for hady and fidya, q:2:198 for Muzdalifah, q:2:203 for the days of Tashreeq, q:5:95 for hunting in ihram). No verse was found cited for a point it does not address. This is the editor's reading, not a tafsir review.

## 6. What the reviewer must do

1. Check every record against a printed mushaf (Uthmani script, Kufan numbering).
2. Decide RCI-005 (home verse script) and RCI-006 (rub' mark).
3. Choose approved Somali and English translations (RCI-007); they must be imported by script with their licence.
4. Record the decision in the record's `review` block and in the register.
