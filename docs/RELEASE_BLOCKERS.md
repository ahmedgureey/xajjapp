# Release Blockers — Phase 20

Date: 2026-12-09. Classification follows the Phase 20 brief:
CRITICAL (wrong or unapproved religious content in production, crashes,
data loss, serious security or privacy issues), HIGH (broken core
function, offline failure, missing essential approved content,
unresolved licensing, required platform build failures), MEDIUM
(accessibility, usability, partial functionality, non-critical layout or
performance), LOW (cosmetic, non-essential documentation).

Automated test success does not waive any item below.

## CRITICAL (1)

| ID | Issue | Evidence | Action required | Owner |
|---|---|---|---|---|
| RB-01 | The Home verse (Al Imran 3:97, `q:3:97`) is shown in production without board approval. It is owner-typed text in simplified script, not the Tanzil Uthmani text | `assets/data/home_hero.json`; `quran.json` review `pending_review`; release gate C08 on `home_hero.json` (BUG-015); RCI-005 | Board reviews the verse against a printed mushaf and either approves it or replaces it with the Tanzil excerpt imported by script | Owner + review board |

## HIGH (8)

| ID | Issue | Evidence | Action required | Owner |
|---|---|---|---|---|
| RB-02 | No religious content is approved. No qualified reviewer is recorded; 0 of 498 reviewed items are approved. A production build hides all guides, duas, rulings, evidence, illustrations and translations, so the released app would have almost no content | `tool/release_gate.dart`: G01 (531 errors), G04 (498 of 498 not approved), G06 (4 open CRITICAL/HIGH religious issues); RCI-001 | Appoint the board; record reviewers in `religious_sources.json`; review every record with SCHOLAR_REVIEW_PACKAGE.md; reviewers enter approvals themselves | Owner + review board |
| RB-03 | Open CRITICAL/HIGH religious issues | RELIGIOUS_ISSUES_REGISTER.md: RCI-001 (CRITICAL), RCI-002, RCI-003, RCI-004 (HIGH) | Board decision on each | Review board |
| RB-04 | Quran text licence and attribution not met. Text came from api.alquran.cloud (a Tanzil mirror) and was not diffed against the official Tanzil file; Tanzil's required credit and tanzil.net link are not visible in a production build (the Sources screen shows only approved sources, and all are draft) | `religious_sources.json` `src_tanzil`; `info_screens.dart:8-10`; no "tanzil" string in `lib/` or ARB files | Diff against the official Tanzil quran-uthmani file and record the version; show the Tanzil credit and link in the app whenever Quran text from Tanzil is shown | Owner (developer can implement once decided) |
| RB-05 | Hadith Arabic text (47 of 71 records in `hadith.json`) comes from the fawazahmed0/hadith-api dataset ("Unlicense"). The licence was not checked at source, and rights in the underlying printed editions are unknown. The file's own note still says no wording is stored | `religious_sources.json` `src_hadith_api`; `hadith.json` note | Verify the licence; choose and verify printed editions; board verifies each narration; correct the note through the import tooling | Owner + review board |
| RB-06 | Release APK is signed with the debug key | `android/app/build.gradle.kts` `signingConfig = signingConfigs.getByName("debug")` | Create an upload keystore (never in the repository), add `key.properties` (git-ignored), enable Play App Signing | Owner |
| RB-07 | App icons are the stock Flutter icons on Android (all mipmaps) and iOS (all 15 AppIcon images) | md5 match with the Flutter templates (platform audit, Phase 20) | Provide an approved app icon; generate all sizes | Owner (design) |
| RB-08 | No iOS build has been made. No Mac, no Xcode, no signing team | IOS_TEST_REPORT.md (Phase 19); `DEVELOPMENT_TEAM` absent from `project.pbxproj` | Build, sign and test on a Mac | Owner |
| RB-09 | Nothing has been tested on a real phone: no Android install, no airplane-mode test, no TalkBack, no VoiceOver, integration test never run | ANDROID_TEST_REPORT.md, IOS_TEST_REPORT.md; no emulator or system image in the Android SDK on this machine | Run the integration test and the critical journeys on real Android and iOS devices, in airplane mode and with screen readers | Owner / tester |

## MEDIUM (14)

| ID | Issue | Action |
|---|---|---|
| RB-10 | No audio recordings (0 of 26 planned). The Offline Audio Player requirement is BLOCKED | Record and approve recordings (AUDIO_RECORDING_GUIDELINES.md), or decide to ship without audio and hide the audio notices |
| RB-11 | Translations (Somali, English, Arabic) and Somali UI strings have no language review | Language reviewer for each locale |
| RB-12 | Illustrations have no accuracy approval; production hides all of them | Board review (ILLUSTRATION_VERIFICATION_REPORT.md) |
| RB-13 | Requirements not implemented: gender profile and audience filter (FR-GEN-01/02, FR-SET-04), transliteration (FR-DUA-02, FR-SET-05), background audio (FR-DUA-05), offline emergency info (FR-SPC-04), keep screen awake (FR-MOD-06), glossary (FR-SRC-01/03) | Owner decides: build in a later version or remove from the requirements |
| RB-14 | Requirements only partly met: 4 tabs instead of 5 (FR-NAV-01), no leave confirmation on counters / Guided Mode (FR-NAV-05), counter button 128 dp instead of half the screen (FR-CNT-01), text size up to 1.3× instead of 2.0× in-app (FR-SET-03; the phone's own text size up to 2.0× is supported and tested), onboarding is language only (FR-ONB-01) | Owner decides |
| RB-15 | Open bugs S3, A2, A4, N5, N6, N7 (BUG_REGISTER.md) | Product or scholarly decision per item |
| RB-16 | No app-level `PrivacyInfo.xcprivacy` (shared_preferences ships its own; path_provider, just_audio, audio_session do not) | Add on a Mac and check with Xcode's privacy report |
| RB-17 | Apache-2.0 Android libraries pulled in by Gradle (AndroidX Media3, AndroidX core/startup/profileinstaller) are not on the in-app Licences page | Add their notices to the Licences page |
| RB-18 | No global error handler; if `SharedPreferences.getInstance()` fails before `runApp`, the app does not start | Wrap bootstrap and add an error screen |
| RB-19 | Privacy policy is a draft: no lawyer review, no contact address, not hosted at a public URL (required by both stores) | Owner provides contact and hosting; legal review |
| RB-20 | No performance measurement on a device (cold/warm start, memory, scrolling) | Measure with a profile build on a low-end Android phone |
| RB-21 | Play Data-safety form and App Store privacy labels not prepared | Fill them from SECURITY_PRIVACY_AUDIT.md |
| RB-22 | A release build made with `--dart-define=CONTENT_CHANNEL=dev` would contain draft content | Always build with `tool/build_android.ps1` (forces `prod`); add the check to the release procedure |
| RB-23 | Version is `0.1.0+1`; content version `0.2.0-dev` | Set release versions |

## LOW

Open LOW bugs S5, C-1, A5, A6, A7, A9, N10, N12; 20 unused ARB keys;
`ComingSoonBadge` unused; README/.gitkeep files bundled from asset
folders (775 bytes); fonts not subset (about 1.15 MB); source of the
font files not recorded; launch screens show colour only, no logo; raw
ids in titles of unknown topic/reference pages in production; the About
screen shows "Content channel" and the dev content version; app name is
Somali in every locale. See FINAL_AUDIT.md §5.

## Fixed in Phase 20

| ID | Was | Fix |
|---|---|---|
| P20-01 | Tools hub (opened from Home) was the Phase 02 placeholder saying "not ready yet" | Real list of the four tools; test P20-01 |
| P20-02 | Production dua categories showed "SAMPLE — NOT APPROVED CONTENT" cards | Sample cards only outside production; test P20-02 |
| P20-03 | Production `/dua/<x>_sample_N` showed a sample page and raw ids as titles | Production ignores sample ids and uses a generic title; test P20-03 |
| P20-04 | In-app privacy text said "Nothing leaves this device", which is not true when phone backups are on | Text corrected in so/en/ar; PRIVACY_POLICY.md corrected |
| P20-05 | Storage write errors were logged to the device log in release builds | Logged in debug builds only |
| P20-06 | Unused `placeholder_screen.dart`; template TODO in Gradle | Removed |
| P20-07 | iOS export-compliance question asked at every upload | `ITSAppUsesNonExemptEncryption = false` (the app uses no encryption) — not verified on a Mac |
