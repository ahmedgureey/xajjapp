# Test Report — Phase 19 (QA, debugging and accessibility)

Date: 2026-12-09. Code base: Phase 18 (commit 3cc7365) plus the Phase 19
fixes (not committed at the time of writing).

## 1. Environments

| Environment | Used for | Available |
|---|---|---|
| Windows 11 Pro, Flutter 3.47.7, Dart 3.13.5 | Static checks, all automated tests, Android build | Yes |
| `flutter test` (host, widget + unit) | 624 automated tests | Yes |
| Release web build, dev channel (`build/web_dev`, localhost:8093), 390×844 viewport, in-app browser | Manual journeys | Yes |
| Android phone or emulator | Install, integration test, TalkBack | **No** |
| macOS / Xcode / iPhone | iOS build and tests | **No** |
| chromedriver | Web integration test | **No** |

Widget tests and the browser viewport are emulated screens. No result in
this report comes from a real phone.

## 2. Final run

| Step | Result |
|---|---|
| `flutter pub get` | OK. Direct dependencies up to date; 13 transitive packages have newer versions |
| `dart format .` | 191 files, 0 changed |
| `flutter analyze` | No issues |
| `flutter test` | **624 passed, 0 failed** (Phase 18: 606) |
| `dart run tool/validate_content.dart` (dev) | 0 errors, 125 warnings |
| `dart run tool/validate_content.dart --channel=prod` | 531 errors (expected: content is not approved) |
| `dart run tool/release_gate.dart` | **RELEASE BLOCKED** — G01 (531 errors), G04 (498 of 498 items not approved), G06 (4 open CRITICAL/HIGH religious issues) |
| `flutter build apk --release` (prod, arm64) | Built, 22,713,952 bytes (same as Phase 18), debug-signed |
| iOS build | BLOCKED (no Mac) |
| Content benchmark test | Passed |

## 3. Totals

| Kind | Passed | Failed | Blocked | Not performed |
|---|---|---|---|---|
| Automated tests | 624 | 0 | 1 (integration smoke test) | — |
| Manual journeys (web build) | 12 | 0 | — | 3 |
| Device and platform checks | 0 | 0 | 6 | 3 |
| **Total** | **636** | **0** | **7** | **6** |

### Manual journeys performed (web build, 390×844)

| # | Journey | Result |
|---|---|---|
| M1 | First launch: onboarding → Home | PASS |
| M2 | Home → Umrah guide: 8 steps, each with the draft label | PASS |
| M3 | Step detail (Tawaf) in Arabic + dark theme: RTL text, diagram not mirrored | PASS |
| M4 | Sa'i counter without a step: chooser lists the Tamattu, Qiran and Ifrad Sa'i steps | PASS |
| M5 | Sa'i counter: second tap within about 2 s is ignored, with a message | PASS |
| M6 | Sa'i directions alternate Safa→Marwah, Marwah→Safa; at 7/7 "ends at Marwah", + disabled, step not auto-completed | PASS |
| M7 | Settings → Arabic: whole app switches to RTL; title changes | PASS |
| M8 | Settings → Dark theme | PASS |
| M9 | Reload the page: language, theme and counter state kept | PASS |
| M10 | Sa'i track in Arabic at 0 and at 7/7: Safa left, Marwah right (not mirrored) | PASS |
| M11 | Sa'i 7/7 in Somali | PASS |
| M12 | Search in Arabic with diacritics (طَوَاف): 71 results, draft labels shown | PASS |

During M10 a reduced screenshot looked mirrored. A full-size zoom and a
widget test (Safa x=70, Marwah x=320 in Arabic at 0 and 7) showed it was
not. No bug.

### Not performed manually (covered by automated tests only)

| # | Item |
|---|---|
| N-1 | Bookmarks add/remove journey in the browser |
| N-2 | Checklist journey in the browser |
| N-3 | Progress screen in the browser |

### Device and platform checks

| Item | Status |
|---|---|
| Integration smoke test | BLOCKED — no device, emulator or chromedriver |
| Android install and launch | BLOCKED — no device |
| TalkBack | BLOCKED |
| Android airplane mode | BLOCKED |
| iOS build | BLOCKED — no Mac |
| iOS run / VoiceOver | BLOCKED |
| Audio playback | BLOCKED — no recordings are bundled (26 planned, 0 present) |
| Web first-frame timing re-measured | NOT PERFORMED (no code on the start path changed since Phase 18) |
| Upgrade from an older installed build | NOT PERFORMED (no device) |
| Real-device responsive check | NOT PERFORMED (no device) |

## 4. Areas audited

Code review of every area (storage and counters; audio, localisation and
settings; navigation, content gating and search), static checks, and the
manual journeys above.

| Area | Result |
|---|---|
| Crashes, null safety, invalid stored data | 2 startup crashes found and fixed (BUG-002, BUG-010) |
| Navigation and back | Lost Back button after some actions fixed (BUG-003); unknown routes go to "not found" |
| Hajj types, Umrah, gating | Independent progress confirmed; two gate gaps fixed (BUG-004, BUG-015); unknown step in prod fixed (BUG-006) |
| Counters 0–7, undo, rapid taps, Sa'i direction, 7th at Marwah, no auto-complete | Correct; session jump at 7/7 and 0 fixed (BUG-001) |
| Progress and checklist | Correct; hidden custom items fixed (BUG-005) |
| Search and bookmarks | Unapproved content never shown in prod; emoji truncation fixed (BUG-012) |
| Audio | No recordings, so not testable in use; 2 latent bugs fixed by code review (BUG-013, BUG-014); 2 MEDIUM latent items open |
| so/en/ar and RTL | ARB keys match; no hard-coded strings; Tawaf and Sa'i diagrams not mirrored |
| Light, dark, system themes | Persist; checked in tests and in the browser |
| Responsive | Widget tests at 320×568 and text scale 2.0 in all languages and themes; browser at 390×844 |
| Accessibility | Labelled controls and 48 dp tap targets checked by the Flutter guideline tests; no screen reader test (no device) |
| Offline | No network permission, packages or code; see OFFLINE_TEST_REPORT.md |
| Storage integrity | See DATA_INTEGRITY_REPORT.md |
| Deprecated APIs and missing assets | None found (only the 26 planned audio files, which are not referenced at run time) |
| Performance vs Phase 18 | APK size unchanged; benchmark test passes; no measurement on a device |

## 5. Bugs

| | Found | Fixed and retested | Open |
|---|---|---|---|
| CRITICAL | 1 | 1 | 0 |
| HIGH | 5 | 5 | 0 |
| MEDIUM | 11 | 5 | 6 |
| LOW | 12 | 4 | 8 |
| **Total** | **29** | **15** | **14** |

Four of the fixes (BUG-007, 008, 009, 013) have no dedicated automated
test; see BUG_FIX_REPORT.md. Full list: BUG_REGISTER.md.

## 6. Release blockers

1. **Religious approval:** no reviewer recorded and no item approved
   (RCI-001); the release gate is BLOCKED (G01, G04, G06).
2. **Home verse** (RCI-005 / BUG-015): owner-supplied text in simplified
   script, not reviewed by the board.
3. **Debug signing** of the release APK (A10).
4. **No device testing:** Android install, TalkBack and airplane mode
   not done; iOS not built at all.

## 7. Readiness

- **Release-ready: NO.** The blockers above remain, including required
  religious approval.
- **Ready for Phase 20 (Final Project Audit): yes, if approved.** No
  CRITICAL or HIGH code bug is open; all 15 fixes are retested; the
  automated suite passes; open items are documented with reasons.
