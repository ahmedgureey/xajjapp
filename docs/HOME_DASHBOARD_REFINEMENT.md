# Home Dashboard Refinement (Phase 07)

Date: 2026-12-10. Branch: `content-language-review`, not committed.

Scope: the Home screen (S04) and the shared tile widget it uses. No route, content ID, religious text or translation of religious content changed. No dependency was added. Everything still works offline.

## 1. Inputs reviewed

* Audit reports in `docs/`: `UI_UX_AUDIT.md` (A1–A4, A8, A9), `ACCESSIBILITY_AUDIT.md`, `FINAL_AUDIT.md`, `TRANSLATION_AUDIT.md`, plus the Phase 03/04 reviews (`SOMALI_LANGUAGE_REVIEW.md`, `ARABIC_CONTENT_REVIEW.md`).
* No file is named `PROJECT_AUDIT.md`. The audits above were used instead.
* Commit 2928d59: at the owner's request the verse header, "Continue" and "Choose a mode" were removed from Home. They were **not** re-added.

## 2. Problems found in the old Home

| # | Problem | Effect for an elderly pilgrim |
|---|---|---|
| P1 | One flat "Quick access" grid of 9 equal tiles mixed tools, modes and resources | No order of importance; the user has to read all nine labels to find one |
| P2 | The "Tools" tile opened a hub with only Tawaf, Sa'i, Checklist and Progress, all four already on Home | A duplicate, and a confusing extra step |
| P3 | No app name on screen | Weak orientation ("where am I?") |
| P4 | 3 × 3 grid of vertical tiles: long Somali words ("Horumarkayga", "diyaargarowga") shrank the whole grid's font | Smaller labels for everyone |
| P5 | Related items were split (Tawaf and Sa'i counters in different rows from the checklist; guided and learning modes next to the checklist) | Hard to build a mental map |

## 3. Design decisions

1. **Hierarchy:** app name → search → the two guides (Hajj, Umrah) → **Tools** → **Guides**. The guide cards stay the largest elements; they are the primary task.
2. **Two labelled sections of four** instead of one grid of nine. Each is a 2 × 2 block of row tiles (icon at the start, label beside it). Row tiles leave much more room for text than vertical tiles.
   * Tools: Checklist (kept first, at the owner's earlier request), Tawaf counter, Sa'i counter, My progress.
   * Guides: Guided mode, Learning mode, Duas & Adhkar, Places to Visit.
3. **Duplicate removed:** the "Tools" tile. The Tools hub screen and the `/tools` route are untouched and still reachable from Search (covered by a test).
4. **No carousel, no hidden items:** all 10 entries are visible; on a 390 × 844 phone the whole Home fits on one screen without scrolling.
5. **Reuse:** the existing `FeatureGrid` and `FeatureTile` got a `compact` mode. `SectionHeader`, `AppSurface`, `AssetSvgIcon` and the design tokens (`AppSpacing`, `AppRadius`, `AppSizes`, palette) are reused. No new colours or fonts.
6. **The column count always divides the item count** (4, 2 or 1 columns), so a section never ends with a lone tile.
7. **One label size across both sections** (`fitLabels`), keeping the Phase 18 rule (audit A4).
8. **Header title uses the theme's `titleLarge` colour.** A green title failed contrast in dark mode (2.58:1, caught by the accessibility test), so it was dropped.

### Not added (by the brief's rules)

* **Tasbeeh counter and Find My Hotel** are not in the app; adding them would be a new feature. Find My Hotel lives inside Places (location screen) and is reached from the Places tile.
* **Hajj timeline:** it already exists inside the Hajj and Umrah overviews, reached through the guide cards. A separate tile would duplicate it.
* **Continue / progress summary:** the owner removed it earlier. My progress shows real stored data only; no fake progress was added.
* **Language and settings in the header:** they are already in the Settings tab of the bottom bar. Adding them to the header would duplicate it.

## 4. Structure: before and after

**Before**
```
Search
[ Hajj ] [ Umrah ]
Quick access
  Checklist     Learning mode   Guided mode
  Places        Duas            Tawaf counter
  Sa'i counter  Progress        Tools  ← duplicate
```

**After**
```
Hajj and Umrah Guide            (app name, heading)
Search
[ Hajj ] [ Umrah ]              (primary)
Tools
  Checklist      Tawaf counter
  Sa'i counter   My progress
Guides
  Guided mode    Learning mode
  Duas & Adhkar  Places to Visit
```

## 5. Screenshots (`docs/screenshots/home/`)

All screenshots are from the release web build (dev content channel). All are at 390 × 844 except where noted.

| File | Shows |
|---|---|
| `before_ar_light.jpg` | Old Home, Arabic, light |
| `after_ar_light.jpg` | New Home, Arabic (RTL), light |
| `after_ar_dark.jpg` | New Home, Arabic (RTL), dark |
| `after_so_light.jpg` | New Home, Somali, light (long words at full size) |
| `after_en_dark.jpg` | New Home, English, dark |
| `after_en_dark_320.jpg` | 320 × 568 small screen: tiles fall back to one full-width column |

## 6. Feature inventory

| Entry | Before | After | Route (unchanged) |
|---|---|---|---|
| Search | Home top | Home top | Search tab |
| Hajj guide | Card | Card | `/guides/hajj` |
| Umrah guide | Card | Card | `/guides/umrah` |
| Checklist | Grid | Tools | `/tools/checklist` |
| Tawaf counter | Grid | Tools | `tawafCounter` |
| Sa'i counter | Grid | Tools | `saiCounter` |
| My progress | Grid | Tools | `/tools/progress` |
| Guided mode | Grid | Guides | `/guided` |
| Learning mode | Grid | Guides | `/guides` |
| Duas & Adhkar | Grid | Guides | `/duas` |
| Places to Visit (with maps and hotel location) | Grid | Guides | `/places` |
| Tools hub | Grid tile | **Removed from Home**; reachable from Search | `/tools` |

All widget keys (`home-hajj`, `home-checklist`, and the rest) are kept, except `home-tools`. New keys: `home-title`, `home-section-tools`, `home-section-guides`.

## 7. Modified files

| File | Change |
|---|---|
| `lib/features/home/presentation/home_screen.dart` | New header, two sections, Tools tile removed |
| `lib/shared/widgets/feature_tile.dart` | Row tile uses `WordSafeText` with a fixed label width; `FeatureGrid` gains `compact` and `fitLabels`. The default grid behaves as before |
| `lib/l10n/app_so.arb`, `app_en.arb`, `app_ar.arb` | One new UI label, `homeSectionGuides`: "Hagayaasha" / "Guides" / "الإرشاد". The Tools heading reuses the existing `screenTools`. `homeQuickTitle` is now unused but kept |
| `lib/l10n/generated/*` | Regenerated by `flutter gen-l10n` |
| `test/features/home_screen_test.dart` | New tests for section order, the 2 × 2 layout, the 48 dp minimum touch size, one label size, and the Tools hub reachable from Search |
| `test/features/phase18_refinement_test.dart` | Label-size test handles two grids |
| `test/features/places_test.dart` | Scrolls to the Places tile before tapping |
| `docs/screenshots/home/*`, this file | New |

## 8. Accessibility improvements

* Labels are larger in practice: row tiles give each label about 105 px instead of about 98 px, and the label no longer competes with a 56 px icon above it. Somali labels now render at full size on a 390 px phone (before, the whole grid shrank).
* Section headings are marked as headers for screen readers (existing `SectionHeader`), and so is the app name. Screen-reader users can jump between Tools and Guides.
* Every tile is at least 48 × 48 dp; row tiles are at least 64 dp tall (`listItemMinHeight`). This is tested.
* Fewer, grouped choices (two groups of four instead of nine) lighten the load of reading every label.
* RTL: the order and the icon side mirror correctly in Arabic (checked in the browser and by test).
* Large text: at 2× text and 320 px the tiles become one full-width column with wrapped labels and no overflow (overflow test).

## 9. Testing results

| Check | Result |
|---|---|
| `dart analyze` | No issues |
| `flutter test` (full suite) | **617 tests, all pass**. This includes `screens_overflow_test` (every screen in so/en/ar, light/dark, 320 × 568, 2× text) and `screens_a11y_test` (Flutter guidelines: contrast, tap targets, labels; light, dark, high contrast) |
| First full run | 3 failures, all fixed: header contrast in dark (2.58:1), and two tests that tapped tiles now below the fold of the 800 × 600 test window |
| Browser (release web build) | Arabic light/dark, Somali light, English dark at 390 × 844; English dark at 320 × 568; tapping Checklist opens the checklist |

## 10. Limitations

* Checked in a web build only, not on a physical Android or iOS device. Large-text behaviour is checked by widget tests, not by changing the system font size in a browser.
* Somali light, English light and Somali dark were not screenshotted separately. They are covered by the overflow and accessibility tests.
* `homeQuickTitle` stays in the ARB files unused. It can be removed in a later clean-up.
* The new Somali heading "Hagayaasha" and Arabic "الإرشاد" are UI labels written by the developer and should get a native-speaker glance.
* Only an Arabic "before" screenshot was captured. The before layout was the same in every language.
