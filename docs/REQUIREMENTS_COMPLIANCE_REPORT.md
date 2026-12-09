# Requirements Compliance Report — Phase 20

Date: 2026-12-09. Sources: REQUIREMENTS.md, the 19 phase reports, the
code, and the Phase 20 test run (627 tests passed, 0 failed).

Status rules used here:
- **PASS** — implemented, covered by automated tests or recorded manual
  checks, and not dependent on unapproved religious content.
- **PARTIAL** — implemented, but part of the requirement is missing, or
  the feature depends on religious content that is not approved (a
  production build hides that content).
- **BLOCKED** — cannot be completed or tested with what exists (no
  recordings, no device).
- **FAIL** — required and not working. **NOT TESTED** — implemented but
  never verified.

No feature was tested on a real Android or iOS device. Every PASS is
based on host widget/unit tests and the web build.

## 1. Required features

| # | Requirement | Status | Code | Tests / evidence | Notes |
|---|---|---|---|---|---|
| 1 | Splash Screen | PASS | `features/splash/presentation/splash_screen.dart` | `navigation_test.dart` group "splash" | Start time never measured on a device |
| 2 | Home Dashboard | PARTIAL | `features/home/presentation/home_screen.dart` | `home_screen_test.dart`, `phase18_refinement_test.dart`, manual M1 | Home verse unapproved (RB-01). Tools tile placeholder fixed in Phase 20 (P20-01) |
| 3 | Hajj Tamattu' | PARTIAL | `hajj_types_screen.dart`, `hajj_overview_screen.dart`, `guide_step_page.dart`; `hajj_tamattu.json` | `hajj_guides_test.dart`, `hajj_content_test.dart` | Content unapproved; N7 open |
| 4 | Hajj Qiraan | PARTIAL | same; `hajj_qiran.json` | same | Content unapproved |
| 5 | Hajj Ifraad | PARTIAL | same; `hajj_ifrad.json` | same | Content unapproved |
| 6 | Complete Umrah Guide | PARTIAL | `umrah_overview_screen.dart`, `umrah_complete_screen.dart`; `umrah.json` (8 steps) | `umrah_guide_test.dart`, `umrah_content_test.dart`, manual M2 | Content unapproved |
| 7 | Religious evidence system | PARTIAL | `evidence_view.dart`, `reference_detail_screen.dart`, `content_policy.dart`, `content_validator.dart`, release gate | `evidence_view_test.dart`, `content_policy_test.dart`, `content_validator_test.dart`, `release_gate_test.dart` | System works and gates correctly; no reviewer and 0 approvals |
| 8 | Educational illustrations | PARTIAL | 56 SVG, `illustrations.json`, `illustration_view.dart` | `illustrations_test.dart`, `illustration_content_test.dart` | No accuracy approval; hidden in production |
| 9 | Men's and women's guidance | PARTIAL | `guidance_screens.dart`; `men_guidance.json`, `women_guidance.json` | `guidance_screens_test.dart`, `guidance_content_test.dart` | No gender profile or filter (FR-GEN-01/02); content unapproved |
| 10 | Ihram prohibitions | PARTIAL | `topic_detail_screen.dart`; `ihram_prohibitions.json`, `fidya_rulings.json` | `guidance_screens_test.dart` | Content unapproved |
| 11 | Special circumstances | PARTIAL | `special_circumstances.json` | `guidance_screens_test.dart` | Content unapproved; no offline emergency info (FR-SPC-04) |
| 12 | Common mistakes | PARTIAL | `mistake_card.dart`, `mistake_detail_screen.dart`; `common_mistakes.json` | `guidance_screens_test.dart`, `search_bookmarks_screens_test.dart` | Content unapproved |
| 13 | Duas and Adhkar | PARTIAL | `features/duas/*`; `duas.json` (33), `adhkar.json` (5) | `dua_library_screens_test.dart`, `dua_library_test.dart`, P20-02, P20-03 | No transliteration (FR-DUA-02); content unapproved; sample cards removed from production in Phase 20 |
| 14 | Offline Audio Player | BLOCKED | `audio_controller.dart`, `audio_engine.dart`, `audio_player_controls.dart` | `audio_controller_test.dart` (fake engine), `guided_audio_test.dart` | 0 of 26 recordings; no background audio (FR-DUA-05); A2, A4, A5 open |
| 15 | Learning Mode | PARTIAL | `guides_hub_screen.dart`, `guide_actions.dart` | `progress_checklist_screens_test.dart` "learning progress" | Works; content unapproved |
| 16 | Guided Mode | PARTIAL | `features/guided_mode/*`, `guide_session_controller.dart` | `guided_mode_test.dart`, `guide_session_controller_test.dart`, BUG-003 tests | Content unapproved; N6 open; no keep-awake (FR-MOD-06); no leave confirmation (FR-NAV-05) |
| 17 | Tawaf Counter | PARTIAL | `counter_screen.dart`, `counter_controller.dart` | `counter_controller_test.dart`, `counter_screens_test.dart`, BUG-001 tests | Counting logic PASS (0–7, undo, debounce, no auto-complete). Partial: button size below FR-CNT-01, no leave confirmation, "unsure of the count" help unapproved. Step lists come from unapproved guides (in production only practice mode is available) |
| 18 | Sa'i Counter | PARTIAL | `sai_counter_screen.dart`, `counter_steps.dart` | `counter_screens_test.dart` (direction, ends at Marwah), manual M4–M6, M10, M11 | As for Tawaf. Direction and 7th-at-Marwah logic PASS |
| 19 | Progress Tracking | PASS | `progress_screen.dart`, `progress_summary.dart` | `progress_tracking_test.dart`, `progress_checklist_screens_test.dart` | S3 open (MEDIUM) |
| 20 | Travel Checklist | PASS | `checklist_screen.dart`, `checklist_controller.dart` | `checklist_controller_test.dart`, BUG-002/005 tests | Item texts not language-reviewed |
| 21 | Offline Search | PASS | `features/search/*` | `search_engine_test.dart`, `search_bookmarks_screens_test.dart`, manual M12 | Production results exclude unapproved items |
| 22 | Bookmarks | PASS | `bookmarks_controller.dart`, `bookmarks_screen.dart` | `bookmarks_controller_test.dart`, `search_bookmarks_screens_test.dart` | N12 open (LOW) |
| 23 | Settings | PARTIAL | `settings_screen.dart`, `settings_controller.dart` | `settings_screen_test.dart`, `settings_v2_test.dart` | In-app text size 0.9–1.3× (FR-SET-03 asks up to 200%); no profile / preferred Hajj type (FR-SET-04); no transliteration toggle (FR-SET-05) |
| 24 | Accessibility | PARTIAL | high contrast, reduced motion, semantics, 48 dp targets | `screens_a11y_test.dart`, `contrast_test.dart`, `screens_overflow_test.dart` (320×568, text 2.0×) | TalkBack / VoiceOver BLOCKED (no device); no test with elderly users |
| 25 | Somali, English, Arabic | PARTIAL | `app_{so,en,ar}.arb` | `arb_consistency_test.dart`, `localizations_test.dart`, `language_switching_test.dart` | No language review; Somali Material strings fall back to English (A7) |
| 26 | Arabic RTL | PASS | `app.dart`, `arabic_text.dart` | `app_test.dart`, `language_switching_test.dart`, `illustrations_test.dart`, manual M3, M7, M10 | Movement diagrams correctly not mirrored |
| 27 | Light and Dark Mode | PASS | `app_theme.dart`, `app_palette.dart` | `app_test.dart`, `settings_screen_test.dart`, `contrast_test.dart`, manual M8 | |
| 28 | Privacy Policy | PARTIAL | `privacy_screen.dart`, `docs/PRIVACY_POLICY.md` | `settings_screen_test.dart`, `offline_guard_test.dart` | Corrected in Phase 20 (backups). Draft: no contact, not hosted, no legal review |

**Totals (28):** PASS 7 · PARTIAL 20 · BLOCKED 1 · FAIL 0 · NOT TESTED 0.

## 2. Additional features

| Feature | Status | Evidence |
|---|---|---|
| Language onboarding | PARTIAL (FR-ONB-01 asks for profile and welcome screens too) | `language_screen.dart`; navigation tests |
| Hajj comparison | PARTIAL (content unapproved) | `hajj_comparison_screen.dart`; group "Hajj comparison" |
| High contrast, reduced motion, readable mode | PASS | `settings_screen_test.dart` |
| Search history | PASS | `search_history_controller.dart`; BUG-012 test |
| Practice counter, session history, per-area data reset, copy dua | PASS | respective tests |
| Sources, Reviewers, Licences, About screens | PASS | `settings_screen_test.dart` |
| Release gate and content validator | PASS (tool); gate result BLOCKED | `release_gate_test.dart`, `content_validator_test.dart` |
| Tools hub | PASS (fixed in Phase 20) | P20-01 |
| Design-system screen | Dev only, excluded from release | `app_router.dart` `includeDevRoutes` |
| Integration smoke test | BLOCKED (no device / chromedriver) | `integration_test/app_smoke_test.dart` |

## 3. REQUIREMENTS.md items not implemented

FR-GEN-01/02 and FR-SET-04 (gender profile, filter, preferred Hajj type),
FR-DUA-02 and FR-SET-05 (transliteration), FR-DUA-05 (background audio),
FR-SPC-04 (emergency info), FR-MOD-06 (keep screen awake), FR-SRC-01/03
(glossary), FR-ILL-07 (animation, "Could"), RC-08 (content-error
reporting address), NFR-SEC-04 (Dart obfuscation), golden tests (§8.1),
usability study (§8.4).

Partly met: FR-NAV-01 (4 tabs, not 5), FR-NAV-05 (leave confirmation),
FR-CNT-01 (button size), FR-SET-03 (text size levels), FR-ONB-01,
NFR-SEC-03 (hosted policy), NFR-PERF-01 (no device measurement).

These were not built in Phase 20, which is an audit, not a feature
phase. The owner decides whether each one is required for version 1
(RB-13, RB-14).
