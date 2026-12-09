# Bug Register — Phase 19

Scope: the app as of Phase 18 (commit 3cc7365), reviewed in Phase 19.
Severity: CRITICAL (crash, data loss, or unapproved religious content
reaching users), HIGH (broken core journey or a gate that can fail),
MEDIUM (wrong behaviour with a workaround), LOW (cosmetic or edge case).

"Fixed" means the code was changed and retested. The retest column says
how: a regression test that fails on the old code and passes on the new
code, or, where no test was possible, what was done instead.

## Summary

| Status | CRITICAL | HIGH | MEDIUM | LOW | Total |
|---|---|---|---|---|---|
| Fixed and retested | 1 | 5 | 5 | 4 | 15 |
| Open | 0 | 0 | 6 | 8 | 14 |

Open release blockers that are not code bugs (religious approval,
signing) are listed at the end and in TEST_REPORT.md.

## Fixed

### BUG-001 — HIGH — Counter leaves its session at 7/7 or 0
- **Screen:** S19a/S19b Tawaf and Sa'i counters (`/tools/tawaf`, `/tools/sai`)
- **Repro:** Open the Sa'i counter without a step (`/tools/sai`) when one
  Sa'i is in progress at 6. Tap + to reach 7. Or open the Tawaf counter
  with `?ritual=hajj_tamattu` and reach 7; or decrease from 1 to 0.
- **Expected:** The same counter stays on screen and shows 7/7 (or 0/7).
- **Actual:** The screen switched to the chooser or to another step,
  because the counted step was no longer "in progress".
- **Root cause:** The default session was chosen again from the stored
  counts on every rebuild (`CounterSteps.defaultRef`).
- **Fix:** `CounterScreen` is stateful and keeps the chosen default for
  the life of the screen; it is reset only when type, ritual or step
  change (`counter_screen.dart`).
- **Test result:** 3 regression tests (`test/regression/phase19_bugs_test.dart`,
  group BUG-001). All 3 fail on the old code and pass on the new code.
- **Status:** Fixed

### BUG-002 — CRITICAL — Damaged checklist data stops the app at the splash
- **Screen:** Splash / bootstrap; S21 Checklist
- **Repro:** Stored `checklist.v1` whose `custom` field is not a list
  (for example a map, from a damaged or hand-edited file).
- **Expected:** The app starts; the damaged part is ignored; ticks kept.
- **Actual:** `load()` threw a type error during bootstrap; the app never
  left the splash screen.
- **Root cause:** Unchecked cast `json['custom'] as List?`.
- **Fix:** Type check before iterating (`checklist_controller.dart`).
  Nothing is deleted: the stored value is left as it is.
- **Test result:** Regression test BUG-002 fails on old code, passes on new.
- **Status:** Fixed

### BUG-003 — HIGH — Back button disappears after some "go" actions
- **Screen:** Umrah complete, Guided complete, Guided session (Pause,
  Reset), Guide step page, Counter → "Guided mode"
- **Repro:** Finish Umrah, tap "Back to guides". The guide list opens with
  no Back button; Android back leaves the app.
- **Expected:** Back returns to Home, as on every other top-level screen.
- **Actual:** `context.go()` replaced the whole stack with a single
  top-level route outside the tab shell.
- **Root cause:** `go` to a route outside the `StatefulShellRoute`.
- **Fix:** New `goViaHome()` helper (`lib/navigation/home_based_navigation.dart`)
  goes to Home, then pushes the target; used at the 5 call sites.
- **Test result:** 2 regression tests (Umrah complete; Guided pause) fail
  on old code, pass on new.
- **Status:** Fixed

### BUG-004 — HIGH — Approved content could ship without a language approval
- **Screen:** All content screens in a production build
- **Repro:** Mark a guide, step, dua, ruling, mistake, guidance or
  illustration as approved by sharia reviewers only, with no language
  reviewer for one of so/en/ar. Run the production validator.
- **Expected:** The release gate blocks it, because translated text was
  never checked.
- **Actual:** No error; the item would be published in all languages.
- **Root cause:** The validator checked translation records, but not
  localized fields embedded in the item itself.
- **Fix:** New issue code C15 `language_approval_missing`
  (`content_issue.dart`, `content_validator.dart`). Error in every channel
  for an approved item lacking a language approval for any locale; the
  gate (G01) then blocks release.
- **Test result:** 3 tests in `content_validator_test.dart`, group
  "C15 language approval". Fixtures that use approved items now carry a
  test language reviewer (`rev_t`, labelled TEST FIXTURE). No real data is
  affected today because no real item is approved.
- **Status:** Fixed

### BUG-005 — MEDIUM — Custom checklist item hidden when its category is gone
- **Screen:** S21 Checklist
- **Repro:** A custom item stored with a category that no longer exists
  (renamed in a content update).
- **Expected:** The item is still visible and can be ticked or deleted.
- **Actual:** It was stored but shown nowhere.
- **Fix:** Unknown categories are shown under the first category
  (`checklist_screen.dart`). Stored data is not rewritten.
- **Test result:** Regression test BUG-005 fails on old, passes on new.
- **Status:** Fixed

### BUG-006 — MEDIUM — Unknown step id in production showed a dev fallback
- **Screen:** S10 Step detail (`/step/<id>`)
- **Repro:** Production build, open `/step/no_such_step` (old bookmark,
  removed step).
- **Expected:** "Not available" state, no internal id.
- **Actual:** The development fallback page was shown.
- **Fix:** In the production channel an unknown id shows
  `ContentUnavailable` (`step_detail_screen.dart`).
- **Test result:** Regression test BUG-006 fails on old, passes on new.
- **Status:** Fixed

### BUG-007 — MEDIUM — A dua translation with validation errors could show in production
- **Screen:** S17 Dua detail
- **Repro:** A dua translation that the validator flags with an error.
- **Expected:** Hidden in production, as for evidence translations.
- **Actual:** Shown, because the dua screen read the raw translation.
- **Fix:** `ContentRepository.duaTranslation()` filters ids with errors in
  production; the dua screen uses it.
- **Test result:** No dedicated regression test (it would need a dua
  fixture that is approved but has a broken translation; no such case
  exists in real data today). Retest: full suite passes; code path
  compared line by line with `translation()`, which is tested.
- **Status:** Fixed (retest without a dedicated test)

### BUG-008 — MEDIUM — A failed content load stayed failed until restart
- **Screen:** Every screen that uses `ContentBuilder`
- **Repro:** Content loading throws once (for example a read error).
- **Expected:** An error state with Retry; Retry loads again.
- **Actual:** The failed future was cached; the screen stayed blank.
- **Fix:** The cached future is cleared on error (`content_repository.dart`);
  `ContentBuilder` shows `ErrorState` with Retry (`content_builder.dart`).
- **Test result:** No dedicated regression test (bundled assets cannot be
  made to fail in a widget test without changing the loader API). Retest:
  full suite passes; normal loading verified in the web build.
- **Status:** Fixed (retest without a dedicated test)

### BUG-009 — LOW — Settings write could throw on a storage error
- **Screen:** S22 Settings
- **Fix:** Settings now use `safeWrite`, like every other controller
  (`settings_controller.dart`).
- **Test result:** No dedicated test; full suite passes.
- **Status:** Fixed (retest without a dedicated test)

### BUG-010 — LOW — A stored value of the wrong type crashed reading
- **Screen:** Bootstrap (any stored key)
- **Repro:** `settings.v1` stored as a number instead of a string.
- **Fix:** `SharedPreferencesStore.readJson` returns null on a type error
  (`preferences_store.dart`); defaults are used; nothing is deleted.
- **Test result:** Regression test BUG-010 fails on old, passes on new.
- **Status:** Fixed

### BUG-011 — LOW — Over-long sample dua id could throw
- **Screen:** S17 Dua detail (`/dua/<id>`)
- **Fix:** The sample-id pattern accepts at most 6 digits
  (`dua_detail_screen.dart`).
- **Test result:** Regression test BUG-011 fails on old, passes on new.
- **Status:** Fixed

### BUG-012 — LOW — Search history could store half an emoji
- **Screen:** S06 Search
- **Repro:** A query of 79 characters followed by an emoji.
- **Fix:** Truncation never splits a surrogate pair
  (`search_history_controller.dart`).
- **Test result:** Regression test BUG-012 fails on old, passes on new.
- **Status:** Fixed

### BUG-013 — HIGH (latent) — Audio controls of one dua drove another dua's recording
- **Screen:** S17 Dua detail, audio section
- **Repro:** Play dua A, open dua B, press Play on B.
- **Expected:** B's recording plays.
- **Actual (by code reading):** B showed "loading" for ever and Play
  resumed A.
- **Fix:** When the loaded recording belongs to another dua the status is
  idle, and Play/Restart re-open this dua's file first
  (`dua_audio_section.dart`).
- **Test result:** Latent: no recordings are bundled, so the section is
  never shown in the app today. Not tested on a device. Full suite passes.
- **Status:** Fixed (retest without a dedicated test; re-test when
  recordings exist)

### BUG-014 — MEDIUM (latent) — Any settings change reset the player speed
- **Screen:** Audio player / Settings
- **Repro:** Change speed in the player, then change the theme.
- **Expected:** Speed stays.
- **Actual:** Audio preferences were re-applied on every settings change.
- **Fix:** Preferences are applied only when speed, repeat or volume change
  (`bootstrap.dart`).
- **Test result:** Regression test BUG-014 (fake audio engine) fails on
  old, passes on new.
- **Status:** Fixed

### BUG-015 — HIGH — The Home verse was not checked by the release gate
- **Screen:** S04 Home (verse card)
- **Repro:** Run the production validator. The verse is read from
  `home_hero.json`, outside the publication policy.
- **Expected:** The gate reports that the Home verse (Quran record
  `q:3:97`) is not approved.
- **Actual:** Only the owner source record was reported; the verse itself
  could ship unreviewed.
- **Fix:** The validator reports C08 `unapproved_in_production` for
  `home_hero.json` while `q:3:97` is not approved
  (`content_validator.dart`). The Home screen is unchanged (owner
  decision, see RCI-005).
- **Test result:** 3 tests in `content_validator_test.dart`, group
  "Home verse in production". Production errors went from 530 to 531.
- **Status:** Fixed (gate). The verse itself still needs board review.

## Open

| ID | Sev | Area | Finding | Why not fixed in Phase 19 |
|---|---|---|---|---|
| S3 | MEDIUM | Guide reset | Resetting a guide keeps its counter counts, so a new session can start at 7/7 | The reset dialog only promises to clear marked steps; clearing counts silently would delete data the user did not confirm. Needs a product decision |
| A2 | MEDIUM | Audio (latent) | Playback does not pause when the app goes to background or the screen is left | No recordings to test; behaviour choice |
| A4 | MEDIUM | Audio (latent) | Seek slider jitters while dragging; Restart during loading | No recordings to test |
| N5 | MEDIUM | Guides | Hidden (unapproved) steps are skipped and the sequence renumbers | Mitigated: gate G04 blocks any partly approved guide |
| N6 | MEDIUM | Guided mode | A stored step id that no longer exists silently restarts at step 1 | Needs product wording for the message |
| N7 | MEDIUM | Guides | The early and late alternative Sa'i steps are both marked required | Religious content: for scholarly review, not changed |
| S5 | LOW | Storage | In read-only mode (newer stored schema) clear/add report success but are not saved | Rare; needs UI copy |
| C-1 | LOW | Counters | No schema version guard on stored counters (unconfirmed) | Unconfirmed; no failing case |
| A5 | LOW | Audio (iOS) | iOS audio session not configured | No Mac/iOS device |
| A6 | LOW | Audio | Speed label format differs between player and settings | Cosmetic |
| A7 | LOW | l10n | Somali Material system strings (date picker, etc.) fall back to English | Flutter has no Somali Material locale |
| A9 | LOW | Settings | Volume slider writes storage on every frame while dragging | Performance only |
| N10 | LOW | Search | Unapproved translation text is indexed (no text is shown) | No leak observed; index-size only |
| N12 | LOW | Bookmarks | "Topic pending" page has no remove-bookmark action | UX gap |

Notes, not bugs: decrease has no double-tap guard (product choice);
profile builds use the dev channel (N13, by design).

## Release blockers outside the bug list

| ID | Blocker |
|---|---|
| RCI-001 | No qualified reviewer recorded; 498 of 498 reviewed items are not approved (gate G04) |
| G01 | Production validator: 531 errors |
| G06 | 4 open CRITICAL/HIGH religious issues (RELIGIOUS_ISSUES_REGISTER.md) |
| RCI-005 / BUG-015 | Home verse from owner text, simplified script, not reviewed |
| A10 | Release APK is signed with the debug key |
