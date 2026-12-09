# Dependency and Licence Audit — Phase 20

Date: 2026-12-09. Licence types were read from each package's LICENSE
file in the local pub cache (`%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev`).
Known vulnerabilities: no advisory database was queried (`dart pub` has
no audit command); none are known to the project. Maintenance status is
inferred from `flutter pub outdated` only.

## 1. Direct dependencies

| Package | Version | Licence | Purpose | Offline | Android / iOS | Needed |
|---|---|---|---|---|---|---|
| flutter, flutter_localizations | SDK 3.47.7 | BSD-3 | Framework, Material localisations | Yes | Yes / Yes | Yes |
| go_router | 18.2.0 | BSD-3 | Routes, tab stacks | Yes | Yes / Yes | Yes |
| shared_preferences | 2.5.6 | BSD-3 | Local storage | Yes | Yes / Yes | Yes |
| just_audio | 0.10.6 | Apache-2.0 | Bundled audio playback | Yes (assets only) | Yes / Yes | Yes, once recordings exist; kept so the player works when they are added |
| flutter_svg | 2.5.1 | MIT | SVG illustrations and icons | Yes | Yes / Yes | Yes |
| intl | 0.20.3 | BSD-3 | gen-l10n, plurals | Yes | Yes / Yes | Yes |
| flutter_lints, flutter_test, integration_test (dev) | — | BSD-3 | Lints and tests; not shipped | — | — | Yes |

`flutter pub outdated`: all direct and dev dependencies are on the latest
resolvable versions. 12 transitive packages have newer versions locked
by the SDK or by direct dependencies (code_assets, hooks,
material_color_utilities, meta, objective_c, petitparser, record_use,
shared_preferences_foundation, synchronized, uuid, vector_math, xml).
None needs action now.

No dependency was removed: every direct dependency is imported by app
code (code audit, Phase 20).

## 2. Transitive dependencies (88 entries in pubspec.lock)

| Licence | Packages |
|---|---|
| MIT | audio_session, just_audio_platform_interface, just_audio_web, path_parsing, petitparser, synchronized, uuid, xml, yaml |
| Apache-2.0 | clock, fake_async, material_color_utilities, rxdart, webdriver |
| BSD-3 | all others (args, async, characters, collection, crypto, ffi, http, jni, meta, objective_c, path, path_provider family, platform, plugin_platform_interface, shared_preferences family, source_span, vector_graphics family, vector_math, web, xdg_directories, test and tooling packages, SDK packages) |

**No GPL, LGPL, MPL or Creative Commons code licence was found.** All are
permissive. Flutter's generated NOTICES (shown on the in-app Licences
page) covers the Dart packages.

Native Android libraries pulled in by Gradle: AndroidX Media3 1.4.1,
AndroidX core / startup / profileinstaller — Apache-2.0 (from upstream
documentation; LICENSE files not opened). **Their notices are not on the
Licences page** (RB-17).

## 3. Asset licence inventory

| Asset | Origin | Licence | Status |
|---|---|---|---|
| IBM Plex Sans Arabic Regular, SemiBold, Bold | IBM | SIL OFL 1.1 ("Plex" Reserved Font Name) | **Verified**: `assets/licenses/OFL-IBMPlexSansArabic.txt` bundled and shown on the Licences page; files unmodified. Download source not recorded |
| Amiri Regular | Amiri project | SIL OFL 1.1 | **Verified**: `assets/licenses/OFL-Amiri.txt` bundled and shown. Download source not recorded |
| Material Icons | Google, via Flutter | Apache-2.0 | Verified (Flutter NOTICES) |
| App illustrations (56 SVG) and home icons (20 SVG) | Drawn in the project from simple shapes ("original vector"; history marks them as AI-assisted drafts) | Project-owned | **Documented**: ILLUSTRATION_INVENTORY.md; no third-party metadata or embedded images found in any SVG. Ownership rests on the project's own record |
| Launcher icons | Flutter template | — | Not the app's icon (RB-07) |
| Quran text (`src_tanzil`) | Tanzil quran-uthmani via api.alquran.cloud | Tanzil terms (verbatim, attribution, link to tanzil.net, no changes) | **Unresolved** (RB-04): not diffed against official Tanzil; attribution not shown in production; excerpts (`isExcerpt`) to be checked against "no changes" |
| Home verse (`src_owner_home_verse`) | Typed by the project owner | Owner-provided | Unknown edition (RB-01) |
| Hadith Arabic text (`src_hadith_api`, 47 records) | fawazahmed0/hadith-api via jsDelivr | Declared "Unlicense" | **Unresolved** (RB-05): licence not checked at source; printed-edition rights unknown |
| Hadith references, fiqh works | Bibliographic citations only | Not applicable (no text quoted) | OK |
| Translations and meanings (`src_draft_translation`) | Drafted by the development assistant (AI) | Project-owned draft | No third-party rights; unreviewed (RB-11) |
| Audio recordings | None bundled | — | Not applicable yet. Every future recording needs a reciter release / licence (AUDIO_RECORDING_GUIDELINES.md) |
| Photographs | None in the app | — | Not applicable |
| Data JSON files | Project-authored, plus the imports above | As above | As above |

## 4. Licensing release blockers

- RB-04 Quran text attribution and verification.
- RB-05 Hadith text licence and edition rights.
- RB-17 Android library notices (MEDIUM).

Publicly available text was not treated as free to redistribute: both
religious text imports remain blockers until their terms are verified
and met.
