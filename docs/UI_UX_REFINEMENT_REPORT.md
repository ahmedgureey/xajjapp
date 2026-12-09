# UI/UX Refinement Report — Phase 18

Principle from the brief: refine, do not redesign. No feature, screen, route,
religious text, classification, ritual order, illustration file, audio file or
offline behaviour was removed or rebuilt. Findings refer to
[UI_UX_AUDIT.md](UI_UX_AUDIT.md).

## 1. Changes

| Finding | Change | Files |
|---|---|---|
| A1 | Xaj / Cumro cards rebuilt as **artwork on top, solid label band below**. Xaj band: `primary` / `onPrimary` (green). Cumro band: `goldContainer` / `onGoldContainer` (gold), as in the reference. No gradient over the artwork; the scene is aligned to the bottom so the Kaaba and the Arafat scene stay in view. The scene SVG files are unchanged, and the Umrah scene is still never mirrored in RTL (Tawaf direction). | `lib/features/home/presentation/home_screen.dart` |
| A2 | Home icons and both scenes are decoded into the flutter_svg cache right after the splash frame (`AssetSvgIcon.precacheHome`). The bundled content also starts loading at that moment, so the first guide or search opens without a loading frame. No delay was added: both run after the first frame and are not awaited. | `lib/shared/widgets/asset_svg_icon.dart`, `lib/features/splash/presentation/splash_screen.dart` |
| A3 | The header keeps one `Future` and its last value (`initialData`), so rebuilds no longer flash the placeholder. | `home_screen.dart` |
| A4 | `FeatureGrid` computes one label scale (the smallest any label needs) and gives it to every tile. `WordSafeText.fitFactor` is shared. | `lib/shared/widgets/feature_tile.dart` |
| A5 | Step warnings moved to directly after "How to do it", before illustrations, duas, ruling, evidence and mistakes. The warning text itself is unchanged. | `lib/features/guides/presentation/guide_step_page.dart` |
| A6 | New palette roles `onSuccess` / `onError` (white in light mode, the dark background in dark mode). Used by the illustration legend, Sa'i passages and the guided "done" button. | `lib/core/theme/app_palette.dart`, `illustration_view.dart`, `counter_parts.dart`, `guided_session_screen.dart` |
| A7 | Marker text uses `labelSmall`; spacing uses `AppSpacing.xxs`; radius uses `AppRadius.lgAll`. | same files |
| A8 | The citation uses the UI font (`titleMedium`, bold); Amiri Bold removed. The Quran text stays in Amiri Regular. | `home_screen.dart`, `pubspec.yaml` |
| A9 | `hero_kaaba.svg` removed. | assets |

## 2. Screenshots (after, release web build, 390×844)

* `docs/screenshots/phase18/after_01_home_top.jpg`: green Xaj and gold Cumro cards, artwork visible
* `docs/screenshots/phase18/after_02_home_quick_access.jpg`: one label size in the grid
* `docs/screenshots/phase18/after_03_home_dark.jpg`: dark mode
* `docs/screenshots/phase18/after_04_step_release_pending.jpg`: prod-channel step page (pending placeholders, as expected)

Compare with `before_01_home_top.jpg` and `before_02_home_quick_access.jpg`.

## 3. Religious content presentation

* Arabic stays large with diacritics: Quran and duas in Amiri at 28–30 px, line height 1.9 (unchanged).
* Evidence keeps its own card and background (`evidenceBackground`), separate from instructions (unchanged).
* Previous / Next stay on every step (unchanged; covered by `phase05_screens_test`).
* Warnings are now higher on the page (A5).
* Illustrations: no illustration file was edited. Only the crop of the two Home scenes changed (shown larger, no veil). The religious meaning is unchanged, so no new illustration review is needed; the existing Phase 17 review items still apply.

## 4. Accessibility

* Contrast: the new pairs `onSuccess` on `success` (≥ 4.5:1) and `onError` on `error` (≥ 3:1) are tested in all four palettes (`contrast_test.dart`, `phase18_refinement_test.dart`). Card bands use pairs that were already tested.
* Touch targets: the cards are whole-surface buttons, well above 48 px; `test/accessibility` still passes.
* Large text: all screens fit at 2.0× in so / en / ar, light and dark, from 320×568 up (`screens_overflow_test`).
* Not by colour alone: the cards carry text labels; the legend keeps its tick and cross icons.
* Semantics: each card stays one button with label and hint.
* Reduced motion: no animation was added.

## 5. Design compliance

| Reference element | Status |
|---|---|
| Green Xaj card, gold Cumro card with ritual art | Done (A1) |
| Calm surfaces, few gradients and shadows | The heavy scrim, the main gradient on Home, was removed. Shadows unchanged (light mode only). |
| Consistent tokens | Hard-coded values found in the audit replaced (A7) |
| Arabic typography | Unchanged, compliant |

## 6. Test results

`dart format .`: 0 files changed. `flutter analyze`: no issues. `flutter test`: **606 tests, all passed**. New: `test/features/phase18_refinement_test.dart` (5 tests: no gradient and correct band colour on both cards; one label size; no header flash; warnings before evidence; on-success/on-error contrast).

## 7. Remaining issues

* The Hajj scene is cropped to its lower part on narrow phones. The tents and the top of the mountain show, but the full scene does not. A designer should confirm the crop on real devices.
* Screens other than those in the audit's §1 were checked by automated tests only, not by eye.
* No physical-device check (Android or iOS).

## 8. Readiness for Phase 19

Ready for Phase 19 (Testing and Bug Fixing) once approved. Phase 19 has not been started.
