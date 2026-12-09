# Data Integrity Report — Phase 19

Local storage is `shared_preferences` behind `PreferencesStore`. Keys are
versioned (`settings.v1`, `bookmarks.v1`, `guide.v1`, `counters.v1`,
`checklist.v1`, `search_history.v1`). No database, no backend.

## Rules checked

| # | Rule | Result |
|---|---|---|
| 1 | Damaged or wrong-typed stored data never stops the app | FIXED — BUG-002 (checklist `custom`) and BUG-010 (wrong JSON type) used to crash at startup; both now fall back without deleting anything. Regression tests added |
| 2 | Errors are never "fixed" by deleting user data | PASS — no fix deletes or rewrites stored data; damaged parts are ignored and left in place |
| 3 | Writes cannot throw into the UI | FIXED — Settings now use `safeWrite` (BUG-009), like every other controller |
| 4 | "Restore defaults" keeps progress, bookmarks, counters, checklist | PASS — `test/core/settings_v2_test.dart` ("restore defaults keeps language and touches no other data") and `settings_screen_test.dart` ("asks first; cancel keeps the data"); both pass in the Phase 19 run |
| 5 | Every reset or delete asks for confirmation | PASS — guide reset, counter reset, checklist clear, history clear |
| 6 | Counter bounds 0–7, undo, double-tap guard | PASS — unit and widget tests; also checked by hand in the web build |
| 7 | Sa'i: 7th passage ends at Marwah; 7/7 never auto-completes the step | PASS — tests and web build ("Toddobada socod waa la tiriyay. Waxaad ku dhammaatay Marwa."; + disabled; step not marked done) |
| 8 | Hajj types and Umrah keep separate progress | PASS — tests |
| 9 | Practice counters do not change real progress | PASS — tests |
| 10 | Counter screen stays on its session at 7/7 and 0 | FIXED — BUG-001 |
| 11 | Custom checklist items are never lost from view | FIXED — BUG-005 |
| 12 | Newer stored schema is not overwritten | PASS with a gap — read-only mode protects the data, but clear/add report success without saving (S5, LOW, open) |
| 13 | Data survives an app restart | PASS — web build reload kept language, theme and counts |
| 14 | Search history stores valid text | FIXED — BUG-012 |

## Open items

- **S3 (MEDIUM):** resetting a guide keeps its counter counts, so a new
  session may begin at 7/7. Not changed, because clearing the counts
  silently would delete data the user did not confirm. Needs a product
  decision (for example, a second checkbox in the reset dialog).
- **S5 (LOW):** read-only mode messages (above).
- **C-1 (LOW, unconfirmed):** stored counters have no schema version
  guard.

## Not performed

- Upgrade from an older installed build on a real device (no device).
- Storage full / write failure on a device (cannot be injected into
  `shared_preferences` in tests).
