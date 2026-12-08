# Hagaha Xajka iyo Cumrada — Umrah Verification Report

| | |
|---|---|
| Document | UMRAH_VERIFICATION_REPORT.md |
| Phase | 08 — Umrah guide |
| Date | 2026-12-08 |

**No Umrah content has received scholarly approval.** No reviewer is registered. Every record listed here is `draft` or `pending_review`, has no approvals, and is hidden in production. Automated validation and tests are not scholarly verification.

## 1. What was written and by whom

| Content | Written by | How |
|---|---|---|
| Guide text, steps, instructions, actions, warnings, order notes (`umrah.json`) | The development assistant (an AI) | Draft text for board review |
| Step rulings (`rul_umrah_*`, 8 records) | The development assistant (an AI) | From general fiqh knowledge, per school, citing the school's work (owner's choice "Qabyo + ilo la hubiyay") |
| Common mistakes (`mis_umrah_*`, 11 records) | The development assistant (an AI) | Draft educational guidance |
| Talbiyah and mosque-entry translations (so, en) | The development assistant (an AI) | Draft, marked with `src_draft_translation` |
| Quran wording (q:2:197, 22:29, 2:125, 2:158, 48:27) | **Not typed.** Copied by a script | Tanzil `quran-uthmani`, via api.alquran.cloud |
| Hadith wording (11 new records) | **Not typed.** Copied by a script | hadith-api dataset (fawazahmed0, via jsDelivr), retrieved 2026-12-08. The script checked that each record's number and narrator match the reference |
| Mosque-entry dua wording | **Not typed.** Cut by word position from the imported Abu Dawud 465 | "اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ" |
| Hadith gradings | Copied from the dataset | Including disagreements (§3) |

## 2. Unapproved content (all of it)

| File | Records | Status |
|---|---|---|
| `umrah.json` | 1 guide, 3 sections, 8 steps | draft |
| `rulings.json` | 8 Umrah rulings | draft |
| `hadith.json` | 11 new records | draft |
| `duas.json` | `dua_masjid_entry` (new); translations of `dua_talbiyah` and `dua_masjid_entry` | draft |
| `common_mistakes.json` | 11 records | draft |
| `religious_sources.json` | `src_draft_translation` | draft |

## 3. Points the board must check

1. **Every ruling** in UMRAH_CONTENT_REPORT §3, against the cited works, with volume and page.
2. **Talbiyah ruling.** Hanafi "shart (with the intention)" and Maliki "wajib" are drafted from general knowledge.
3. **Tawaf purity.** Hanafi: purity wajib, not a condition. Confirm the wording.
4. **Hair minimum** per school (order note on `umrah_hair`; mistake `mis_umrah_few_hairs`).
5. **Talbiyah stop time** (order note): most scholars at the start of tawaf; Malikis on entering the Haram or seeing Makkah's houses.
6. **Dhat 'Irq** (order note): attributed to 'Umar; its evidence is being checked.
7. **Disputed grading: Abu Dawud 1883** (Zubair Ali Za'i: da'if). It is shown as disputed. Decide whether to keep it.
8. **References without wording**: h:bukhari:1, 1542, 1727; h:muslim:1181, 1218, 1301, 1907. Confirm numbers and editions. hadith-api's Muslim numbering is **not** Abd al-Baqi's, so Muslim numbers cannot be checked with it.
9. **Draft translations** of the talbiyah and the mosque-entry dua (so, en).
10. **Educational wording of the mistakes**, especially `mis_umrah_round_duas` and `mis_umrah_women_clothing`.
11. **Arabic step text** (titles, instructions) for the Arabic UI.

## 4. Safeguards in place

- Production channel: the overview shows only step titles with the pending notice; step screens show the pending layout; no ruling, evidence, dua or mistake is shown (tests: `umrah_content_test.dart`, `umrah_guide_test.dart` group "Production channel").
- Dev channel: every Umrah screen shows the draft label.
- No dua is attached to a tawaf or sa'i round (test).
- Arabic UI: the dua page shows the original Arabic alone (decision D-14).
- The completion screen does not say that the Umrah was valid. It tells a doubtful pilgrim to ask a qualified scholar.
- No runtime internet, database, backend, analytics or AI. All content is bundled JSON.

## 5. Automated checks run (2026-12-08)

| Command | Result |
|---|---|
| `dart format .` | 129 files, 0 changed |
| `flutter analyze` | No issues found |
| `flutter test` | 275 tests, all passed (Umrah: 8 data tests in `umrah_content_test.dart`, 15 screen tests in `umrah_guide_test.dart`, 4 updated in `phase05_screens_test.dart`; the overflow test now covers the 8 Umrah steps, the completion screen and the mosque-entry dua) |
| `dart run tool/validate_content.dart` (dev) | 0 errors, 79 warnings (48 C04 missing translation, 31 C09 hadith rules: reference-only records) |
| `dart run tool/validate_content.dart --channel=prod` | 274 errors, 243 of them C08 `unapproved_in_production` (expected: nothing may ship before review); the other 31 are the C09 hadith rules, made strict in production |

The prod errors are the intended result: production shows the pending states until the board approves the content.
