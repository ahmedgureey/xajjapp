# Learning Mode Report (Phase 12)

Learning Mode (Habka Barashada) is for studying the rites before or between them. It reuses the guide screens built in Phases 05–11. Phase 12 adds the mode's own rules: free reading, no completion, and "Continue reading". No religious content was added, changed or removed.

## 1. Where Learning Mode lives

| Screen | Route | Role in Learning Mode |
|---|---|---|
| S05 Guides hub | `/guides` | Entry. Lists Umrah, Hajj, men and women, Ihram prohibitions, fidya, special circumstances, mistakes and evidence. New: "Continue reading" card (`guides-continue`) and a link to Guided Mode (`guides-to-guided`). |
| S06 / S07 / S08 | `/guides/umrah`, `/guides/hajj`, `/guides/hajj/:type` | Guide overviews (Phases 06–07). |
| S10 Step detail | `/step/:id` | Full step: explanation, actions, illustration, duas with audio, classification, evidence, order and timing, mistakes, warnings, previous and next. |
| S15–S18, S23–S27 | duas, guidance, prohibitions, fidya, special circumstances | Related content (Phases 08–11). |

Home (S04) keeps the "Learning mode" entry (`home-mode-learning`). It also shows "Continue reading" (`home-continue-learning`) once a step has been read.

## 2. What Learning Mode covers

Every item the brief lists is already on S10 or one tap away. All of it comes from the same content files that Guided Mode uses.

| Brief item | Where |
|---|---|
| Explanations, step-by-step instructions | S10 "How to do it", "What to do" |
| Illustrations, diagrams | S10 illustration and grid, S12 viewer |
| Quran and Hadith evidence | S10 evidence section, S11 |
| Classifications (rukn, wajib, sunnah …) | S10 classification (`step-ruling`) |
| Arabic duas, translations, offline audio | S10 duas, then S17 with player (Phase 11) |
| Common mistakes | S10 mistakes, S27 |
| Men's and women's guidance | S23, S23m, S23w |
| Special circumstances | S25 |
| Scholarly differences | ruling positions on S10, fiqh notes |
| Related content | S17 related steps, topic pages |

## 3. Rules added in Phase 12

- **Free navigation.** Previous and next work in any order. Any step opens straight from the guides, search, duas or bookmarks.
- **No completion marking.** Learning screens have no "Mark as completed" control. Every guide step page shows the note `learning-no-completion`: reading a step does not mark it as completed.
- **"Continue reading".** `GuideSessionController.recordLearning` stores the last step read under `guided.v1 → learning`. It is recorded after the frame is drawn, never during a build. Previous and next update it too.
- **Kept apart from completion.** Reading never touches `guide.completed` or `progress.v1`. Tests: `learning mode: free reading, no completion, continue card`, `learning position is kept apart from the guide`.
- **Way back to the guide.** When a guide of the same ritual is open, the step page shows "Continue in guided mode" (`step-to-guided`). It returns to the guide at the guide's own step. Reading other steps does not move the guide.
- The existing "Finish Umrah" screen (S06c, Phase 06) is unchanged. It makes no validity claim and records nothing.

## 4. Content source and approval

- The data is the same as in Guided Mode: `ContentSnapshot.stepsOf(ritual)`, `step(id)`, `dua`, `rulingForStep`, `evidenceForStep` and `illustrationsForStep`. Nothing is copied or rewritten.
- Approval filtering is unchanged. In the production channel, unapproved guides and steps are hidden, and S10 falls back to its pending layout.
- In the dev channel, draft content carries the draft label (`DraftContentNotice`, `ReviewStatusLabel`). Nothing is marked as approved.

## 5. Tests

- `test/features/guided_mode_test.dart`: Learning Mode reading, continue card, hub link to Guided Mode, and the mode switch with Guided Mode.
- `test/core/guide_session_controller_test.dart`: learning position storage.
- Existing Learning Mode tests still pass: umrah_guide, hajj_guides, guidance_screens, dua library and illustrations.

## 6. Limits

- "Continue reading" remembers one position, the last step read, not one per ritual.
- Only step pages are remembered. Topic pages and dua pages are not.
- The content is still draft and has had no scholarly review.
