# Tawaf Counter Report (Phase 13)

Status: implemented, draft. Nothing here is scholarly approved. The counter
uses only content and illustrations that already exist (Phases 06–09). No
new religious wording was written.

## What it is

S19 (`/tools/tawaf`) counts the seven circuits of one Tawaf for one guide
step. It counts only when the pilgrim taps. It never guesses, never uses
GPS, motion or time, and never says a Tawaf is valid or accepted.

| Requirement | Implementation |
|---|---|
| Large circular progress, "count / 7" | `CounterRing`: 216 dp ring, number always laid out LTR |
| Kaaba with counter-clockwise arrows | Reuses the draft `ill_tawaf_top_view` (`IllustrationView`, forced LTR) |
| Black Stone start/finish | Text lines `counterTawafStartEnd` and `counterTawafDirection`, plus the illustration |
| Large increment button | Gold round button, 128 dp, labelled "Ku dar hal wareeg" |
| Decrement, Undo, Reset | 64 dp round − and Undo; Reset button below |
| Completion indicator | Ring and number turn green, check icon, "Toddobada wareeg waa la tiriyay." |
| Starts at 0/7; explicit taps only | New session = 0; only `CounterController.increment` raises it |
| Clamped 0..7 | `increment` returns `atMaximum` at 7 (button disabled); `decrement` stops at 0 |
| Rapid repeated taps prevented | A second + within 1.5 s (FR-CNT-03) is ignored, and the screen says so (`counterIgnoredTap`) |
| Correction | − and Undo (stack, 20 deep, covers both + and −); the next + after a correction counts at once |
| Reset needs confirmation | `showAppConfirmDialog`; cancel keeps the count |
| Auto-save and restore | Saved to `counters.v1` after every change; restored on start |
| "Increment after each full circuit" | `counterTawafInstruction`, shown above the controls |
| Unsure of the count | Card to the approved guidance topic `sc_doubt_tawaf` |
| No validity claim | `counterNoValidity` note on every counter |
| Optional vibration / sound | Vibration on by default, sound off by default; saved |

## Sessions

Each counted step has its own session, keyed `tawaf:<stepId>`:

- Umrah: `umrah_tawaf`
- Tamattu': `tamattu_umrah_tawaf`, `tamattu_ifadah`, `tamattu_farewell`
- Qiraan: `qiran_qudum`, `qiran_ifadah`, `qiran_farewell`
- Ifraad: same pattern with `ifrad_`

A step is a Tawaf step when its icon is `tawaf_counter` or `farewell`
(`CounterSteps.typeOf`). Sessions never overwrite each other. Opening the
counter with no step picks, in order: the open guide's next counted step;
the latest unfinished session; otherwise the chooser (S19c). The chooser
lists every counted step with its status and a practice option.

When the screen opens on an unfinished session it says so and offers Reset
(with confirmation) to start over.

## Guide and learning integration

- Guided Mode (S13): `GuidedCounterSlot` shows the count of this step's
  session and opens it. At 7/7 the counter shows "Calaamadee inay
  dhammaatay" and a hint that reaching 7 marks nothing. Only that tap
  calls `guide.toggleCompleted`.
- Learning Mode (step detail): counted steps of every ritual open a
  **practice** counter (`?practice=1`). Practice sessions live in memory
  only and never touch real sessions.
- Home: an unfinished count shows first under "Continue". The quick
  tiles open the default session.
- Mode, language and theme changes rebuild the screen; the session
  comes from the controller, so nothing is lost.

## Religious accuracy

- No supplication is attached to circuits. The counter shows no dua.
- Directions come from the existing draft illustration and its draft
  label. RTL does not mirror it.
- Uncertainty goes to the existing draft guidance; the counter takes no
  position on how to resolve it.
- In production (approved content only) no step is visible yet, so the
  chooser offers practice only.

## Not done / limits

- Not run on a phone, so vibration, sound and airplane mode were not
  checked on a device. `HapticFeedback` and `SystemSound` are the
  platform calls; on web they do nothing.
- The illustration and all guidance text are still drafts awaiting review.
