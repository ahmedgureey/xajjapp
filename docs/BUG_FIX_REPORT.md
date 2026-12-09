# Bug Fix Report — Phase 19

All fixes are small and local. No screen was redesigned, no feature was
added or removed, no religious text was written or changed, and no stored
user data is deleted or rewritten by any fix. Full details per bug are in
BUG_REGISTER.md.

## Changed files

| File | Bug | Change |
|---|---|---|
| `lib/features/counters/presentation/counter_screen.dart` | BUG-001, BUG-003 | Stateful screen keeps its default session; "Guided mode" uses `goViaHome` |
| `lib/core/state/checklist_controller.dart` | BUG-002 | Type check on `custom` before iterating |
| `lib/navigation/home_based_navigation.dart` (new) | BUG-003 | `goViaHome()`: go to Home, then push the target |
| `lib/features/guided_mode/presentation/guided_complete_screen.dart` | BUG-003 | `goViaHome` |
| `lib/features/guided_mode/presentation/guided_session_screen.dart` | BUG-003 | Pause and Reset use `goViaHome` |
| `lib/features/guides/presentation/guide_step_page.dart` | BUG-003 | `goViaHome` |
| `lib/features/guides/presentation/umrah_complete_screen.dart` | BUG-003 | `goViaHome` |
| `lib/core/content/content_issue.dart` | BUG-004 | New code C15 `language_approval_missing` |
| `lib/core/content/content_validator.dart` | BUG-004, BUG-015 | C15 rule; Home verse checked in production |
| `lib/features/checklist/presentation/checklist_screen.dart` | BUG-005 | Unknown category shown under the first category |
| `lib/features/guides/presentation/step_detail_screen.dart` | BUG-006 | Production unknown id → `ContentUnavailable` |
| `lib/core/content/content_repository.dart` | BUG-007, BUG-008 | `duaTranslation()`; failed load is not cached |
| `lib/features/duas/presentation/dua_detail_screen.dart` | BUG-007, BUG-011 | Uses `duaTranslation()`; sample id limited to 6 digits |
| `lib/shared/widgets/content_builder.dart` | BUG-008 | Error state with Retry |
| `lib/core/state/settings_controller.dart` | BUG-009 | `safeWrite` |
| `lib/core/storage/preferences_store.dart` | BUG-010 | `readJson` returns null on a type error |
| `lib/core/state/search_history_controller.dart` | BUG-012 | Truncation keeps surrogate pairs whole |
| `lib/features/duas/presentation/dua_audio_section.dart` | BUG-013 | Idle status for another dua's recording; re-open before play |
| `lib/bootstrap.dart` | BUG-014 | Audio preferences applied only when they change |

Test files: `test/regression/phase19_bugs_test.dart` (new, 12 tests),
`test/content/content_validator_test.dart` (+6 tests),
`test/content/content_fixture.dart` (TEST FIXTURE language reviewer
`rev_t` and `approvedLocalized()`).

## Effect on real content

- Development channel: `dart run tool/validate_content.dart` → 0 errors,
  125 warnings (unchanged).
- Production channel: 531 errors (530 before; +1 is the Home verse,
  BUG-015). C15 adds nothing today because no real item is approved.
- Release gate: still BLOCKED by G01, G04 and G06.

## Fixes not covered by a dedicated automated test

| Bug | Why | What was done instead |
|---|---|---|
| BUG-007 | Needs an approved dua with a broken translation; no such data | Code path compared with the tested `translation()`; full suite |
| BUG-008 | Bundled assets cannot be made to fail without changing the loader API | Normal load verified in the web build; full suite |
| BUG-009 | Storage error cannot be injected into SharedPreferences in tests | Same `safeWrite` helper as other controllers, which is tested |
| BUG-013 | No recordings bundled; the audio section never appears | Code review; must be re-tested on a device once recordings exist |

## Not fixed (see BUG_REGISTER.md, "Open")

Six MEDIUM and eight LOW items were left open because they need a product
or scholarly decision, real audio files, a Mac, or are cosmetic. None of
them is CRITICAL or HIGH.
