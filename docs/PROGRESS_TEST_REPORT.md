# Progress and Checklist Test Report (Phase 14)

Date: 2026-12-09. Flutter 3.47.7, Dart 3.13.5, Windows 11.

## Commands actually run

| Command | Result |
|---|---|
| `dart format .` | 167 files, 0 changed |
| `flutter analyze` | No issues found |
| `flutter test` | **496 passed, 0 failed** (444 before Phase 14) |
| `dart run tool/validate_content.dart` | 0 errors, 125 warnings (draft-review warnings, unchanged) |

The final full run above was before two small layout fixes found in the
browser (stat tile label, filter chips). After those fixes, `flutter
analyze` (no issues), the progress/checklist widget tests and the
`test/l10n` suite (43 tests, all passed) were run again.

## New tests (52)

`test/core/progress_tracking_test.dart` (25):

- sessions: a repeated Umrah is a new session and the first is kept;
  unique ids at the same instant; one open session per ritual, starting
  it again resumes at its step; four rituals never overwrite each other
  (after restart); reset deletes only the current session; delete one
  history entry; a finished session reopens; "Not doing" toggles and is
  cleared by marking done; history capped at 50
- learning: viewed / studied stored apart from the guide, restored,
  undone, reset
- storage: Phase 12 schema 1 migrates (ids, status, steps, mode,
  learning) with a one-time backup; newer schema shown but never
  overwritten; invalid / duplicate sessions skipped, extra open session
  kept as history; a store that always fails keeps in-memory state
- calculation on bundled content: needs from condition and rulings;
  Umrah totals, mark / unmark, percent; conditional steps counted only
  when done; optional steps may be left out, required may not (even if
  stored); 100% only when all marked; ids no longer in the guide
  ignored; learning progress; production hides draft guides
- counters: 7/7 marks nothing; finishing keeps counts in history; a new
  Umrah starts at 0; counts made after a finish are kept; resuming never
  clears counters

`test/core/checklist_controller_test.dart` (11): catalog (5 categories,
every item in 3 languages, unique ids, all requested items, official /
Ihram kinds, malformed entries skipped); check / uncheck and restore;
percentage with custom items; add / edit / delete and empty text; long
text cut; hide completed remembered; reset keeps custom items; stored
shape and corrupt data.

`test/features/progress_checklist_screens_test.dart` (16): dashboard
empty state; current session (type, percent, counts, current step,
status, counters, continue resumes); S22b mark / unmark / "Not doing"
(required step has no such button); reset asks and keeps other
rituals; history with date and kept counts, delete asks; Phase 12 data
shown after migration; "Mark as studied" leaves the guide untouched and
appears on S22; Home card with percent and step resumes in one tap, and
is hidden without an active session; checklist: check and save, filter
and hide completed, add / edit / delete custom item, reset asks; Arabic
dark and English light (RTL / LTR, no exceptions); accessibility (tap
target and label guidelines, checkbox semantics).

`screens_overflow_test` now also covers S22b; S21 and S22 were already in
it and are now real screens (3 languages × light/dark × text 1.0–2.0 ×
320×568).

Three Phase 12 tests were updated because Phase 14 deliberately changes
behaviour: switching ritual now pauses and keeps the other guide instead
of deleting it, and `guided.v1` is schema 2.

## Browser check (web build, 375×812)

- Phase 12 `guided.v1` data placed in web storage, then reload: S22
  showed Umrah, paused, 25%, 2 of 8, current step Dawaafka. The
  migration works in the real web storage.
- Checklist S21: ring, notes, Ihram link, filters.
- After the fixes, rebuilt: checklist S21 in Arabic / dark is right to left, chips scroll sideways, no text cut off.
- Two issues seen and fixed: a stat label broken mid-word; a long
  category chip cut off (chips now scroll sideways).

## Not tested

- **Airplane mode / device:** no phone or emulator run. The features
  use only local storage and bundled assets and make no network calls,
  but no on-device airplane-mode test was performed.
- **App update on a device** from the Phase 12 build (migration is
  covered by tests only).
- **Screen readers:** semantics checked in widget tests only.
