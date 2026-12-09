# Search and Bookmarks Test Report (Phase 15)

Date: 2026-12-09. Flutter 3.47.7, Dart 3.13.5, Windows 11.

## Commands actually run

| Command | Result |
|---|---|
| `dart format .` | 178 files, 0 changed |
| `flutter analyze` | No issues found |
| `flutter test` | **545 passed, 0 failed** (496 before Phase 15) |
| `dart run tool/validate_content.dart` | 0 errors, 125 warnings (draft-review warnings, unchanged) |

## New tests (49)

`test/features/search_engine_test.dart` (18):
- normalization: Latin case, accents, apostrophes, doubled vowels;
  Arabic diacritics, tatweel, alef / yeh / teh marbuta forms; the
  original text is unchanged; base forms (article, Somali endings);
  spelling groups across languages; highlight ranges mapped back to
  Arabic with diacritics
- index (development content): Tawaf / Dawaaf / dawaafka / طواف /
  الطَّوَافُ find the Umrah Tawaf step first; caado / menstruation / حيض /
  xayd reach the same topic; partial words; empty and unknown queries;
  all words must match; exact title ranks first; category filters;
  unique stable keys and all record types (all three Hajj guides and
  Umrah); quoted text never cut; short highlighted previews; draft flag;
  performance (see SEARCH_PERFORMANCE_REPORT.md)
- production: nothing indexed while content is draft

`test/core/bookmarks_controller_test.dart` (11): add / remove / toggle,
newest first, no duplicates; invalid keys refused; stored shape and
restart; Phase 11 migration with one-time backup; newer schema read-only;
damaged entries; remove several and clear; failing store; search
history (order, duplicates, limit, persistence, remove, clear, long
query, damaged data).

`test/features/search_bookmarks_screens_test.dart` (20): debounce;
English and Arabic queries find the Somali step; result type, category,
bold highlight and preview; filters; open a result and return with
query, results and scroll position kept; Guided Mode progress untouched;
recent searches reuse, remove, clear with confirmation; verse matches
named, not cut; save from a result and see it on Saved; step and ruling
buttons share state; S11 evidence and S25b mistake open and save;
missing reference reported with remove-bookmark; Saved filter, search
within, sort, open, remove; clear all asks first; unavailable items
hidden and removable; Phase 11 bookmarks survive the update plus a
language and theme change; Home opens Search; Arabic dark and English
light (RTL / LTR, no exceptions); accessibility (tap target and label
guidelines).

`screens_overflow_test` also covers S11 and S25b (3 languages ×
light/dark × text 1.0–2.0 × 320×568).

## Existing tests changed (deliberate behaviour changes)

- Phase 05 search tests: page-name search with the old filters (guides,
  tools, settings) was replaced by content search; result keys are now
  `type:id`; the debounce is awaited.
- Phase 05 sample dua: the disabled "coming soon" bookmark is gone.
- Phase 05 Saved: filters show only when something is saved.
- Phase 10 topic: the bookmark is now active.
- Phase 11 dua bookmark: storage is schema 2.
- Navigation tab-state test waits for the debounce.

## Browser check (web build, 375×812)

- S26: filters, suggested terms; typing "طواف" listed 71 results with the
  Somali "Dawaafka" first, the match highlighted, draft label shown.
- S27b: Phase 11 bookmark data placed in web storage was migrated to
  schema 2, a backup was written, and the saved dua was shown.

## Not tested

- **Airplane mode / device:** no phone or emulator run. Search and
  bookmarks use only bundled assets and local storage and make no
  network calls, but no on-device airplane-mode test was performed.
- Screen readers (semantics checked in widget tests only).
- Search performance on phones (see SEARCH_PERFORMANCE_REPORT.md).
