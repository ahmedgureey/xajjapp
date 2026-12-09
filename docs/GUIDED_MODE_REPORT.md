# Guided Mode Report (Phase 12)

Guided Mode (Habka Gudashada) is for use while performing the rites: one step at a time, offline, with large controls. It reads the same guide files as Learning Mode and adds no religious text of its own.

## 1. Screens

| ID | Route | Content |
|---|---|---|
| S13a | `/guided` | Intro and the note "marking steps does not confirm that your rites are valid" (`guided-marking-note`). Then the open guide card (`guided-active`), the four rituals with their step counts, and a link to Learning Mode. |
| S13b | `/guided/:ritual/review` | The chosen ritual's own step list, read from its guide file and grouped by section (day), as numbered `StepTile` rows. When this ritual's guide is open: a progress header ("Horumarka: X / N (P%)") and a check on marked steps, and a row opens that step in the guide. Otherwise a row opens the step in Learning Mode to read. Fixed "Start guide" button. Draft label when the guide is draft. |
| S13 | `/guided/:ritual` | The guided step (see §2). With no open guide for this ritual, the route shows S13b instead. |
| S13c | `/guided/:ritual/complete` | End of the guide (see §5). |

The `ritual` parameter must be `hajj_tamattu`, `hajj_qiran`, `hajj_ifrad` or `umrah`. Anything else goes to the not-found screen.

## 2. The guided step (S13)

From top to bottom:

1. Top bar: step title, with the ritual name as overline. Actions: step list (`guided-steps`) and menu (`guided-menu`: read in learning mode, pause, exit, reset).
2. "Step N of M" and the overall progress bar ("X of M steps marked as completed").
3. Draft label (dev channel only).
4. Day and place, with the step icon.
5. Condition note: who the step applies to and the exceptions. Always shown, never collapsed.
6. Illustration. It is never mirrored in Arabic, so the counter-clockwise Tawaf direction stays correct.
7. "What to do": short actions from `step.actions`. If a step has none, its first instruction is shown.
8. Counter slot (§6).
9. Important warnings. Always shown, never collapsed.
10. Order and timing note. This is where legitimate variations are stated.
11. Supplications: ritual ones first, then general ones. Arabic text is shown, and tapping the card opens S17. When a dua has a bundled recording in the audio manifest, a 56 dp play / pause button (`guided-dua-audio-<id>`) plays it right on the step. Without a recording no button is shown, so nothing looks playable. The recording stops when the step changes or the screen closes (`GuidedStepAudioScope`). Playing marks nothing.
12. Collapsed sections: "Full explanation" (all instructions) and "Evidence and ruling" (ruling positions and evidence).
13. "Read in learning mode": opens S10 for this step and comes back.

Fixed bottom bar, always within thumb reach:

- **Mark as completed** (`guided-complete`): a 56 dp toggle. It turns green with "Completed"; tapping again undoes it. Semantics give the toggled state and an undo hint.
- **Previous** (disabled on step 1) and **Next**. On the last step Next becomes **Finish guide** (`guided-finish`).

There are no animations, timers or pop-ups. The only dialogs are the confirmations for reset and for changing the ritual.

## 3. Ritual selection and sequences

- There are four separate guide files: `hajj_tamattu` (19 steps), `hajj_qiran` (17), `hajj_ifrad` (17) and `umrah` (8). One guide uses one file, so sequences are never mixed.
- The review screen lists the sequence before anything starts. A test checks, for every ritual, that no step of another ritual appears.
- Legitimate variations in order or timing are not forced into a fixed order. The step list and previous/next allow any order. Each step's own order note, from the content, says when steps may be done in another order or at another time.

## 4. Navigation and session actions

| Action | Where | Effect |
|---|---|---|
| Start | S13b | New guide at step 1, status active. |
| Continue / Resume | S13a card, Home card | Opens S13 at the saved step. A paused guide becomes active. |
| Previous / Next | bottom bar | Moves the position only. |
| Step selection | step list sheet | Jumps to any step. |
| Mark as completed | bottom bar | Toggles the step. Only the pilgrim's tap does this. |
| Pause | menu | Status paused, back to S13a. |
| Exit | menu | Back to Home. The guide is kept as it is. |
| Reset | menu, S13a card | Confirmation, then the guide and its marks are removed. |
| Change type | S13b of another ritual | Confirmation ("Change the ritual?"), then the old guide is replaced. |
| Finish | last step | Status completed, then S13c. |

## 5. End of the guide (S13c)

- States the ritual and how many steps were marked.
- Says plainly that the app records only the steps the pilgrim marked, that it cannot tell whether the Hajj or Umrah is valid or accepted, and that the pilgrim should ask a qualified scholar if unsure.
- Lists the steps not marked. Each one opens in the guide, which becomes active again.
- Links to common mistakes, special circumstances and Home.
- Marking every step does not change this text. There is no "accepted" or "valid" message anywhere.

## 6. Tawaf and Sa'i counters (integration point)

- `GuidedCounterSlot` sits on every step whose icon is `tawaf_counter` or `sai_counter`. `GuidedCounterSlot.routeFor(step)` returns the counter route.
- Until Phase 13, `countersAvailable` is `false` and the slot shows nothing. So there is no non-working button and no counter value in the guide (test: `the guided step shows essentials; detail is collapsed`).
- Phase 13 only needs to set the flag and build the slot's link. The step and the route are already in place.

## 7. Accessibility and practical use

- Bottom-bar buttons are at least 56 dp high. The tap-target and labelled-target guidelines pass on S13 (test).
- Key text uses larger styles (`titleMedium`, line height 1.45).
- The layout is a single column and one-handed: all frequent actions are in the bottom bar.
- 320×568 at 2.0× text in so, en and ar, light and dark: no overflow (test). Arabic is right-to-left, and illustrations are not mirrored.

## 8. Approval and religious accuracy

- Content comes only through `ContentSnapshot`, so production hides unapproved guides. Then S13a shows "This guide is not available in this version yet", and S13b has no Start button (test: `production build: unapproved guides cannot be started`).
- Draft content shows the draft label. Nothing is marked as approved, and no scholarly approval is claimed.
- No Quran, hadith or dua text was written for this phase. Duas show the imported Arabic from Phase 11.

## 9. Tests

`test/features/guided_mode_test.dart` (28 tests) and `test/features/guided_audio_test.dart` (4 tests: no button without a recording, play and pause, stop on step change, error state):

- hub;
- review and start for each of the four rituals;
- review progress, marked-step checks, and row taps with and without an open guide;
- next and previous without marking;
- mark toggle;
- step list;
- essentials and collapsed detail, with no counter UI;
- evidence;
- restore after restart;
- Home continue;
- reset confirmation;
- change-ritual confirmation;
- pause and resume;
- exit;
- end screen with no claim;
- guided ↔ learning switch;
- learning rules;
- invalid route;
- production filtering;
- three locale and theme combinations on a small phone;
- tap targets and labels.

## 10. Design check against the reference

The screens were compared with `docs/design/reference_ui_showcase.png` (the "Hajj and Umrah App UI Showcase"):

| Reference screen | Phase 12 screen | Result |
|---|---|---|
| Dooro Habka | Home modes, S05 and S13a links | Same two-card pattern (already from Phase 05). |
| Noocyada Xajka | S13a ritual cards | Changed to match: Arabic name as subtitle, short meaning, then step count. |
| Tallaabooyinka Xajka (Tamattu') | S13b review, step list sheet | Changed to match: "Horumarka: X / N (P%)" header with bar, numbered "01" rows (`StepTile`), green check on marked steps. |
| Tusaale Tallaabo (Xaj) | S13 guided step | Matches: illustration, "what to do" check list (`InstructionCard`), evidence. The evidence is collapsed so the step stays short. |
| Audio Player | S13 dua play button, S17 full player | The guided step has a compact button; the full player stays on S17. |
| Progress Tracking "Sii wad" | Home continue card | Continue card resumes the guide. |

No colours, fonts or components were added; only existing design-system widgets were used.

## 11. Limits

- No airplane-mode test on a device. The app makes no network calls: all content is bundled, and there are no HTTP clients.
- Not tried on a physical phone outdoors. Readability in sunlight is unverified.
- Counters are hidden until Phase 13.
- A guide covers a whole ritual. There is no "one day only" session.
