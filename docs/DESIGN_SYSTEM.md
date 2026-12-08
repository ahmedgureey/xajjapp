# Hagaha Xajka iyo Cumrada — Design System

Phase 03 deliverable. This document describes the visual language and the reusable UI layer. Everything here is in code under `lib/core/theme/` (tokens) and `lib/shared/widgets/` (components). No widget may hard-code a colour, font size, spacing or radius. Import `package:xajjapp/core/theme/design_tokens.dart` and use the tokens.

Status: **approved by the project owner on 2026-12-08**, including all deviations D1–D10 in §10.

---

## 1. Reference design

| Item | Value |
|---|---|
| Source file | `C:\Users\hp\Downloads\Hajj and Umrah App UI Showcase.png` |
| Copy in repo | `docs/design/reference_ui_showcase.png` |
| Note | The brief named `Hajj and Umrah App UI Showcase.webp`. No `.webp` was found. A `.png` with the same name was found and used. |
| Content | 24 phone screens in light mode plus dark-mode samples: splash, onboarding, language, dashboard, learning cards, Hajj types, step list, step detail, correct/wrong, map, miqat list, Tawaf/Sa'i counter, duas, audio player, checklist, progress, bookmarks, search, settings, dark mode. |

Colours were sampled from the image by pixel. Fonts in the image cannot be identified exactly (see §10).

**The reference is a visual guide only.** The Arabic text on its evidence card ("Daliilka") does not read as correct Arabic and was **not** copied. Its illustrations, arrows and directions are unverified. No religious content was taken from it.

---

## 2. Colour

Raw colours live in `AppColors` (`app_colors.dart`). Widgets never use `AppColors` directly; they read the role colours of `AppPalette` through `context.palette`. `AppPalette` is a `ThemeExtension` with one constant for light and one for dark.

### 2.1 Raw palette

| Token | HEX | Use |
|---|---|---|
| green800 | `#0C2B23` | pressed primary, text on green tint |
| green700 | `#123D32` | **brand primary** (owner palette, 2026-12-08) |
| green600 | `#24634F` | secondary; dark-mode primary (owner palette) |
| green300 | `#8CCFA6` | dark-mode green text |
| scrim | `#0B231D` | dark gradient under labels on Home image cards and the splash |
| green50 | `#E6EFEA` | green tint |
| gold700 | `#8A6420` | gold text on light |
| gold600 | `#C5A46D` | **brand gold / accent** (owner palette) |
| gold300 | `#C5A46D` | dark-mode gold, dark nav selected (same accent) |
| gold200 | `#E7CB95` | dark-mode Cumro tile (sampled) |
| gold100 | `#F3EAD3` | Cumro tile light (sampled `#F4ECD8`) |
| cream50 | `#F7F5EF` | light background (owner palette) |
| white | `#FFFFFF` | light surface / cards (owner palette) |
| cream100 | `#EFEADF` | muted surface, search field |
| sand200 | `#E5DDCC` | border |
| sand300 | `#C9BEA7` | strong border |
| ink900 | `#202B27` | primary text light (owner palette) |
| ink600 | `#545E58` | secondary text light |
| grey600 | `#5F6963` | neutral button (reset) |
| grey400 | `#8E9A93` | decorative only |
| night950 | `#0E1713` | dark background |
| night900 | `#17221D` | dark surface |
| night800 | `#213029` | dark muted surface |
| night700 | `#30413A` | dark border, dark neutral button |
| night600 | `#465A51` | dark strong border |
| mist50 | `#F1EEE6` | primary text dark |
| mist300 | `#B8C1BB` | secondary text dark |
| success700 | `#276E3E` | success / "correct" light |
| success300 | `#79CC93` | success dark |
| successTintLight / Dark | `#E8F3E9` / `#1C3325` | correct-card background |
| error700 | `#B0302B` | error / "wrong" light |
| error300 | `#F0928A` | error dark |
| errorTintLight / Dark | `#FBECEA` / `#3A1F1C` | wrong-card background |
| parchmentLight / Dark | `#FCF5E6` / `#2A2417` | evidence card (sampled `#FDF5E6`) |
| parchmentBorderLight / Dark | `#EEDDB9` / `#4D4127` | evidence card border |
| badgeLight / Dark | `#EFE5CF` / `#2C3A33` | step number badge |
| onBadgeLight / Dark | `#5A4720` / `#E6D5A8` | step number text |

### 2.2 Role mapping

| Role | Light | Dark |
|---|---|---|
| background | cream50 | night950 |
| surface | white | night900 |
| surfaceMuted | cream100 | night800 |
| border / borderStrong | sand200 / sand300 | night700 / night600 |
| textPrimary / textSecondary | ink900 / ink600 | mist50 / mist300 |
| primary / onPrimary | green700 / white | green600 / white |
| primaryContainer / onPrimaryContainer | green50 / green800 | successTintDark / green300 |
| primaryText | green700 | green300 |
| gold / onGold | gold600 / white (icons only) | gold300 / night950 |
| goldContainer / onGoldContainer | gold100 / ink900 | gold200 / night950 |
| goldText | gold700 | gold300 |
| success / successContainer | success700 / successTintLight | success300 / successTintDark |
| error / errorContainer | error700 / errorTintLight | error300 / errorTintDark |
| neutralButton / onNeutralButton | grey600 / white | night700 / mist50 |
| evidenceBackground / Border | parchmentLight / parchmentBorderLight | parchmentDark / parchmentBorderDark |
| badgeBackground / onBadge | badgeLight / onBadgeLight | badgeDark / onBadgeDark |
| navSelected / navUnselected | green700 / ink600 | gold300 / mist300 |
| scrim | scrim | scrim |
| featureIcon | green700 | green300 |

### 2.3 Measured contrast (WCAG 2.x)

Checked automatically in `test/design_system/contrast_test.dart`.

| Pair | Light | Dark |
|---|---|---|
| text on background | 13.44 | 15.74 |
| secondary text on surface | 6.62 | 8.87 |
| onPrimary on primary (buttons) | 7.92 | 5.14 |
| primaryText on background | 7.27 | — |
| goldText on background | 4.83 | 9.43 |
| onGoldContainer on goldContainer (Cumro tile) | 12.42 | 11.62 |
| success on successContainer | 5.44 | 7.02 |
| error on errorContainer | 5.54 | 6.59 |
| onNeutralButton on neutralButton | 5.60 | 10.81 |
| onBadge on badge | 7.12 | 8.21 |
| text on evidence card | 13.71 | 13.29 |
| onGold icon on gold (counter "+", large icon) | 3.42 (≥3 for large graphics) | 9.43 |

Body text is at least 4.5:1 everywhere. Large icons and graphics are at least 3:1.

---

## 3. Typography

| Font | Family name | Weights | Use | Licence |
|---|---|---|---|---|
| IBM Plex Sans Arabic | `PlexArabic` | 400, 600, 700 | All UI text in Somali, English and Arabic. Covers Latin, Arabic and ﷺ. | OFL 1.1 |
| Amiri | `Amiri` | 400, 700 | Arabic religious text (duas, Quran, hadith) | OFL 1.1 |

Both are bundled in `assets/fonts/`. Licences are in `assets/licenses/` and registered with `LicenseRegistry` at start-up. Nothing is loaded from the internet.

Type scale (`AppTypography`, sizes in logical px / sp, scaled by the user's system setting):

| Style | Size | Weight | Line height | Use |
|---|---|---|---|---|
| displaySmall | 32 | 700 | 1.25 | splash, big numbers |
| headlineMedium | 28 | 700 | 1.3 | screen hero titles |
| headlineSmall | 24 | 700 | 1.3 | tile titles (Xaj / Cumro) |
| titleLarge | 22 | 700 | 1.3 | app bar title |
| titleMedium | 19 | 600 | 1.4 | card title |
| titleSmall | 17 | 600 | 1.4 | section header |
| bodyLarge | 18 | 400 | 1.55 | **default reading text** |
| bodyMedium | 16 | 400 | 1.5 | secondary text |
| bodySmall | 14 | 400 | 1.45 | captions, times |
| labelLarge | 18 | 600 | 1.2 | buttons |
| labelMedium | 16 | 600 | 1.2 | chips |
| labelSmall | 14 | 600 | 1.2 | bottom nav labels |
| `AppTypography.arabic()` | 28 (default) | 400 | 1.9 | Amiri, always RTL |
| `AppTypography.counter()` | 64 | 700 | 1.1 | counter number, tabular figures |

Rules:

- Minimum text size on screen is 14 sp (at 1.0x). Reading text is 18 sp.
- System text scaling is respected and clamped at **2.0x** (`MediaQuery.withClampedTextScaling`). Every screen must work at 2.0x.
- Never set a fixed height on a box that holds text. Let text wrap; use `FittedBox(scaleDown)` only for short single tokens (times, counters, icons rows).

---

## 4. Spacing, radius, sizes, elevation

`app_spacing.dart`:

| AppSpacing | px | | AppRadius | px |
|---|---|---|---|---|
| xxs | 4 | | sm | 8 |
| xs | 8 | | md | 12 (buttons, inputs) |
| sm | 12 | | lg | 16 (cards) |
| md | 16 | | xl | 20 (tiles, dialogs, sheets) |
| lg | 20 | | pill | 999 (search, chips) |
| xl | 24 | | | |
| xxl | 32 | | | |
| xxxl | 48 | | | |
| screen | 20 (side padding) | | | |

| AppSizes | px | Note |
|---|---|---|
| minTouchTarget | 48 | every tappable thing |
| buttonHeight | 56 | primary buttons |
| listItemMinHeight | 64 | list cards |
| counterButton | 72 | counter +/- and audio play |
| navBarHeight | 72 | bottom nav |
| stepBadge | 40 | step number circle |
| ritualTileMinHeight | 128 | Xaj / Cumro tiles |
| iconSm / Md / Lg / Xl | 20 / 24 / 28 / 36 | |
| maxContentWidth | 640 | content is centred on tablets |

Elevation: flat design. Cards use a 1 px border plus `AppShadows.card` (blur 8, offset 0,2, 8% ink) in light mode only. Dark mode uses borders and surface tone, no shadows.

---

## 5. Icons

- Material Symbols, outlined/rounded style, from the Flutter SDK (no extra package, works offline).
- Use the semantic names in `AppIcons` (e.g. `AppIcons.evidence`, `AppIcons.reset`), never `Icons.*` directly in feature code.
- Default size 24; nav 28; counters/audio 36.
- Icons that carry meaning always have a text label or a tooltip/semantic label. Status is never shown by colour alone (correct/wrong cards use ✓/✗ icons plus a title).
- Direction icons (`back`, `chevron`) mirror automatically in RTL. Ritual illustrations never mirror (see §7).
- `KaabaIcon` is a drawn placeholder used where the reference shows a Kaaba picture. It is decorative and excluded from screen readers.

---

## 6. Components

All in `lib/shared/widgets/`, exported by `widgets.dart`. All shown in the dev showcase.

| Component | File | Spec |
|---|---|---|
| AppButton (`primary`, `.secondary`, `.neutral`) | app_button.dart | min height 56, radius 12, labelLarge; optional leading icon; label wraps; `expand` for full width. Primary = green, secondary = outlined green, neutral = grey (reset). |
| AppSurface | app_surface.dart | base card: surface colour, 1 px border, radius 16, light-mode shadow, optional ink ripple and semantic label. |
| RitualTile | ritual_tile.dart | big Hajj (green) / Umrah (gold tint) tile from the dashboard; min height 128, Kaaba icon, title + subtitle. |
| ShortcutTile | ritual_tile.dart | small dashboard tile (Barasho / Ducooyin / Liis). |
| AppListCard + IconBadge | app_list_card.dart | list row: leading badge, title, subtitle, description, chevron; `selected` = green fill with check (language picker). |
| StepTile + StepNumberBadge | step_tile.dart | step row: cream number badge, title, done ✓ or chevron. Screen reader reads "Tallaabada N, title, done/not done". |
| ProgressHeader | progress_widgets.dart | "Horumarka: 3 / 14 (21%)" + 8 px green bar. |
| ProgressRing | progress_widgets.dart | circular progress, green or gold, percent in centre. |
| PageDots | progress_widgets.dart | onboarding dots with "page N of M" semantics. |
| InstructionCard | instruction_card.dart | "Sida loo sameeyo": title + ✓ bullet list. |
| EvidenceCard | evidence_card.dart | "Daliilka": parchment card, Arabic text + translation + source. Shows **QABYO — LAMA HUBIN** label unless `approved: true`. |
| ArabicText / ArabicTextCard | arabic_text.dart | Amiri, forced RTL, locale `ar`, line height 1.9; card shows draft label unless approved. |
| IllustrationContainer | illustration_container.dart | fixed aspect ratio frame, always LTR (never mirrored), placeholder icon when empty, draft label unless approved, caption below. |
| ComparisonCard | comparison_card.dart | correct (green tint, ✓) / wrong (red tint, ✗), titled "Sida saxda ah" / "Sida khaldan". |
| InfoNote | info_note.dart | gold-tinted note with info icon. |
| AppTopBar + SectionHeader | app_top_bar.dart | centred title, optional overline ("Tallaabada 05"), back chevron with tooltip "Dib u noqo". |
| AppBottomNav | app_bottom_nav.dart | 4 items, height 72, icon 28, label 14 sp, top border, selected = green (light) / gold (dark), no pill indicator (as reference). |
| AudioPlayerControls | audio_player_controls.dart | seek slider, times, previous / play-pause (72 px green circle) / next, speed chip. Always LTR. Scales down on narrow screens. UI only in Phase 03 (no playback). |
| CounterPanel + CounterButton | counter_widgets.dart | "4 / 7" in 64 sp, live region; minus = green, plus = gold, 72 px, haptic tap; neutral "Dib u bilow" button. |
| AppSegmentedControl | counter_widgets.dart | Tawaf / Sa'i switch, min height 48. |
| showAppConfirmDialog | app_dialogs.dart | radius 20, title, message, "Ka noqo" / "Haa"; returns `bool`. |
| showAppBottomSheet | app_dialogs.dart | drag handle, safe-area aware, scrolls. |
| AppSearchField | app_search_field.dart | pill, filled muted, search icon, clear button "Tirtir". |
| EmptyState / ErrorState | state_views.dart | icon, title, message, optional action (retry). |
| ChecklistTile | checklist_tile.dart | checkbox row, whole row tappable, 48 px target. |
| ReviewStatusLabel | review_status_label.dart | "QABYO — LAMA HUBIN" chip for any unreviewed religious content. |
| PlaceholderScreen / NotFoundScreen | placeholder_screen.dart, not_found_screen.dart | phase placeholders built from the components above. |

### 6.1 Dev showcase

`lib/features/dev/presentation/design_system_screen.dart`, route `/dev/design-system`. Reach it from Settings → "Design system (dev)".

- Exists only in debug and profile builds (`includeDevRoutes = !kReleaseMode`). The route and the Settings link are absent in release builds; a test checks this.
- Switches: Light / Dark / Both side by side, and LTR / RTL.
- Shows swatches with HEX values, the type scale and every component.
- All sample text is labelled sample content. The Arabic sample is a neutral sentence ("sample Arabic text to show the font"), not a verse, hadith or dua. Evidence and illustration samples are shown with the draft label.

---

## 7. Layout, direction and languages

- Somali (default) and English are LTR; Arabic is RTL. Use `EdgeInsetsDirectional`, `AlignmentDirectional` and `start/end`, never `left/right`, in layout.
- **Never mirrored:** ritual illustrations and diagrams (`IllustrationContainer`), the audio seek bar and transport buttons, numbers and times. Mirroring an illustration could reverse the direction of Tawaf (counter-clockwise) and give wrong religious guidance.
- Arabic religious text is always RTL with locale `ar`, even inside Somali or English screens.
- Content is limited to 640 px wide and centred on tablets.
- Respect safe areas (notch, home bar) on every screen; bottom sheets use `useSafeArea`.
- Somali strings are often 30–50% longer than English. Never truncate labels with ellipsis on buttons or nav; let them wrap.

---

## 8. Light and dark mode

- Theme follows the system by default; users can choose Light / Dark / System in Settings.
- Both modes come from one `AppTheme.build(palette)`, so components never branch on brightness except for shadows.
- Dark mode follows the reference: near-black green background, gold for the selected nav item and progress accents, the Cumro tile stays light gold.
- Every contrast pair in §2.3 is tested in both modes.

---

## 9. Accessibility standard

Target: usable by elderly users with weak eyesight and little smartphone experience.

| Rule | How it is met | Checked by |
|---|---|---|
| Text contrast ≥ 4.5:1, large graphics ≥ 3:1 | palette in §2.3 | `contrast_test.dart`, `meetsGuideline(textContrastGuideline)` |
| Touch targets ≥ 48 px (main actions 56, counters 72) | `AppSizes`, theme minimum sizes | `meetsGuideline(androidTapTargetGuideline)` |
| Every control has a label | tooltips, `Semantics` labels | `meetsGuideline(labeledTapTargetGuideline)` |
| Text scale up to 2.0x without overflow | wrapping text, flexible rows | `showcase_test.dart`: 3 languages × 3 screen sizes (320×568, 390×844, 768×1024) × 1.0x and 2.0x |
| Status not by colour alone | icons + titles on correct/wrong, ✓ on done steps | `components_test.dart` |
| Screen reader | step rows merged into one sentence; counter is a live region; decorative art excluded | `components_test.dart` |
| RTL correct | Arabic text RTL; illustrations stay LTR in Arabic | `components_test.dart`, `showcase_test.dart` |
| Haptic feedback on counters | `HapticFeedback.mediumImpact` | manual |

Not yet done (later phases): in-app text-size slider (S29), reduce-motion setting, high-contrast mode, TalkBack/VoiceOver testing on real devices.

---

## 10. Reference compliance and deviations needing approval

What follows the reference: brand green and gold, cream background and cards, the dashboard layout (big Xaj / Cumro tiles + shortcut tiles), 4-tab bottom nav with the same labels and order, cream step number badges with green ✓, progress header text and green bar, parchment evidence card, correct/wrong tints, counter layout (green minus, gold plus, grey reset, Tawaf/Sa'i switch, info note), audio player layout, segmented controls, settings list style, dark mode colours.

**All deviations below were approved on 2026-12-08.**

| # | Deviation (approved) | Why | Alternative (not chosen) |
|---|---|---|---|
| D1 | **Navigation is now 4 tabs (Hoyga / Raadi / Kaydi / Dejin), not the 5 tabs of Phase 01/02.** Guides, Duas and Tools open from Home tiles. The "More" hub is removed; About etc. move under Settings. `SCREEN_FLOW.md` is updated. | The reference shows 4 tabs. | Go back to 5 tabs. |
| D2 | Tab root screens (Search, Saved, Settings) have no back arrow. The reference shows a back arrow on them. | A back arrow on a tab root has nowhere to go and confuses users. | Add the arrow (goes to Home). |
| D3 | UI font is IBM Plex Sans Arabic. | The reference font cannot be identified from the image. Plex covers Somali, English and Arabic in one family and is OFL. | Name the font you want. |
| D4 | Body text is 18 sp, nav labels 14 sp — larger than the reference appears. | Elderly users. | Use smaller sizes. |
| D5 | Reset button grey is darker (`#5F6963`) than the reference (~`#949A96`). | White text on the reference grey is about 2.9:1, below the 4.5:1 minimum. | Keep reference grey with dark text. |
| D6 | Success green is `#276E3E`, a little darker than a plain green. | Needed for 4.5:1 on the light-green card. | — |
| D7 | Reference pictures (Kaaba photo, step illustrations, splash art, map) are not in the app. A drawn Kaaba icon and empty illustration frames are used. | The image is a mock-up; its art is not available as separate files and its illustrations are unverified. | Supply approved artwork. |
| D8 | Arabic text from the reference evidence card was not used. | It does not read as correct Arabic. Religious text will come only from verified sources (content track). | — |
| D9 | Amiri is a temporary font for Arabic religious text. The final Quran font depends on the chosen Quran text source. | Content decision not yet made. | — |
| D10 | Dark-mode Cumro tile stays light gold. | Matches the reference. | Make it dark. |

**Changes on 2026-12-08 (requested by the project owner):**

1. Owner palette applied app-wide: primary `#123D32`, secondary `#24634F`, accent `#C5A46D`, background `#F7F5EF`, surface `#FFFFFF`, text `#202B27`. The earlier `#2F8954` header green is gone. All contrast tests pass with the new values.
2. Home header: a green card with the app name in small type and the verse آل عمران: ٩٧ (the user's own text, stored unchanged in `assets/data/home_hero.json`) in Amiri, right-to-left, with the reference in gold.

**Phase 05 (Home and screens):** Home = verse header, two big image cards (Xaj, Cumro; original bundled SVG scenes, never mirrored), "Continue learning" (only when `progress.v1` has progress), the two modes, and a 6-tile quick-access grid with bundled line icons (`assets/icons/home`, `AssetSvgIcon`). New shared components: `AppScrollPage` (standard page, scaffold key `screen-<ID>`), `PendingNotice.content` / `.feature`, `PendingSection`, `ComingSoonBadge`, `FilterChips`, `SvgIconBadge`, `WordSafeText` (grid labels shrink, down to 75 %, instead of breaking inside a word). `AppListCard` gained `badge`.

Open item carried from Phase 02: whether to keep the `ACCESS_NETWORK_STATE` permission (not used by the app).

---

## 11. Rules for later phases

1. Use tokens and shared components. A new colour, size or component needs an entry here first.
2. Any religious text, evidence or illustration that is not reviewed and approved must show `ReviewStatusLabel` (the components do this when `approved` is false).
3. Run the showcase and the overflow test after any component change.
4. Keep everything offline: no web fonts, no remote images.
