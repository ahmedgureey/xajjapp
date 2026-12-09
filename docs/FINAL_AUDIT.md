# Final Audit — Phase 20

Project: Hagaha Xajka iyo Cumrada (offline Flutter app, so/en/ar).
Date: 2026-12-09. Baseline: Phase 19 (commit 8fd6303) plus the Phase 20
corrections listed in §9 (not committed at the time of writing).

## 1. Release decision

# NO-GO

The application must not be published. One CRITICAL and eight HIGH
release blockers remain (RELEASE_BLOCKERS.md), the most important being
that **no religious content has independent scholarly approval**. A
production build would show almost no guide content, and the Home verse
it does show is unapproved.

**Readiness for Phase 21 (Android and iOS release preparation): yes,
with conditions.** The code is stable (627 tests pass, analyze clean, no
open CRITICAL/HIGH code bug), so Phase 21 can prepare signing, bundles,
icons and store material in parallel with the review board's work. Phase
21 cannot end in publication until the blockers are closed.

## 2. Overall status

| Area | Status | Detail |
|---|---|---|
| Requirements | PARTIAL | 28 required features: 7 PASS, 20 PARTIAL, 1 BLOCKED, 0 FAIL (REQUIREMENTS_COMPLIANCE_REPORT.md). Most PARTIAL items work but depend on unapproved content |
| Code quality | PASS | Format clean, analyze clean, 627 tests pass; no secrets, deprecated APIs or leaks found |
| Religious approval | FAIL | 0 reviewers recorded; 0 of 498 items approved; gate BLOCKED |
| Android | NOT READY | Release APK builds (target SDK 36, min 24); debug-signed; stock icon; never run on a device |
| iOS | NOT READY | Never built (no Mac); no signing team |
| Security and privacy | PASS with actions | No tracking or network use; privacy text corrected for OS backups; store forms and hosted policy missing |
| Offline | PASS by inspection | No network permission, code or packages; airplane-mode device test not done |
| Licensing | FAIL | Code and fonts fine; Quran text attribution and hadith text rights unresolved |
| Performance | PARTIAL | Host benchmarks and APK size fine; no device measurement |
| Accessibility | PARTIAL | Automated checks pass; no screen-reader test on a device |
| Documentation | PASS | Complete set; outdated items corrected in Phase 20 (§8) |

## 3. Actual test results (Phase 20 run)

| Step | Result |
|---|---|
| `flutter doctor -v` | Flutter 3.47.7, Dart 3.13.5, Android SDK 36 (platform 37 installed), JDK 17, Chrome and Edge. **No emulator, no system image, no connected phone.** Visual Studio missing (Windows desktop only; not needed) |
| `flutter pub get` | OK; direct dependencies up to date |
| `dart format --output=none --set-exit-if-changed .` | Exit 0, no file changed |
| `flutter analyze` | No issues |
| `flutter test` | **627 passed, 0 failed** (Phase 19: 624; +3 Phase 20 regression tests) |
| `dart run tool/validate_content.dart` (dev) | 0 errors, 125 warnings |
| `dart run tool/release_gate.dart` | **RELEASE BLOCKED**: G01 531 production errors, G04 498 of 498 not approved, G06 4 open CRITICAL/HIGH issues |
| `flutter build apk --release --dart-define=CONTENT_CHANNEL=prod --target-platform android-arm64` | Built, 22,713,952 bytes, debug-signed |
| Integration test | BLOCKED (no device, emulator or chromedriver) |
| iOS build | BLOCKED (no Mac) |
| Airplane mode, TalkBack, VoiceOver | BLOCKED (no device) |

Manual journeys from Phase 19 (12 in the web build, all PASS) were not
repeated in full; the Phase 20 changes are covered by tests P20-01 to
P20-03.

## 4. Religious content (summary of Phase 17 records, re-checked)

| Item | Status |
|---|---|
| Quran text accuracy | Imported by script from a Tanzil mirror; not diffed against official Tanzil (RB-04). Home verse is owner text in another script (RB-01) |
| Hadith authenticity and references | References drafted; 47 Arabic texts imported from hadith-api; no edition verified; RCI-003, RCI-004 open |
| Classifications, scholarly differences | Drafted per school; no review |
| Three Hajj sequences, Umrah sequence | Drafted; N7 (alternative Sa'i steps both required) awaits review |
| Duas and Adhkar | Arabic copied by tooling from sources; no review; no transliteration |
| Translations (so/en) and Arabic spelling | Drafted (AI); no language review; C15 now enforces language approval |
| Illustrations | Original vector drafts; no accuracy approval |
| Audio | No recordings |
| Approval records | 0 reviewers, 0 approvals. **No approval, reviewer name or date was created in Phase 20.** |

Gating: unapproved content is blocked from main screens, search,
bookmarks, direct links, Learning Mode, Guided Mode, related content,
audio and illustrations in production (tests in Phases 07–19 and
BUG-004/006/007/015, P20-02/03). The only exception is the Home verse,
which the release gate reports (C08 on `home_hero.json`).

## 5. Remaining bugs and issues

- Open from Phase 19: S3, A2, A4, N5, N6, N7 (MEDIUM); S5, C-1, A5, A6,
  A7, A9, N10, N12 (LOW). See BUG_REGISTER.md.
- New in Phase 20, not fixed (MEDIUM): no global error handler
  (RB-18); Android library notices missing (RB-17); no iOS privacy
  manifest (RB-16).
- New in Phase 20, not fixed (LOW): raw ids as titles on unknown
  topic/reference pages in production; About screen shows the content
  channel and the dev content version; 20 unused ARB keys and the unused
  `ComingSoonBadge`; README/.gitkeep files bundled from asset folders;
  locale-blind number formats ("3 / 7", "1.0x"); launcher name is Somali
  in every language; `hadith.json` note out of date.

## 6. Platform readiness

**Android:** applicationId `com.ahmedgureey.hagaha`, label "Hagaha
Xajka", compileSdk 36, targetSdk 36 (meets Google Play's rule for new
apps from 31 August 2026), minSdk 24, version 0.1.0 (1). R8 minify and
resource shrinking on. No INTERNET permission. Missing: release signing,
app icon, `.aab`, device testing.

**iOS:** bundle id `com.ahmedgureey.hagaha`, display name "Hagaha
Xajka", deployment target 15.0, Swift Package Manager, no permission
keys, `ITSAppUsesNonExemptEncryption = false` (added in Phase 20).
Missing: any build (Apple requires Xcode 26 / iOS 26 SDK for uploads
since 28 April 2026), signing team, app icon, app-level privacy
manifest, device testing.

## 7. Performance

From Phase 18 (host measurements, no device): search index build about
3.4× faster than before (≈ 63–87 ms), one query ≈ 8–11 ms, web first
frame median ≈ 2.0 s on a loaded machine (no regression). APK
22,713,952 bytes. Phase 20 changed nothing on the start path. Remaining
risk: the search index is built on the UI isolate on first search;
check for jank on a low-end phone. Cold/warm start, memory and scrolling
on a device were never measured.

## 8. Documentation

Present and current: README.md (rewritten in Phase 20 — it was the
Flutter template), REQUIREMENTS.md, PROJECT_SETUP_REPORT.md (setup and
build), CONTENT_MODEL.md and RELIGIOUS_CONTENT_MODEL.md (architecture of
content), DESIGN_SYSTEM.md, SCREEN_FLOW.md, RELIGIOUS_CONTENT_AUDIT.md
and the Phase 17 verification reports, RELIGIOUS_ISSUES_REGISTER.md,
SCHOLAR_REVIEW_PACKAGE.md, CONTENT_APPROVAL_REGISTER.json,
ILLUSTRATION_INVENTORY.md, AUDIO_INVENTORY.md,
DEPENDENCY_LICENSE_AUDIT.md (licences), PRIVACY_POLICY.md,
TEST_REPORT.md and the Phase 19 test reports, BUG_REGISTER.md,
LOCAL_STORAGE_REPORT.md, RELEASE_BLOCKERS.md (limitations and
approvals), RELEASE_CHECKLIST.md.

Corrected in Phase 20: README.md; PRIVACY_POLICY.md (backups,
permissions); RELIGIOUS_SOURCES.md (added a correction section; the
Phase 06 text is kept). No historical record was deleted.

## 9. Changes made in Phase 20

| ID | File(s) | Change | Test |
|---|---|---|---|
| P20-01 | `lib/features/tools/presentation/tools_hub_screen.dart` | Tools hub was the Phase 02 placeholder ("not ready yet"); now a list of the four tools | P20-01 |
| P20-02 | `lib/features/duas/presentation/dua_list_screen.dart` | Sample dua cards only outside production | P20-02 (fails on old code) |
| P20-03 | `lib/features/duas/presentation/dua_detail_screen.dart` | Production ignores sample ids; no raw id as title | P20-03 (fails on old code) |
| P20-04 | `lib/l10n/app_{so,en,ar}.arb`, `docs/PRIVACY_POLICY.md` | Privacy text no longer says data never leaves the device; discloses OS backups and permissions | settings and l10n suites pass |
| P20-05 | `lib/core/state/safe_storage.dart` | No storage error logging in release | full suite |
| P20-06 | `lib/shared/widgets/placeholder_screen.dart` (deleted), `android/app/build.gradle.kts` | Unused placeholder removed; template TODO removed | analyze, full suite |
| P20-07 | `ios/Runner/Info.plist` | `ITSAppUsesNonExemptEncryption = false` | Not verifiable without a Mac |
| — | `README.md`, `docs/RELIGIOUS_SOURCES.md` | Documentation corrected | — |
| — | `test/regression/phase20_audit_test.dart` | 3 new tests | 3 pass |

No screen was redesigned, no feature added, no religious text written or
changed, no user data deleted.

## 10. Manual actions required from the project owner

1. **Appoint the scholarly review board** and record each reviewer; have
   reviewers approve or correct every record themselves (RB-02, RB-03).
2. **Decide the Home verse** with the board (RB-01).
3. **Quran and hadith text rights:** verify the Tanzil text against
   tanzil.net and add the required credit; verify hadith-api licence and
   editions (RB-04, RB-05).
4. **Language reviewers** for Somali, English and Arabic (RB-11),
   including the new privacy sentences.
5. **App icon** and, optionally, launch branding (RB-07).
6. **Signing:** create the Android upload keystore (keep it out of the
   repository) and enrol in Play App Signing; obtain an Apple Developer
   account and team (RB-06, RB-08).
7. **Devices:** provide at least one Android phone (or allow installing
   an emulator image, about 1–2 GB download) and a Mac with an iPhone,
   for install, airplane mode, TalkBack/VoiceOver and performance tests
   (RB-09, RB-20).
8. **Audio:** record and approve recordings, or decide to ship version 1
   without audio (RB-10).
9. **Privacy:** contact address, public URL for the policy, legal review,
   Play Data-safety form and App Store privacy labels (RB-19, RB-21).
10. **Scope:** decide which missing requirements are needed for version 1
    (RB-13, RB-14).
