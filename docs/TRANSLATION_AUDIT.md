# Translation Audit (Phase 17)

Date: 2026-12-09 · Content version 0.2.0-dev

> **No translation is approved.** Each language needs its own language approval (ContentPolicy: one language reviewer per locale). There are no reviewers recorded, so there are no language approvals.

## 1. What has a translation

| Content | Somali | English | Arabic | Source | Status |
|---|---|---|---|---|---|
| Quran (21) | **missing** | **missing** | original (Tanzil) | — | RCI-007 |
| Hadith (71) | **missing** | **missing** | original for 47; none for 24 | — | RCI-007 |
| Hadith explanations (71) | yes | yes | yes | editor draft | draft |
| Duas (21) and adhkar (5) | 26 | 26 | original | `src_draft_translation` | 52 translation items, draft, RCI-016 |
| Steps (61), rulings (58), guidance (54), mistakes (24) | yes | yes | yes | written in three languages by the editor | draft |
| Illustration titles, descriptions, legends (41) | yes | yes | yes | editor | draft |

"Missing" means the screen shows the editor's explanation and the reference instead of a translation. The explanation is labelled as an explanation, not as a translation.

## 2. Checks done

| Check | How | Result |
|---|---|---|
| Every dua and adhkar has so and en | validator C04 | Pass (26/26) |
| Each dua translation read against the Arabic | editor reading, Phase 17 | No meaning error found. Two Somali phrasings flagged for a native reviewer (RCI-016). |
| Quran and hadith translations exist | validator C04 | 92 warnings (21 Quran, 71 hadith) |
| Translation has its own review block and status | validator C05/C07 | Pass |
| No translation marked approved without a language approval | validator C08 (prod) | Pass: none is approved |
| UI strings (app_so.arb, app_en.arb, app_ar.arb) | gen-l10n + `test/l10n` | Every key exists in all three; overflow test passes in so/en/ar at 2.0× text |
| Somali and English agree in meaning across steps | sampled (Umrah tawaf, ihram, Arafah, Muzdalifah, farewell) | Agree. Not a full review. |

## 3. Consistency of terms

A search of the four guides for common Somali spellings found these counts:

| Concept | Spellings found | Note |
|---|---|---|
| Ihram | *ixraam* and its inflections (about 70) | consistent |
| Tawaf | *dawaaf* and its inflections (64) | consistent |
| Arafah | *Carafo* (18) | consistent |
| Sa'i | *sacyiga* / *sacyi* (21) and *saciga* / *saci* (8) | **two spellings** |
| Jamarat | *Jamarat* (33) and *Jamaraadka* (12) | **two forms** (Arabic plural kept vs Somali form) |
| Muzdalifah | *Muzdalifah* (45) | Arabic transliteration kept |

The two spellings for sa'i and the two forms for Jamarat are not errors of meaning, but a Somali language reviewer should choose one form for each and approve a terminology list (part of RCI-016). No wording was changed in Phase 17.

## 4. What the reviewers must do

1. Choose approved Quran and hadith translations in Somali and English; import them by script with licence and source (RCI-007).
2. A Somali reviewer and an English reviewer each review all translations and enter language approvals (RCI-016).
3. Arabic text written by the editor (step instructions, notes) also needs an Arabic language check.
