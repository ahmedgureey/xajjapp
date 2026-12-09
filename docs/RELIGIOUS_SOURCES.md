# Hagaha Xajka iyo Cumrada — Religious Sources

| | |
|---|---|
| Document | RELIGIOUS_SOURCES.md |
| Phase | 06 |
| Status | Registry prepared. **No edition, translation or numbering scheme has been confirmed by the review board.** |

The machine-readable registry is `assets/data/religious_sources.json`. This document explains it and lists what the board still has to decide.

## 1. Order of authority

1. The Quran.
2. The authentic Sunnah: narrations graded *sahih* or *hasan*.
3. Recognised scholarly works of the four schools, for rulings and for documenting scholarly differences.

A weak (*da'if*) narration may be documented as weak, but it is never approved as evidence (rule C09). A fabricated (*mawdu'*) narration is never shown as evidence.

## 2. Registered sources

All entries have status `draft`, `edition: null` and, for hadith collections, `selectedNumberingScheme: null`.

| ID | Work | Author | Numbering scheme(s) listed | Grading note |
|---|---|---|---|---|
| `src_quran` | The Noble Quran (القرآن الكريم) | — | `kufan` (verse count of the Kufan reading, as in the common Hafs mushaf) | — |
| `src_bukhari` | Sahih al-Bukhari (صحيح البخاري) | Muhammad ibn Isma'il al-Bukhari | `fath_al_bari` | Connected (*musnad*) narrations accepted as authentic. Check that the text cited is a musnad narration, not a chapter heading or a suspended (*mu'allaq*) report. |
| `src_muslim` | Sahih Muslim (صحيح مسلم) | Muslim ibn al-Hajjaj | `fuad_abdulbaqi` | Same as Bukhari |
| `src_abu_dawud` | Sunan Abi Dawud (سنن أبي داود) | Abu Dawud al-Sijistani | `muhyi_al_din_abd_al_hamid` | Mixed grades. Grade each narration individually, naming the scholar. |
| `src_tirmidhi` | Jami' al-Tirmidhi (جامع الترمذي) | Abu 'Isa al-Tirmidhi | `ahmad_shakir` | Mixed grades. Grade individually. |
| `src_nasai` | Sunan al-Nasa'i (سنن النسائي) | Ahmad ibn Shu'ayb al-Nasa'i | `abu_ghuddah` | Mixed grades. Grade individually. |
| `src_ibn_majah` | Sunan Ibn Majah (سنن ابن ماجه) | Muhammad ibn Yazid Ibn Majah | `fuad_abdulbaqi` | Mixed grades. Grade individually. |
| `src_owner_home_verse` | Text supplied by the project owner | — | — | Source of the Home verse text only, until checked against the chosen mushaf |

The numbering schemes listed are the commonly used ones. They are **candidates for the board to confirm**, not confirmed choices. Hadith numbers differ between editions, so every hadith record must name its scheme, and the validator rejects a scheme that is not listed for that source.

**Not registered yet:** translations of the meaning (Somali, English), scholarly works for rulings (one or more per school), and grading works (for example, the grading scholar's book for narrations outside Bukhari and Muslim). They are added when the board chooses them.

## 3. Content in the files today

| Record | Status | Notes |
|---|---|---|
| `q:3:97` (Al Imran 3:97, part) | `pending_review` | Arabic copied by script from `home_hero.json` (owner text). Not yet checked against a mushaf edition. No translations. No approvals. |
| `hadith.json` | empty | No hadith has been imported. |
| `duas.json` | 5 categories, no duas | |
| `rulings.json` | labels only, no rulings | |
| `common_mistakes.json`, `special_circumstances.json` | empty | |
| Umrah guide | 6 step titles, `draft` | No instructions, rulings or evidence |
| Hajj guides (3 types) | headers only, `draft` | Steps wait for D-05 |

## 4. Candidate narrations (UNVERIFIED — not in the data files)

These are well-known narrations the board will probably want to consider. They are listed **only as research leads**. Their wording, numbers and gradings have **not** been checked and must not be copied into the app from this document. Each one has to be imported from the chosen edition and reviewed like any other record.

| Lead | Collection | What to verify |
|---|---|---|
| Hadith of Jabir describing the Prophet's Hajj (ﷺ) | Sahih Muslim | Exact number in the chosen numbering scheme; which parts are cited for which step |
| Ibn 'Umar's report of the wording of the talbiyah | Sahih al-Bukhari (also in Muslim) | Exact numbers; full wording from the edition |

No other narration is suggested here. The board decides which evidence each step needs.

## 5. Decisions needed from the board

| # | Decision | Blocks |
|---|---|---|
| S-1 | Quran text source: mushaf edition and licensed digital text (and font) | Any Quran record; verification of `q:3:97` |
| S-2 | Edition and numbering scheme for each of the six hadith collections | Any hadith record |
| S-3 | Somali and English translations of the meaning (translator, edition, licence) | Any translation |
| S-4 | Scholarly works for rulings, per school | Any ruling or scholarly difference |
| S-5 | Grading references for narrations outside Bukhari and Muslim | Hadith from the Sunan |
| D-05 | Baseline methodology (A: Shafi'i baseline, or B: evidence-based with differences shown) | Hajj steps; rulings |
| D-06 | Confirm the quorum (2 sharia + 1 language reviewer per language) | Any approval |
| — | Appoint and register the reviewers | Any approval |

## Phase 20 correction (2026-12-09)

This document was written in Phase 06 and was not updated when content
was imported later. The machine-readable registry
(`assets/data/religious_sources.json`) is the current record. It now
lists 15 sources, all with review status `draft`:

| Id | Kind | Notes |
|---|---|---|
| `src_tanzil` | Quran text | quran-uthmani, retrieved via api.alquran.cloud (a mirror of Tanzil, not tanzil.net itself). Tanzil terms: verbatim copy, attribution and a link to tanzil.net, no changes. **Not yet diffed against the official Tanzil file; attribution is not shown in a production build** (see FINAL_AUDIT.md) |
| `src_owner_home_verse` | Owner-provided | Home verse (`q:3:97`), simplified script; RCI-005 |
| `src_hadith_api` | Hadith text | fawazahmed0/hadith-api via jsDelivr, declared "Unlicense". Arabic wording of some narrations is stored in `hadith.json` (see below). Rights in the underlying printed editions are not verified |
| `src_bukhari` … `src_ibn_majah` | Hadith collections | References only; no edition chosen |
| `src_badai`, `src_sharh_kabir`, `src_majmu`, `src_mughni` | Fiqh works | Citations only; nothing quoted |
| `src_draft_translation` | Translation | Drafted by the development assistant (AI); not reviewed |

`hadith.json` still carries the note "No hadith wording is stored until
the board verifies each narration". That note is out of date: the file
now holds Arabic text imported by script from `src_hadith_api`. The note
was not changed in Phase 20 because content files are edited only through
the import tooling and review flow; it is recorded here and in
FINAL_AUDIT.md for the board.
