# Illustration Audit (Phase 17)

Date: 2026-12-09 · Content version 0.2.0-dev

> **No illustration is verified or approved.** All 41 are original vector drawings made for this project with AI help (`source.createdBy: editor:ai-draft`), status `draft`, revision 1. They are shown only in the development channel, with the Draft label. Production shows the placeholder. The checks below are automated checks and the editor's reading of the drawing code. They are not expert verification (RCI-013).

## 1. Inventory

| Category | Count |
|---|---|
| Diagrams (tawaf top view, sa'i passages, Jamarat on the 10th and on Tashreeq days, Hajj journey, miqat map) | 6 |
| Umrah steps | 12 |
| Hajj steps | 11 |
| Men | 3 |
| Women | 2 |
| Correct vs incorrect (common mistakes) | 7 |
| **Total** | **41** |

Every one of the 61 steps has exactly one top illustration (`test/content/illustration_content_test.dart`). No step is missing an illustration.

## 2. Checks against the text (Phase 17)

| Item | What the text says | What the drawing does | Result |
|---|---|---|---|
| Tawaf direction | counter-clockwise, Kaaba on the left, start at the Black Stone line | arcs drawn counter-clockwise seen from above; the correct/incorrect panel shows clockwise as incorrect (`generate_illustrations.dart` `kTop`) | consistent |
| Tawaf route | outside the Hijr | the incorrect route runs inside the Hijr along the wall | consistent |
| Tawaf count | seven rounds, each from the Black Stone line back to it | numbered rounds, start and end at the line | consistent |
| Sa'i | seven one-way passages, starting at Safa and ending at Marwah | seven arrows, odd ones Safa→Marwah, even ones back; start dot at Safa, end flag at Marwah | consistent; also agrees with the sa'i counter (`CounterController.passage`) |
| Green markers | men hurry between them | green band on the sa'i diagram and its own drawing | consistent |
| Prayer after tawaf | behind the Station of Ibrahim if easy | worshipper on the Kaaba→Maqam line (fixed in Phase 09) | consistent |
| Jamarat | small, middle, then Aqabah on Tashreeq days; only Aqabah on the 10th | two diagrams in that order | consistent |
| Men's ihram | two unstitched sheets; right shoulder uncovered only in the tawaf of arrival | `ill_ihram_men`, `ill_idtiba_ramal` | consistent |
| Women's hair | shorten a fingertip's length; no shaving | `ill_hair_women`, `ill_cm_hair_women` | consistent |
| Per-circuit duas | none fixed | no drawing assigns a dua to a round | consistent |

| Automated check | Result |
|---|---|
| Every illustration reference points to an existing record and asset | pass (validator C03 broken references, tests) |
| Every asset is bundled and used | pass |
| No text in drawings except single digits | pass |
| Titles, descriptions and legends in so/en/ar | pass |
| Production channel hides unapproved illustrations | pass (`test/features/illustrations_test.dart`) |

## 3. Wrong references

None found. Every `illustrationIds` entry in steps, guidance and mistakes resolves, and each drawing's `stepIds` and `mistakeIds` resolve (validator, 0 errors in the dev channel).

## 4. What the reviewer must do

Check each drawing against the instruction it illustrates, with particular care for the tawaf direction and the Hijr, the sa'i start and end, the green markers, the Jamarat order and the clothing drawings. Record the decision per illustration (section 15 of `docs/SCHOLAR_REVIEW_PACKAGE.md`).
