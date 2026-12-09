# Counter Test Report (Phase 13)

Date: 2026-12-09. Flutter 3.47.7, Dart 3.13.5, Windows 11.

## Commands actually run

| Command | Result |
|---|---|
| `dart format .` | 159 files, 0 changed |
| `flutter analyze` | No issues found |
| `flutter test` | **444 passed, 0 failed** (402 before Phase 13) |
| `dart run tool/validate_content.dart` | 0 errors, 125 warnings (draft-review warnings, unchanged by this phase) |

## New tests

`test/core/counter_controller_test.dart` (19 tests):

- a new session starts at 0; + counts 1..7 and stops at 7; − stops at 0
- a second + within 1.5 s is ignored; the debounce is per session
- undo covers + and −, step by step; after a correction + counts at once
- reset to 0; every change saved and restored after restart (undo too)
- independent sessions: no overwriting; storage keys per step
- practice sessions never saved; `unfinished` lists only started, unfinished
- stored session shape; feedback defaults (vibration on, sound off) saved
- corrupt or out-of-range stored data ignored
- Sa'i: direction of all 7 passages; position after 0..7; a round trip is
  2 passages; position follows undo and −

`test/features/counter_screens_test.dart` (23 tests):

- Tawaf: 0/7 → 7/7 by taps only, completion, + disabled at 7
- rapid second tap ignored and explained
- − and Undo correct; 0 is the floor
- Reset asks first; cancel keeps the count
- saved count restored with the resume note
- unsure link opens the guidance topic (S24b)
- no-validity note; vibration/sound switches and their storage
- Sa'i: position, next passage, arrow and current chip for every count
  0..7; ends at Marwah; Undo restores the direction
- sessions: each step keeps its own count; practice not saved; a step of
  the wrong type is refused; chooser when nothing is known; unfinished
  session opens directly; an open guide picks its next counted step and
  the Tawaf/Sa'i tab keeps the ritual; Home "continue" card
- guided: step → its counter → 7/7 marks nothing → explicit mark →
  back to the guide shows "complete"
- learning: a step opens practice; no real session created
- production channel: no unapproved step can be counted; practice only
- ar/dark, en/light, so/dark at 320×568 with text 2.0×: no overflow;
  Safa stays left (not mirrored); number LTR; instruction RTL in Arabic
- accessibility: Android tap-target and labelled-tap-target guidelines;
  + is 128 dp with label "Ku dar hal wareeg"

`screens_overflow_test` now also covers practice and step counter routes
in all locales, themes and text scales. Four older tests were updated
because the counters are no longer placeholders.

A bug found by these tests and fixed: the Sa'i track and passage chips
overflowed at text scale 2.0 on a 320 dp screen.

## Browser check (web build, 375×812)

Done in the in-app browser at `localhost:8090`:

- Sa'i counter at `umrah_sai`: three taps → 3/7, "you are at Marwah",
  passage 4 Marwah → Safa; a quick fourth tap was ignored with the message.
- Reload in Arabic, dark theme: count still 3/7, resume note shown, Safa
  still on the left, arrow towards Safa.

## Not tested

- **Airplane mode / device:** not run on a phone or emulator. The counter
  makes no network calls (it uses only `shared_preferences` and bundled
  assets), but no on-device airplane-mode run was performed.
- **Vibration and sound:** the platform calls are made only when the
  switches are on; whether a device actually vibrates or clicks was not
  checked.
- **Screen readers:** semantics labels are tested in widget tests; no
  TalkBack/VoiceOver session was done.
