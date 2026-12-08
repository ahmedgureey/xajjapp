# Phase 05 — Screens and Navigation: Report

Date: 2026-12-08 · Flutter 3.47.7 / Dart 3.13.5 · Phase 06 has **not** been started.

## 1. Summary

Phase 05 adds every main screen's layout, connected to the existing design system, localisation (Somali, English, Arabic) and theme settings. Navigation has no dead ends: every button opens a real route, and any unknown path or parameter opens the "not found" screen.

The app still has **no religious content**. Wherever steps, evidence, duas, translations or references will appear, the screen shows a clear "Content awaiting review" notice with the red "DRAFT — NOT REVIEWED" label. App features planned for later phases are marked "This section is not ready yet". Sample dua cards are labelled "SAMPLE — NOT APPROVED CONTENT".

Reference design: `docs/design/reference_ui_showcase.png`. The brief named a `.webp` file, but the reference in the repository is a **PNG**. This report uses the PNG.

## 2. Screens built

| ID | Screen | Route | What it contains | Content status |
|---|---|---|---|---|
| S01 | Splash | `/splash` | Logo and app name on brand green. Moves on right after the first frame. Language and theme are read before `runApp`. | — |
| S02 | Choose language | `/onboarding/language` | Three language cards (each in its own script) and **Continue**. Continue saves `onboarded: true` and opens Home. | — |
| S04 | Home | `/` | Verse header (owner text, Amiri, RTL). Big **Xaj** and **Cumro** image cards. **Continue learning** (only when `progress.v1` has completed steps). **Learning mode** and **Guided mode**. Quick access: Duas & Adhkar, Tawaf counter, Sa'i counter, Checklist, Progress, Tools. | verse: owner-approved |
| S05 | Learning mode hub | `/guides` | Umrah, Hajj, men & women, special circumstances, mistakes, evidence (Umrah / Hajj). | — |
| S06 | Umrah guide | `/guides/umrah` | Numbered sections in order: Miqat, Ihram, Talbiyah, Tawaf, Sa'i, shaving or shortening. Then men & women, mistakes, special circumstances, evidence. | titles only; pending notice |
| S07 | Hajj guide | `/guides/hajj` | Tamattu', Qiraan, Ifraad with Arabic names (التمتّع / القِران / الإفراد), overview, more-guidance links. | pending notice |
| S08 | Hajj type | `/guides/hajj/:type` | Arabic name as overline. Overview and Steps sections, both pending. Links. | pending |
| S10 | Step detail | `/step/:id` | Reference layout: "Step 4 of 6", illustration frame, "How to do it", "Evidence", previous / next (these replace the page, so Back returns to the overview). | pending |
| S11b | Evidence list | `/guides/evidence/:ritual` | Evidence placeholder for Umrah or Hajj. | pending |
| S13a | Guided mode | `/guided` | What the mode does; choose Umrah or Hajj. | feature pending |
| S13 | Guided session | `/guided/:sessionId` | "Not ready yet" state. | feature pending |
| S15 | Duas & Adhkar | `/duas` | 5 categories: Talbiyah, Tawaf, Safa & Marwah, Arafah, general adhkar. | pending notice |
| S16 | Dua list | `/duas/c/:category` | 3 sample cards, each labelled SAMPLE. | sample |
| S17 | Dua detail | `/dua/:id` | Arabic text, translation and reference areas (pending). Audio controls shown disabled with a note. Bookmark button disabled ("Bookmarking is coming soon"). | pending |
| S23 / S24 / S25 | Men & women / Special circumstances / Common mistakes | `/guides/audience`, `/guides/special`, `/guides/mistakes` | Section layout (Men and Women; Correct and Wrong way). | pending |
| S26 | Search | `/search` | Input, filter chips (All, Guides, Duas, Tools, Settings), start state, result count, results, no-results state. | see §4 |
| S27b | Bookmarks | `/bookmarks` | Filters (All, Duas, Evidence, Hajj, Umrah) and empty state. | saving: later phase |
| S28 | Settings | `/settings` | Language and theme (Light / Dark / System) work and are saved. Text size and Audio show "Coming soon". About, Privacy. | — |
| S30 | About | `/settings/about` | App name, content version from the bundled manifest, offline note. | — |
| S30d | Privacy | `/settings/privacy` | Four true statements: offline, no account, no tracking or analytics, settings stored only on the device. | — |
| S18–S22 | Tools hub, counters, checklist, progress | `/tools/...` | "Not ready yet" state with working links. | feature pending |

Each screen's `Scaffold` has the key `screen-<ID>`. Tests use this key instead of visible text.

## 3. Navigation

* **Bottom bar:** 4 tabs, Home · Search · Saved · Settings (`StatefulShellRoute.indexedStack`). Each tab keeps its state; tested with a search query that is still there after switching tabs. Tapping the active tab returns to its root.
* **Full-screen pages:** all other screens sit above the shell on the root navigator and have a back chevron. iOS swipe-back works through the platform page transitions.
* **Android back:** a pushed page pops. On the Search, Saved or Settings root, Back goes to Home (`PopScope` in `AppShell`). On Home, Back is not intercepted, so the system closes the app.
* **RTL:** layouts mirror in Arabic. The back chevron mirrors. The image cards and the illustration frame never mirror, so movement directions are not reversed.
* **No broken routes:** unknown Hajj types, evidence rites, dua categories, guided sessions and unknown paths all open `/not-found` (tested).
* **First launch:** `main` starts at `/splash`, which goes to S02 if onboarding is not done, otherwise to Home. Native launch colour is set to `#123D32` on Android (`launch_background.xml`), iOS (`LaunchScreen.storyboard`) and web (`manifest.json`), so there is no white flash.

## 4. Placeholder versus approved content

| Marker | Where | Meaning |
|---|---|---|
| `PendingNotice.content` + "QABYO — LAMA HUBIN" | Umrah, Hajj, steps, evidence, duas, guidance screens | Religious text not yet reviewed; none is shown. |
| `PendingSection` | Overview, steps, how-to, evidence, Arabic text, translation, reference | Muted box: "will be added after scholarly review". |
| "TUSAALE — MA AHA NUXUR LA ANSIXIYAY" | Sample dua cards | Layout sample only. |
| `PendingNotice.feature` | Counters, checklist, progress, guided session, About (sources) | App feature built in a later phase. |
| `ComingSoonBadge` | Text size, Audio settings | Setting arrives in Phase 16. |

Not added: no verse, hadith, dua text, ruling, step instruction or religious illustration. Section names (Miqat, Ihram, Talbiyah, Tawaf, Sa'i, shaving or shortening; the three Hajj types and their Arabic names; dua category names) are titles only, as the brief asked. The only Quranic text is the owner-provided verse on Home (unchanged since Phase 04).

**Search scope (honest limit):** Phase 05 searches the **names of the app's pages** in the current language. Arabic diacritics are ignored. Every result opens a real screen. Searching inside religious content comes with that content (Phase 15). The start screen says so in all three languages.

## 5. Localisation and accessibility

* 76 new ARB keys in so/en/ar (154 keys in total). `screenDuas` is now "Duas & Adhkar". The unused `placeholderNotice` was removed. `build/l10n_untranslated.json` is `{}`. The ARB consistency tests pass, including Arabic dual plurals and the hard-coded-text scan.
* Touch targets: list cards ≥ 56 dp; chips use Material's 48 dp target.
* Semantics: the image cards are buttons with a label and hint. The dua audio controls are marked disabled. The search result count is a live region.
* Grid labels shrink (down to 75 %) instead of breaking inside a word. This fixes "Horumarkay-ga" and "Liiska diyaar-garowga", found in the browser.
* The "Coming soon" badge moved under the title. Before, it overflowed by 126 px at 200 % text in English.

## 6. Tests and checks (all run on this machine)

| Command | Result |
|---|---|
| `dart format .` | 106 files, formatted |
| `flutter analyze` | No issues found |
| `flutter test` | **158 passed**, 0 failed |

New and updated tests:

* `test/features/home_screen_test.dart`: the verse; all 10 Home entries open the right screen and Back returns; Continue learning hidden without progress, shown with progress and opens S08; 3-column grid; Arabic mirroring.
* `test/navigation/navigation_test.dart`: tabs; back chevron; Android back (pushed page → tab root → Home; not intercepted on Home); tab state kept; 5 invalid routes → not found; splash first launch → S02 → Continue → Home with `onboarded` saved; returning user → Home in the saved language and dark theme; splash adds no delay.
* `test/features/phase05_screens_test.dart`: Umrah order; step next / previous / back; first and last step; Hajj types with Arabic names; guidance links; type screen shows no steps; dua flow with sample labels, disabled bookmark and audio; search (start, filter, no results, Arabic without diacritics); bookmarks empty under every filter; settings theme, coming-soon rows, privacy; guided mode; `WordSafeText`.
* `test/l10n/screens_overflow_test.dart`: now 31 routes (10 new; the old `/guided/sample_session` became `/guided/umrah`) × 3 languages × light/dark, at 320×568 with 200 % text, scrolled to the end. No overflow or exception.

**Manual check in a browser** (debug web build, `http://localhost:5174`, 400×860): first launch → language → Home; Home sections; Umrah, step, Hajj, duas, dua detail, search, bookmarks, settings; Arabic + dark. The verse renders with its diacritics. Two layout problems were found and fixed (§5).

Not run in this phase: Android/iOS device builds and a screen-reader pass on a real device.

## 7. Screenshots

`docs/screenshots/phase05/` (browser, debug build, 400×860 logical px):

| File | Screen |
|---|---|
| 01_onboarding_language.jpg | S02 first launch |
| 02_home_top.jpg / 03_home_modes_quick.jpg | S04 Home |
| 04_umrah_guide.jpg | S06 |
| 05_step_detail.jpg | S10 (opened by URL, so no back chevron) |
| 06_hajj_guide.jpg | S07 |
| 07_duas_categories.jpg / 08_dua_detail.jpg | S15 / S17 |
| 09_search_results.jpg | S26 with a query |
| 10_bookmarks_empty.jpg | S27b |
| 11_settings.jpg | S28 (taken before the badge fix; badge shown at the row end) |
| 12_settings_ar_dark.jpg / 13_home_ar_dark.jpg / 14_umrah_ar_dark.jpg | Arabic, dark mode, RTL |

## 8. Files

* New: `features/splash/…/splash_screen.dart`, `features/guided_mode/…/guided_mode_screen.dart`, `features/guides/…/guide_links.dart`, `guidance_screens.dart`, `features/duas/…/dua_list_screen.dart`, `features/settings/…/privacy_screen.dart`, `shared/widgets/app_scroll_page.dart`, `pending_notice.dart`, `asset_svg_icon.dart`, `filter_chips.dart`, `test/features/phase05_screens_test.dart`.
* Rewritten: Home, Umrah, Hajj, Hajj type, step, guides hub, duas (categories, detail), search, bookmarks, settings, about, onboarding language, `placeholder_screen.dart`, `app_router.dart`, `app_routes.dart`, `app_shell.dart`.
* Changed: `settings_controller.dart` (`onboarded`, `completeOnboarding`), `main.dart` (starts at `/splash`), `app_list_card.dart` (`badge`), `feature_tile.dart` (`WordSafeText`), `app_icons.dart`, ARB files, native launch colours, `docs/SCREEN_FLOW.md`, `docs/DESIGN_SYSTEM.md`.
* Offline: no new packages, no network code, no database, backend, auth, analytics or remote URLs. All images and icons are bundled SVGs.

## 9. Open items for the owner

1. The onboarding intro slides from the reference (3 pages) and the optional profile screen (S03) are not built. Phase 05 has language → Home only. Should they come in a later phase?
2. Somali, English and Arabic strings still need checking by the language reviewers.
3. The Home scenes and icons are original placeholder illustrations, not photos. Licensed photos can replace them later.
