# Regression Test Report — Phase 19

## New regression tests

Each test was run against the Phase 18 code (`git stash` of `lib/`) and
against the fixed code. "Old" is the result on the Phase 18 code.

File `test/regression/phase19_bugs_test.dart`:

| # | Bug | Test | Old | New |
|---|---|---|---|---|
| 1 | BUG-001 | Default Sa'i counter, 6 → 7 stays on the counter | FAIL | PASS |
| 2 | BUG-001 | Ritual-only Tawaf counter, 6 → 7 shows the same rite (count starts with 7) | FAIL | PASS |
| 3 | BUG-001 | Default counter, 1 → 0 stays on the counter | FAIL | PASS |
| 4 | BUG-002 | Checklist `custom` of the wrong type is ignored; ticks kept | FAIL | PASS |
| 5 | BUG-010 | Non-string `settings.v1` reads as missing | FAIL | PASS |
| 6 | BUG-003 | Umrah complete → back to guides → Back → Home | FAIL | PASS |
| 7 | BUG-003 | Guided session → Pause → Back → Home | FAIL | PASS |
| 8 | BUG-005 | Custom item with an unknown category stays visible | FAIL | PASS |
| 9 | BUG-006 | Production: unknown step shows "not available" and no id | FAIL | PASS |
| 10 | BUG-011 | Over-long sample dua id does not crash | FAIL | PASS |
| 11 | BUG-012 | Search history never splits an emoji | FAIL | PASS |
| 12 | BUG-014 | Theme change keeps the player speed (fake audio engine) | FAIL | PASS |

Test 2 first passed on the old code too, because its check ("contains 7")
also matched "0 / 7". The check was tightened to "starts with 7" and
then failed on the old code as it should.

File `test/content/content_validator_test.dart`:

| # | Bug | Test | Result |
|---|---|---|---|
| 13 | BUG-004 | Approved without a language approval is an error (C15) | PASS |
| 14 | BUG-004 | One missing locale blocks | PASS |
| 15 | BUG-004 | Drafts are not checked | PASS |
| 16 | BUG-015 | Home verse blocked in production while `q:3:97` is not approved | PASS |
| 17 | BUG-015 | Allowed once the record is approved | PASS |
| 18 | BUG-015 | Not reported in the dev channel | PASS |

Tests 13–18 check validator rules that did not exist before Phase 19, so
they cannot run on the old code.

## Fixtures

All fixtures are synthetic and labelled:
- Stored values in the regression tests use ids such as `c_orphan` and
  text "TEST FIXTURE item".
- The validator fixture reviewer `rev_t` (language, so/en/ar) exists only
  in `test/content/content_fixture.dart`. It is not a real reviewer and
  nothing in `assets/` refers to it.

## Full suite

| Run | Result |
|---|---|
| Phase 18 baseline (commit 3cc7365) | 606 passed |
| Phase 19, after fixes | 624 passed, 0 failed |

`flutter analyze`: no issues. `dart format .`: 191 files, 0 changed.

## Existing tests changed

Eight content tests built "approved" fixtures without a language
approval; under rule C15 they became errors. Those fixtures now use
`approvedLocalized()` (sharia + TEST FIXTURE language approval). No
assertion was weakened.

## Not automated

- BUG-007, BUG-008, BUG-009, BUG-013: see BUG_FIX_REPORT.md.
- Integration tests (`integration_test/app_smoke_test.dart`): BLOCKED —
  no Android device or emulator and no chromedriver on this machine.
