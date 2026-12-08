# Hagaha Xajka iyo Cumrada — Content Validation Report

| | |
|---|---|
| Document | CONTENT_VALIDATION_REPORT.md |
| Phase | 06 — Religious Content and Evidence System |
| Date | 2026-12-08 |
| Content version | 0.1.0-dev |

**A clean automated report is not scholarly verification.** The checks below find structural problems only.

## 1. Summary

- The religious content infrastructure is built: files, models, parser, validator, publication policy, repository, evidence UI and command-line tool.
- **No religious content is approved.** No reviewer is registered. No edition, numbering scheme or translation has been confirmed.
- **dev channel:** 0 errors, 1 warning.
- **prod channel:** 19 errors, all `C08_unapproved_in_production`. This is the expected result: nothing may ship to production until the board reviews it. In the app, the prod channel hides all of this content and shows the pending states.

## 2. Phase 01–05 review (before this phase)

| Area | Finding | Action in Phase 06 |
|---|---|---|
| Content channel (`AppConfig.contentChannel`) | Already present; release builds default to `prod` | Mapped to the pure-Dart `PublicationChannel` |
| `AssetJsonLoader` | Caches decoded files and uses a background isolate for large files | Reused by `ContentRepository` |
| Screens S10 (step) and S11b (evidence list) | Showed a static pending section for evidence | Now read from the repository, and still show the same pending section while nothing is linked |
| Home verse (`home_hero.json`) | Owner-approved, not verified by the board | Mirrored as `q:3:97` (`pending_review`); rule C12 keeps the two identical |
| CONTENT_MODEL.md statuses and hash | Differ from the Phase 06 brief | Brief's statuses and a revision number adopted; mapping in RELIGIOUS_CONTENT_MODEL.md §9 |
| Hard-coded religious text in UI | None found (scan test passes) | `EvidenceView` takes every text from the data files |

## 3. Validator output

Command: `dart run tool/validate_content.dart` (dev) and `dart run tool/validate_content.dart --channel=prod`.

```
Religious content validation — channel: dev
contentVersion: {0.1.0-dev}
records: 1 evidence, 6 steps, 8 sources, 0 reviewers, 0 rulings, 0 duas
review status: {draft: 18, pending_review: 1}

warn  C04_missing_translation quran.json [q:3:97]: no so/en translation

0 error(s), 1 warning(s).
```

```
Religious content validation — channel: prod
contentVersion: {0.1.0-dev}
records: 1 evidence, 6 steps, 8 sources, 0 reviewers, 0 rulings, 0 duas
review status: {draft: 18, pending_review: 1}

warn  C04_missing_translation quran.json [q:3:97]: no so/en translation
ERROR C08_unapproved_in_production religious_sources.json [src_quran]: source is "draft"; …
ERROR C08 … [src_bukhari], [src_muslim], [src_abu_dawud], [src_tirmidhi], [src_nasai],
            [src_ibn_majah], [src_owner_home_verse]              (sources, draft)
ERROR C08 … quran.json [q:3:97]                                  (evidence, pending_review)
ERROR C08 … umrah.json [guide_umrah], [umrah_miqat], [umrah_ihram], [umrah_talbiyah],
            [umrah_tawaf], [umrah_sai], [umrah_hair]             (guide and steps, draft)
ERROR C08 … hajj_tamattu.json, hajj_qiran.json, hajj_ifrad.json  (guide headers, draft)

19 error(s), 1 warning(s).
```

The prod output is shortened here. The tool prints every line in full.

## 4. Validation rules

| Code | Checks |
|---|---|
| C01 `invalid_structure` | Missing file, invalid JSON, wrong `schemaVersion`, wrong field types, missing required fields, empty strings |
| C02 `duplicate_id` | The same ID in two places, across all files |
| C03 `broken_reference` | Unknown step, evidence, source, ruling or dua category; a ruling and its step not pointing at each other; missing reference text |
| C04 `missing_translation` | Evidence without so/en translation; titles and instructions missing so/en/ar. An error for approved items, a warning for drafts. |
| C05 `invalid_value` | Unknown status, grade, collection, category, school or role; mixed `contentVersion`; Arabic given as a translation; unstable Quran ID |
| C06 `approval_incomplete` | `approved` without 2 current sharia approvals; `verified` without one; an approval for a future revision |
| C07 `translation_approval` | Translation marked approved without a language approval for that language |
| C08 `unapproved_in_production` | Anything not approved, in the prod channel |
| C09 `hadith_rules` | Collection, number, listed numbering scheme, narrator, grade; weak narration approved; grading scholar missing outside Bukhari and Muslim; source not matching the collection |
| C10 `quran_rules` | Surah 1–114, ayah ≥ 1, end ≥ start; no hadith fields |
| C11 `reviewer_invalid` | Approval by an unregistered or inactive reviewer, by a reviewer without that role or language; reviewer without a role |
| C12 `duplicated_text_mismatch` | `home_hero.json` differs from its Quran record |
| C13 `ruling_without_evidence` | rukn, wajib or haram position without evidence; position without a scholarly source; several positions without schools |
| C14 `revision_history` | No history entry for the current revision; history out of order |

## 5. Tests

| Command | Result |
|---|---|
| `dart format .` | 120 files, 0 changed |
| `flutter analyze` | No issues found |
| `flutter test` | **221 passed**, 0 failed (158 existing and 63 new) |

New test files in `test/content/`:

| File | Covers |
|---|---|
| `content_fixture.dart` | A complete approved bundle made of obviously fake text ("FIXTURE …"). No religious wording is used in tests. |
| `content_validator_test.dart` | Each rule C01–C14 triggered on purpose, plus a clean fixture with no issues |
| `content_policy_test.dart` | Multilingual retrieval and Somali fallback; Arabic shows the original only; approval filtering (quorum, stale revision, duplicate reviewer, rejected, prod hides items with errors); evidence linking both ways; rulings with differences |
| `content_assets_test.dart` | Real files: envelope and manifest; dev 0 errors; prod only C08; nothing approved and no invented reviewer; Home verse equals `q:3:97`; repository loads from the asset bundle; a missing asset becomes an issue, not a crash |
| `evidence_view_test.dart` | Arabic, translation, reference and grading; draft label; fallback notice; "translation pending"; Arabic UI; reference built from fields; expandable scholarly differences and explanation |

## 6. Unverified content

| Item | State | What is missing |
|---|---|---|
| `q:3:97` Arabic text | `pending_review`, owner-supplied | Check against the chosen mushaf (S-1); 2 sharia approvals |
| `q:3:97` translations | none | Licensed Somali and English translations (S-3) and language review |
| Home verse (`home_hero.json`) | Shown on Home as owner-approved | Not board-verified. It keeps its own file for now; once `q:3:97` is approved, Home can read it from the repository. |
| 8 source entries | `draft` | Edition, numbering scheme, licence; board approval |
| Umrah guide and 6 step titles | `draft` | Instructions, rulings, evidence (content track) |
| 3 Hajj guide headers | `draft` | Steps (after D-05) |
| Ruling labels and school names | not reviewed | Language review of the Somali labels |
| Dua category titles | not reviewed | Language review |

## 7. Missing sources

- Quran digital text and mushaf edition (S-1)
- Editions and numbering schemes for the six hadith collections (S-2)
- Somali and English translations of the meaning (S-3)
- Scholarly works for rulings, per school (S-4)
- Grading references for narrations outside Bukhari and Muslim (S-5)

## 8. Review requirements

- Appoint at least 2 sharia reviewers and 1 language reviewer each for Somali and English, then register them in `religious_sources.json`.
- Confirm the quorum (D-06) and the baseline methodology (D-05).
- Follow CONTENT_VERIFICATION_GUIDELINES.md for every record and translation.

## 9. Blockers for publishing religious content

1. No reviewers are registered, so nothing can be approved.
2. No sources are confirmed (S-1 … S-5).
3. D-05 and D-06 are open.
4. The review sheet export tool is not built. Editors prepare sheets by hand until it is.

None of these block the next development phase. The app runs with pending states wherever content is missing.
