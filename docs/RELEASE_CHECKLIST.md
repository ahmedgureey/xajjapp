# Release Checklist — Phase 20

Date: 2026-12-09. Status: PASS (verified, evidence given), PARTIAL,
FAIL, BLOCKED, NOT DONE. "Blocker" = must be resolved before publishing.
Nothing is marked PASS without evidence.

## 1. Functional requirements

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| All 28 required features present | PARTIAL | REQUIREMENTS_COMPLIANCE_REPORT.md: 7 PASS, 20 PARTIAL, 1 BLOCKED, 0 FAIL | Owner decides on missing FR items (RB-13, RB-14) | Yes (content-dependent features) |
| Every Home entry and route opens its screen; Back works | PASS | `home_screen_test.dart`, `navigation_test.dart`, BUG-003 and P20-01 tests | — | No |
| Counters: 0–7, undo, double-tap guard, Sa'i direction, 7th at Marwah, no auto-complete | PASS | `counter_controller_test.dart`, `counter_screens_test.dart`, BUG-001 tests, manual M5–M6 | Device test | No |
| Progress, bookmarks, checklist, settings saved and restored | PASS | controller tests; manual M9 (reload) | Device restart test | No |
| No placeholders or dev controls in production | PASS | P20-01, P20-02, P20-03; dev routes only when `!kReleaseMode` | — | No |
| Audio playback with approved recordings | BLOCKED | 0 recordings | Record and approve, or decide to ship without | Yes (or owner waiver of the feature) |

## 2. Religious content approval

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| Qualified reviewers recorded | FAIL | `religious_sources.json`: 0 reviewers (RCI-001) | Appoint and record the board | **Yes** |
| Every production record approved | FAIL | Gate G04: 498 of 498 not approved | Board review | **Yes** |
| Production validator clean | FAIL | Gate G01: 531 errors | Follows from approvals | **Yes** |
| Open CRITICAL/HIGH religious issues closed | FAIL | Gate G06: 4 open (RCI-001…004) | Board decisions | **Yes** |
| Home verse approved | FAIL | BUG-015 / RCI-005 | Board review | **Yes** |
| Unapproved content cannot appear (screens, search, bookmarks, direct links, Learning, Guided, related, audio, illustrations) | PASS (except the Home verse) | `content_policy_test.dart`, production tests in screen suites, BUG-006/007, P20-02/03 | — | No |

## 3. Translation approval

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| Religious translations approved per language | FAIL | C15 rule active; no language approvals | Language reviewers so/en/ar | **Yes** |
| UI strings reviewed (Somali especially) | NOT DONE | LOCALIZATION_REPORT.md | Native reviewer | Yes |

## 4. Illustration approval

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| Accuracy approval of each illustration | FAIL | No approvals; production hides all | Board review | Yes (or ship without illustrations) |

## 5. Audio approval

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| Recordings exist, verified, licensed | BLOCKED | AUDIO_INVENTORY.md: 0 of 26 | Record, verify, licence | Yes (or owner waiver) |

## 6. Asset licensing

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| Fonts licensed and credited | PASS | OFL texts bundled and on the Licences page | Record download source | No |
| Dart packages permissive and credited | PASS | DEPENDENCY_LICENSE_AUDIT.md; Flutter NOTICES | — | No |
| Android native library notices | FAIL | Media3/AndroidX not on Licences page (RB-17) | Add notices | No (MEDIUM) |
| Quran text terms met | FAIL | RB-04 | Verify text, show Tanzil credit | **Yes** |
| Hadith text rights | FAIL | RB-05 | Verify licence and editions | **Yes** |
| Illustrations owned | PARTIAL | Project record only | Owner confirms ownership | No |

## 7. Code quality

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| `dart format --set-exit-if-changed` | PASS | exit 0, 0 files changed | — | No |
| `flutter analyze` | PASS | No issues | — | No |
| `flutter test` | PASS | 627 passed, 0 failed | — | No |
| Integration test | BLOCKED | No device / chromedriver | Run on a device | Yes |
| No secrets, no deprecated APIs, no leaks found | PASS | SECURITY_PRIVACY_AUDIT.md; code audit | — | No |
| Global error handling | PARTIAL | RB-18 | Add | No (MEDIUM) |

## 8. UI/UX consistency

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| Screens follow the design reference and design system | PARTIAL | Phase 18 UI audit; `docs/design/reference_ui_showcase.png`; Phase 20 removed the last placeholder screen | Owner visual sign-off on a device | No |
| App icon and launch branding | FAIL | Stock Flutter icons (RB-07); colour-only launch screens | Provide icon | **Yes** |

## 9. Accessibility

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| Tap targets, labels, contrast (automated) | PASS | `screens_a11y_test.dart`, `contrast_test.dart` | — | No |
| Large text (2.0×), small screens, all languages | PASS | `screens_overflow_test.dart` | — | No |
| TalkBack / VoiceOver | BLOCKED | No device | Device test | Yes |
| Elderly-user usability | NOT DONE | — | Usability session | No (recommended) |

## 10. Performance

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| Content load and search within budget (host) | PASS | `content_benchmark_test.dart`; PERFORMANCE_OPTIMIZATION_REPORT.md | — | No |
| App size | PASS | arm64 APK 22,713,952 bytes | — | No |
| Cold/warm start, memory, scrolling on a phone | NOT DONE | No device | Profile build on a low-end phone | Yes (NFR-PERF-01) |

## 11. Offline functionality

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| No network permission, code, packages, remote fonts or images | PASS | SECURITY_PRIVACY_AUDIT.md §1 | — | No |
| Works in airplane mode on a device | BLOCKED | No device | Device test | Yes |

## 12. Security and privacy

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| No tracking, analytics, ads, personal data collection | PASS | SECURITY_PRIVACY_AUDIT.md | — | No |
| Privacy policy matches behaviour | PASS (corrected in Phase 20) | P20-04 | Language review of new sentences | No |
| Policy hosted, contact address, legal review | NOT DONE | RB-19 | Owner | **Yes** (store requirement) |
| Data-safety form / privacy labels | NOT DONE | RB-21 | Owner | **Yes** |
| iOS privacy manifest | NOT DONE | RB-16 | On a Mac | Yes (verify on Mac) |

## 13. Local storage

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| Safe persistence, corrupted values handled, no deletion to fix errors | PASS | DATA_INTEGRITY_REPORT.md; BUG-002/010 tests | — | No |
| Confirmation before destructive actions | PASS | settings and checklist tests | — | No |
| Upgrade from an installed older build | NOT DONE | No device | Install old then new APK | Yes |

## 14. Android build validation

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| Release APK builds (prod channel) | PASS | `flutter build apk --release`, 22,713,952 bytes | — | No |
| Target SDK meets Google Play rule (API 36 for new apps from 31 Aug 2026) | PASS | Merged manifest targetSdk 36, minSdk 24 | — | No |
| App Bundle (`.aab`) | NOT DONE | — | Build in Phase 21 | Yes |
| Release signing | FAIL | Debug key (RB-06) | Upload key | **Yes** |
| Installed and run on a device | BLOCKED | No device | Device test | **Yes** |

## 15. iOS build validation

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| iOS build (Xcode 26 / iOS 26 SDK, required for uploads since 28 Apr 2026) | BLOCKED | No Mac | Build on a Mac | **Yes** |
| Signing team | NOT DONE | No `DEVELOPMENT_TEAM` | Owner's Apple account | **Yes** |
| Device run, VoiceOver | BLOCKED | No device | Test | **Yes** |

## 16. Required documentation

| Requirement | Status | Evidence | Remaining action | Blocker |
|---|---|---|---|---|
| Setup, architecture, content model, design system, verification records, inventories, licences, privacy, tests, bug register, storage, build instructions, limitations, approvals | PASS | FINAL_AUDIT.md §8 lists each document | Keep updated | No |

## 17. Store submission prerequisites

| Requirement | Status | Remaining action | Blocker |
|---|---|---|---|
| Google Play developer account | NOT DONE (unknown) | Owner | **Yes** |
| Apple Developer Program membership | NOT DONE (unknown) | Owner | **Yes** |
| Store listings, screenshots, descriptions in so/en/ar | NOT DONE | Phase 21 | **Yes** |
| Content rating questionnaires | NOT DONE | Phase 21 | **Yes** |
| Release version numbers | NOT DONE (0.1.0+1) | Set before upload | Yes |
