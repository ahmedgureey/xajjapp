# Hagaha Xajka iyo Cumrada — Hajj Verification Report

| | |
|---|---|
| Document | HAJJ_VERIFICATION_REPORT.md |
| Phase | 07 |
| Date | 2026-12-08 |

**No Hajj content has received scholarly approval.** No reviewer is registered. Every record listed here is `draft`, has no approvals, and is hidden in production. Automated validation is not scholarly verification.

## 1. What was written and by whom

The drafts in `hajj_*.json` were written by the development assistant (an AI) at the owner's request, as text **for the board to review**. They are not sources. They contain no Quran or hadith text, no dua wording and no rulings. Each record's history says: "Draft practical text written for board review (Phase 07). Not reviewed."

## 2. Religious sources

| Item | State |
|---|---|
| Sources registered | The 8 entries from Phase 06 (Quran, six hadith collections, owner verse), all `draft` |
| Sources used for Hajj steps | **None yet.** No step cites evidence. |
| Leads for the board | The hadith of Jabir on the Prophet's Hajj (ﷺ) in Sahih Muslim, and the narrations on the order of the rites on the 10th, are the natural primary sources for this guide. Wording, numbers and grading must be imported from the chosen editions and verified (RELIGIOUS_SOURCES.md §4). Nothing was copied into the app. |
| Scholarly works for rulings | Not chosen (S-4) |

## 3. Unapproved content (all of it)

| File | Records | Status |
|---|---|---|
| `hajj_tamattu.json` | guide (meaning, intention, 4 comparison texts, 11 sections) + 19 steps | draft |
| `hajj_qiran.json` | guide + 17 steps | draft |
| `hajj_ifrad.json` | guide + 17 steps | draft |
| Comparison rows tawaf, sa'i, hady (×3) | `null` = ruling pending | not written |
| Step rulings (53) | `rulingId: null` | not written |
| Step evidence (53) | `evidenceIds: []` | not written |
| Step duas (53) | `duaIds: []` | not written |
| Common mistakes | none | not written |

What reviewers must check in the drafts:

1. **Sequence:** the order and grouping of steps for each type, and the conditional steps (Sa'i now or later for Qiraan/Ifraad; the 13th).
2. **Practical wording:** each instruction, checklist item and warning, in Somali, English and Arabic (language reviewers per language).
3. **Implicit rulings:** some drafts touch on rulings and must be confirmed or rewritten:
   - "Do not pass the miqat without ihram."
   - "Keep the Kaaba on your left; seven rounds; start at the Black Stone corner."
   - "Start Sa'i at Safa, finish at Marwah; seven laps."
   - The Tamattu' pilgrim's separate Sa'i for Hajj.
   - "Stop the talbiyah when stoning begins" — **not** included; listed here in case the board wants it.
   - Stoning the three Jamarat "after midday", in the order small, middle, Aqabah, seven pebbles each.
   - Leaving Mina on the 12th before sunset.
   - Women cutting "a small amount" of hair.
   - The Farewell Tawaf as the last act, with the note that menstruating women have a specific ruling.
4. **Notes on flexibility:** the four notes in HAJJ_CONTENT_REPORT.md §4 state that scholars discuss or allow variation. The board must confirm and add the evidence.

## 4. Unresolved scholarly differences (recorded, not decided)

| Topic | State in the app |
|---|---|
| Number of Sa'i for Qiraan | Note: "scholars differ"; no position shown |
| Order of the rites on the 10th | Note: "order may vary"; details pending |
| Leaving Muzdalifah early (the weak) | Note: "discussed by scholars" |
| Stoning times; delegating stoning | Note: "discussed by scholars" |
| Classification of every step per school (rukn / wajib / sunnah) | Ruling section shows "pending" |
| Hady requirement (Tamattu', Qiraan) and sacrifice for Ifraad | Comparison row and Ifraad step show "pending" |
| Status of the Tawaf of Arrival and Farewell Tawaf | Not stated |
| Baseline methodology (D-05) | Open |

## 5. Blockers before any Hajj content can be published

1. Appoint and register reviewers (≥ 2 sharia, 1 language reviewer each for Somali and English, and one for Arabic UI text); confirm D-06.
2. Decide the methodology (D-05), because rulings and differences depend on it.
3. Confirm sources S-1 … S-5 (RELIGIOUS_SOURCES.md).
4. Write and review the rulings, evidence, duas and common mistakes for each step.
5. Review the drafts in §3, then approve each record (quorum, current revision).
6. Educational illustrations (Phase 09). The placeholders are already kept left-to-right in Arabic so ritual directions are not mirrored.
