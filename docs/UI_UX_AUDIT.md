# UI/UX Audit — Phase 18

Scope: every screen of the app, checked against the official design reference
`docs/design/reference_ui_showcase.png` (the brief calls it
"Hajj and Umrah App UI Showcase"). This audit records what was found **before**
the Phase 18 refinements. What was changed is in
[UI_UX_REFINEMENT_REPORT.md](UI_UX_REFINEMENT_REPORT.md).

Phase 18 is visual and technical only. It changes no religious text, ruling,
classification, ritual order, reference or review status. The Phase 17 content
review is still pending (see [RELIGIOUS_CONTENT_AUDIT.md](RELIGIOUS_CONTENT_AUDIT.md));
nothing here is religious approval.

## 1. How the audit was done

| Method | Coverage | Tool |
|---|---|---|
| Manual visual review | Onboarding, Home (top, modes, quick access), Tawaf counter entry, Sa'i counter entry, Checklist, Umrah step page, scene artwork | Release web build in the in-app browser, 390×844 logical px, light and dark |
| Automated layout check | **All screens**, so / en / ar, light / dark, 320×568 and tablet, text scale up to 2.0× | `test/l10n/screens_overflow_test.dart`, `test/design_system/showcase_test.dart` |
| Contrast check | Every palette pair in light, dark and both high-contrast palettes | `test/design_system/contrast_test.dart` |
| Code review | Home, shared widgets, step page, guided session, counters, illustration view, theme tokens | Source reading |

Not available: physical Android or iOS devices, Android emulator, iOS
simulator, Flutter DevTools on a device. Screens not opened by hand were checked
only by the automated tests above.

## 2. Findings

Severity: **H** high (wrong or hard to use), **M** medium (visible
inconsistency), **L** low (polish).

| # | Screen / area | Finding | Sev. |
|---|---|---|---|
| A1 | Home, Xaj / Cumro cards | A dark gradient scrim (alpha up to 0.92) covered most of each card. The ritual artwork (Kaaba, Arafat) sat at the bottom, under the darkest part, so it was barely visible. Both cards looked the same dark green; the reference uses a green Xaj card and a gold Cumro card. | H |
| A2 | Home, icons and scenes | SVG icons and scenes appeared one or more frames after the screen (visible pop-in). | M |
| A3 | Home header | The verse `Future` was re-created on every rebuild, so any settings change briefly showed the placeholder (layout shift). | M |
| A4 | Home, quick access grid | Long one-word labels ("Horumarkayga", "diyaargarowga") were shrunk tile by tile, so labels in the same grid had different font sizes. | M |
| A5 | Step page | Warnings were the last section, after evidence and common mistakes, so on long steps essential warnings were far below the fold. | H |
| A6 | Illustration legend, Sa'i passages, Guided session "done" button | White text/icons on the success colour. In dark mode the success colour is light green (#79CC93): white on it is about 1.95:1, below WCAG AA. | H |
| A7 | Illustration markers, counters | Hard-coded font size (12) and spacing (6 / 4) instead of tokens; one `BorderRadius.circular` instead of `AppRadius`. | L |
| A8 | Home header citation | The verse reference used Amiri Bold, the only use of that 404 KB font file. | L |
| A9 | Assets | `assets/images/home/hero_kaaba.svg` was not referenced by code, tests or docs. | L |
| A10 | Release build, guide steps | In the prod channel every step shows "pending" placeholders. This is correct (no item is approved yet, Phase 17 gate G04), not a UI defect. | — |
| A11 | Checklist filter chips | Chips scroll sideways and the last chip is cut at the edge. This is the intended scroll hint; kept. | — |

Checked and found consistent with the reference: bottom navigation, colour
palette and dark palette, card radius (16–20), list cards with round icon
badges, Arabic in Amiri with diacritics at 28–30 px, the evidence card's own
background, Previous / Next buttons on step pages, touch targets of at least
48 px (covered by `test/accessibility`), RTL mirroring.

## 3. Screenshots (before)

* `docs/screenshots/phase18/before_01_home_top.jpg` (A1)
* `docs/screenshots/phase18/before_02_home_quick_access.jpg` (A4)

## 4. Readiness

All findings A1–A9 were addressed in Phase 18; see the refinement report.
