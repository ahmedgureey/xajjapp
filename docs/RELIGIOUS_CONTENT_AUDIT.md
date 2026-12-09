# Religious Content Audit (Phase 17)

Date: 2026-12-09 · Content version 0.2.0-dev · Auditor: editor with Claude Code (not a religious authority)

> **Bottom line: the app is NOT ready for release.** No record is verified or approved, no qualified reviewer is recorded, and 4 CRITICAL/HIGH issues are open. The audit found **no wrong Quran or hadith wording and no rite sequence error**. What remains is review work that only qualified scholars and language reviewers can do. Claude Code is not the final religious authority, and nothing in this audit is a scholarly verification.

## 1. Scope and method

| Area | What was checked | Detail |
|---|---|---|
| Quran (21) | Wording, surah and ayah, diacritics, excerpt flag, relevance, translations | `QURAN_VERIFICATION_REPORT.md` |
| Hadith (71) | Wording, number, edition, narrator, grading and grader, translations | `HADITH_VERIFICATION_REPORT.md` |
| Hajj (Tamattu', Qiran, Ifrad) and Umrah | Sequence per type, duplicates, contradictions, Guided Mode | `FIQH_VERIFICATION_REPORT.md` §P17.3 |
| Rulings (58) and guidance (54) | Categories per school, disputes shown as consensus, cases needing a scholar | `FIQH_VERIFICATION_REPORT.md` §P17 |
| Duas (21) and adhkar (5) | Arabic against evidence, per-round claims, translations | this report §4, `TRANSLATION_AUDIT.md` |
| Translations | Somali and English, each with its own status | `TRANSLATION_AUDIT.md` |
| Illustrations (41) | Direction, route and order against the text | `ILLUSTRATION_AUDIT.md` |
| Audio | Recordings and planned files | `AUDIO_VERIFICATION_REPORT.md` |
| Consistency across screens | Same step in different guides, terms, rulings | §5 |

Tools: the content validator (`dart run tool/validate_content.dart`, dev and prod), the new release gate (`dart run tool/release_gate.dart`), and audit scripts that compared the stored text with Tanzil quran-uthmani and the hadith-api dataset. The reference data was downloaded with the user's permission into the session scratchpad. It is not bundled, and the app makes no network calls.

## 2. Results in numbers

### Records

| Kind | Records |
|---|---|
| Quran evidence | 21 |
| Hadith evidence | 71 (+71 explanations) |
| Guides / steps | 4 / 61 (Umrah 8, Tamattu' 19, Qiran 17, Ifrad 17) |
| Rulings | 58 |
| Guidance (men 11, women 12, ihram prohibitions 9, special circumstances 17, fidya 5) | 54 |
| Common mistakes | 24 |
| Duas / adhkar | 21 / 5 (+52 translations) |
| Illustrations | 41 |
| Sources | 15 |
| **Reviewed items in the register** | **498** |

### Status (all 498 items)

| Status | Count |
|---|---|
| draft | 477 |
| pending_review | 21 (the Quran records) |
| verified | **0** |
| approved | **0** |
| rejected | 0 |
| Reviewers recorded | **0** |

### Findings

| Measure | Count |
|---|---|
| Issues found | 16 (CRITICAL 1, HIGH 3, MEDIUM 10, LOW 2) |
| Wording errors found in Quran or hadith | 0 |
| Rite sequence errors found | 0 |
| Corrections applied to religious content | **0** (all corrections are recorded as proposals for a reviewer, as the brief requires) |
| Issues remaining open | 16 |
| Records missing evidence | 1 mistake (`mis_umrah_women_run`); 3 preparation steps carry no evidence (practical advice) |
| Hadith with no Arabic stored | 24 (13 Muslim, 11 others) |
| Hadith with no grade | 4 |
| Quran and hadith with no Somali/English translation | 92 |
| Missing audio recordings | 26 of 26 |
| Missing illustrations | 0 (61 of 61 steps have one; 0 of 41 approved) |

## 3. Key findings

1. **Nothing is approved and no reviewer exists (RCI-001, CRITICAL).** The production channel hides all religious content. The release gate blocks.
2. **Rulings are AI drafts without page references (RCI-002, HIGH).** Categories are internally consistent across the three Hajj guides and disputes are shown per school, but no position has been checked against its book.
3. **Sahih Muslim references are unconfirmed (RCI-003, HIGH).** The imported dataset uses a different numbering, so the 13 references stay pending.
4. **Two weak narrations are cited as evidence (RCI-004, HIGH)**, with their grade recorded. A reviewer must decide how they may be used.
5. Quran: 18 of 21 match Tanzil exactly; 2 differ only by the rub' al-hizb mark; the home verse is in a different script (RCI-005, RCI-006).
6. Hadith: all 47 stored texts are exact excerpts of the dataset (14 differ only in final punctuation); narrators confirmed for all 58 non-Muslim records; 20 of 24 gradings match the dataset and 4 are missing (RCI-008).
7. Duas: all 26 are exact excerpts of their evidence. **No dua is tied to a specific tawaf round or sa'i lap.** The content says so explicitly (`dua_between_corners`, `mis_umrah_round_duas`), and no unsupported per-circuit claim was found anywhere in the data.
8. Special circumstances: 13 of 17 already tell the user to ask a scholar. 3 more records are proposed (RCI-011).
9. Translations: dua translations exist but are unreviewed drafts. Quran and hadith translations are missing (RCI-007, RCI-016). Two Somali spellings are used for sa'i and two forms for Jamarat.
10. Illustrations agree with the text on tawaf direction, the Hijr, sa'i start and end, and Jamarat order, but they are unreviewed AI-assisted drafts (RCI-013).
11. Audio: none (RCI-014).

## 4. Duas and per-circuit claims

| Check | Result |
|---|---|
| Arabic of each dua is an exact continuous part of its evidence record | 26 / 26 |
| A dua assigned to a specific tawaf round or sa'i lap | none found (searched every content file for "each/every/first … seventh round/circuit/lap") |
| Content that warns against fixed per-round duas | `dua_between_corners` context, `mis_umrah_round_duas` |
| Context sentences cite their evidence | yes (each names the collection and number) |
| Repetition counts | only where the evidence states them (`adh_bismillah`: three times) |

## 5. Consistency across screens

| Check | Result |
|---|---|
| Same rite step, same ruling category in all guides | yes |
| Differing notes only where the rite differs | yes (Hanafi Qiran note) |
| Same rite with different detail on different screens | 1 (RCI-012) |
| Validator duplicate-text check (C12) | pass |
| Content versions identical across files | yes (`0.2.0-dev`) |
| Terminology | two spellings for sa'i, two forms for Jamarat (RCI-016) |

## 6. Validation added in Phase 17

| Addition | What it does |
|---|---|
| `lib/core/content/release_gate.dart` | Release gate: G01 prod validator errors; G02 every reviewed item is in the register and no stale entries; G03 register status and revision match the content; G04 every item approved; G05 issue records well formed (severity, status, unique ID); G06 open CRITICAL/HIGH issues block; G07 a closed issue needs a recorded reviewer decision; G08 issues pointing at unknown items (warning) |
| `tool/release_gate.dart` | CLI. `--write-register` refreshes the register records from the content (issues are kept). Exit 1 while blocked. |
| `docs/CONTENT_APPROVAL_REGISTER.json` | 498 records with status, revision and approvals copied from the content, plus the 16 issues |
| `test/content/release_gate_test.dart` | 11 tests: a fully approved fixture passes; each gate rule blocks when broken; the bundled register covers every item and is current; the bundled content is blocked; no approval, approval date or reviewer decision is invented |

The brief's list of validations maps to these checks:

| Brief item | Check |
|---|---|
| Missing references, broken evidence links, wrong illustration references | validator C03 |
| Duplicate IDs | validator C02 |
| Missing translations | validator C04 |
| Missing approval records, missing reviewer info | validator C06/C11; gate G04, G07 |
| Unapproved content in production | validator C08; gate G01, G04 |
| Missing audio | `AUDIO_VERIFICATION_REPORT.md`; validator checks references of planned audio |
| Inconsistent content versions | validator (content version check) |
| Register out of date | gate G02, G03 |

## 7. Commands run

| Command | Result |
|---|---|
| `dart format .` | 186 files, 0 changed (after formatting the new files) |
| `flutter analyze` | No issues found |
| `flutter test` | 594 tests, all passed |
| `dart run tool/validate_content.dart` | 0 errors, 125 warnings (92 C04, 32 C09, 1 C13) |
| `dart run tool/validate_content.dart --channel=prod` | 530 errors (498 C08 unapproved, 32 C09), 93 warnings — expected while nothing is approved |
| `dart run tool/release_gate.dart` | RELEASE BLOCKED: G01, G04, G06 |

## 8. Release readiness

**Not ready.** Release needs, at minimum:

1. A review board recorded in `religious_sources.json` (sharia reviewers for each school, a hadith reviewer, Somali, English and Arabic language reviewers).
2. Every item approved by its reviewers (two qualified sharia approvals per item; one language approval per translation).
3. RCI-001 to RCI-004 resolved with a recorded decision.
4. `dart run tool/release_gate.dart` exiting 0.

## 9. Deliverables

`RELIGIOUS_CONTENT_AUDIT.md` (this file), `QURAN_VERIFICATION_REPORT.md`, `HADITH_VERIFICATION_REPORT.md`, `FIQH_VERIFICATION_REPORT.md` (Phase 17 section added), `TRANSLATION_AUDIT.md`, `ILLUSTRATION_AUDIT.md`, `AUDIO_VERIFICATION_REPORT.md`, `SCHOLAR_REVIEW_PACKAGE.md` (356 records, blank reviewer fields), `CONTENT_APPROVAL_REGISTER.json`, `RELIGIOUS_ISSUES_REGISTER.md`.
