# Hagaha Xajka iyo Cumrada — Project Setup Report (Phase 02)

| | |
|---|---|
| Phase | 02 — Project foundation |
| Date | 2026-12-08 |
| Status | Complete; awaiting approval before Phase 03 |
| Toolchain | Flutter 3.47.7 stable · Dart 3.13.5 · JDK 17.0.21 (Microsoft) · Android SDK 36 |
| Related | [REQUIREMENTS.md](REQUIREMENTS.md) · [SCREEN_FLOW.md](SCREEN_FLOW.md) · [CONTENT_MODEL.md](CONTENT_MODEL.md) · [IMPLEMENTATION_ROADMAP.md](IMPLEMENTATION_ROADMAP.md) |

**Summary.** The template is now a clean, offline-only foundation:
- the agreed folder structure
- 5 runtime packages
- three-language localisation with Arabic RTL and a Somali fallback
- light and dark theme infrastructure
- go_router navigation with 5 tabs and 20 placeholder screens
- 27 passing tests

A signed-with-debug-keys Android release APK was built and inspected. **iOS was not compiled** (no macOS/Xcode on this machine), and **the app has not been run on an Android device or emulator** (none is installed). No religious content and no final UI were added.

---

## 1. What changed

| Area | Change |
|---|---|
| Identity (D-01) | `com.example.xajjapp` → **`com.ahmedgureey.hagaha`** on Android (`namespace`, `applicationId`, Kotlin package) and iOS (`PRODUCT_BUNDLE_IDENTIFIER`, including `RunnerTests`). Display name **"Hagaha Xajka"** on both platforms. Can still change before the first store upload. |
| Platforms (D-02) | `web/` and `windows/` removed; their entries removed from `.metadata`. |
| Android | `android:supportsRtl="true"`; `kotlin.incremental=false` (see §6, issue 2). minSdk 24, target/compile SDK 36 (Flutter 3.47 defaults). |
| iOS | `CFBundleLocalizations` = so, en, ar, so iOS recognises the app languages. Deployment target 15.0 (template default). |
| Lints | `strict-casts`, `strict-raw-types`, `strict-inference` + 9 extra lint rules; generated l10n code excluded. |
| Template code | Counter demo and its test replaced. |
| Docs | REQUIREMENTS §9.3 folder structure updated to the Phase 02 layout; D-01/D-02 marked as decided. |

## 2. Project structure

```
xajjapp/
├─ android/  ios/                     # the only platforms
├─ assets/
│  ├─ data/manifest.json              # placeholder manifest, no religious content
│  ├─ images/  icons/  audio/  fonts/ # empty (.gitkeep); fonts declared in Phase 03
├─ docs/                              # Phase 01 documents + this report
├─ integration_test/app_smoke_test.dart
├─ l10n.yaml                          # gen-l10n: Somali template, output lib/l10n/generated
├─ lib/
│  ├─ main.dart                       # ensureInitialized → bootstrap() → runApp
│  ├─ app.dart                        # MaterialApp.router (theme, locale, delegates)
│  ├─ bootstrap.dart                  # creates services before the first frame
│  ├─ core/
│  │  ├─ config/app_config.dart       # CONTENT_CHANNEL dev|prod (release defaults to prod)
│  │  ├─ constants/                   # app_locales.dart, storage_keys.dart
│  │  ├─ data/                        # asset_json_loader.dart, asset_paths.dart
│  │  ├─ state/                       # app_scope.dart, settings_controller.dart
│  │  ├─ storage/preferences_store.dart
│  │  └─ theme/app_theme.dart         # placeholder light/dark themes
│  ├─ navigation/                     # app_routes.dart, app_router.dart, app_shell.dart
│  ├─ l10n/
│  │  ├─ app_so.arb  app_en.arb  app_ar.arb
│  │  ├─ somali_fallback_localizations.dart
│  │  ├─ l10n.dart                    # delegate list + context.l10n
│  │  └─ generated/                   # output of flutter gen-l10n (committed)
│  ├─ shared/widgets/                 # placeholder_screen.dart, not_found_screen.dart
│  └─ features/<feature>/presentation/
│        onboarding · home · guides · guided_mode · counters · duas · references
│        topics · tools · checklist · progress · search · bookmarks · more · settings
├─ test/
│  ├─ app_test.dart  offline_guard_test.dart
│  ├─ core/  l10n/  navigation/  helpers/
└─ tool/
   ├─ check.ps1                       # pub get + format check + analyze + test
   └─ build_android.ps1               # release APK with the local JDK workaround (§6)
```

### 2.1 Architecture in place

- **State (D-04):** SDK `ChangeNotifier` controllers exposed through one `AppScope` (`InheritedWidget`). No state-management package. `SettingsController` (language, theme) is the first controller. The others come in Phase 07.
- **Storage:** `PreferencesStore` interface. `SharedPreferencesStore` is used in the app and `InMemoryPreferencesStore` in tests. One versioned JSON object per key (`settings.v1` …). Damaged data falls back to defaults.
- **Content loading:** `AssetJsonLoader` reads bundled JSON with `rootBundle`, decodes files over 200 KB in a background isolate, caches the results, and throws `ContentFormatException` on bad data.
- **Build channel:** `--dart-define=CONTENT_CHANNEL=dev|prod`. When it is not given, release builds default to **prod**, so a release can never show drafts by accident.
- **Navigation:** `go_router` `StatefulShellRoute.indexedStack`:
  - 5 tabs, each with its own back stack.
  - The counters, guided session, search, onboarding and shared content routes (`/step/:id`, `/ref/:id`, `/dua/:id`, `/topic/:id`) open full screen.
  - An unknown Hajj type or route shows a localised "not found" screen.
- **Localisation:**
  - `gen-l10n` with Somali as the template and default.
  - Arabic switches the whole UI to RTL.
  - The language changes at runtime without a restart.
- **Somali system strings (risk T-01):** Flutter has no Material, Cupertino or Widgets localisations for `so`. Fallback delegates load the English system strings for `so` (both are LTR), so dialogs, tooltips and pickers work without errors. Real Somali system strings come in Phase 04.
- **Theme:** `AppTheme.light()` / `AppTheme.dark()` (Material 3, a placeholder seed colour) and `ThemeMode` from settings (system / light / dark). The real design tokens and fonts come in Phase 03.
- **Placeholder screens:** 20 placeholder screens show their screen ID (S02 … S30) and links. Settings (S28) has working language and theme switches. About (S30) reads `assets/data/manifest.json` to prove offline asset loading.

## 3. Dependencies

| Package | Version (locked) | Purpose |
|---|---|---|
| `flutter_localizations` (SDK) | — | Localisation delegates, RTL |
| `intl` | 0.20.3 (`any`, pinned by flutter_localizations) | Required by gen-l10n; message formatting |
| `go_router` | 18.2.0 | Routes, per-tab stacks, back handling |
| `shared_preferences` | 2.5.6 | Lightweight local storage (settings, later progress, bookmarks, counters) |
| `just_audio` | 0.10.6 | Offline playback of bundled audio (wired up in Phase 14) |
| `flutter_svg` | 2.5.1 | Bundled SVG illustrations and icons (Phase 12) |
| dev: `flutter_test`, `integration_test` (SDK), `flutter_lints` 6.0.0 | — | Tests and lints |

- **Removed:** `cupertino_icons`. It isn't needed, because the app uses Material icons.
- **Not added (on purpose):**
  - no Firebase, Supabase, HTTP clients, databases, analytics, crash reporting or `google_fonts`
  - no state-management package
  - `wakelock_plus` waits for decision D-11
- **Conflicts:** none. All direct dependencies are at their latest versions.
- **Note:** `flutter_svg` depends on `package:http` **transitively**, for its unused `SvgPicture.network`. The app never calls it, and a test forbids network APIs in `lib/` (§4).

## 4. Offline guarantees (checked)

| Check | Result |
|---|---|
| No network, backend, database or analytics packages in `pubspec.yaml` | ✅ automated test `offline_guard_test.dart` |
| No network APIs in `lib/` (`HttpClient`, `WebSocket`, `Image.network`, `SvgPicture.network`, audio URLs …) | ✅ automated test |
| `INTERNET` permission not requested by the main manifest | ✅ automated test |
| Merged **release** APK permissions (via `aapt dump permissions`) | ✅ no `INTERNET`. ⚠️ `ACCESS_NETWORK_STATE` is present; it is added by a plugin (just_audio / ExoPlayer). It only lets the app read whether a connection exists; it does not allow network access. See §6, issue 3. |
| All content comes from bundled assets | ✅ `assets/data/manifest.json` is inside the APK (`flutter_assets/assets/data/manifest.json`) |

The debug and profile manifests still contain `INTERNET`. Flutter needs it for hot reload and debugging, and it is not part of release builds.

## 5. Test and build results

All of these were run on 2026-12-08 on this Windows machine.

| Command | Result |
|---|---|
| `flutter pub get` | ✅ resolved; 0 conflicts |
| `dart format .` | ✅ 54 files; `--set-exit-if-changed` reports 0 changes |
| `flutter analyze` | ✅ **No issues found** |
| `flutter test` | ✅ **27 tests passed**, 0 failed |
| `flutter test integration_test` | ⛔ **Not run.** There is no Android device or emulator on this machine. |
| `flutter build apk --release --dart-define=CONTENT_CHANNEL=prod` | ✅ **Built** `build/app/outputs/flutter-apk/app-release.apk` (48.5 MB, all three ABIs). It only worked with the local workaround in §6, issue 1. |
| APK inspection (`aapt dump badging`) | ✅ package `com.ahmedgureey.hagaha`, label "Hagaha Xajka", minSdk 24, targetSdk 36, versionName 0.1.0 |
| iOS build | ⛔ **Not verified.** It needs macOS with Xcode. The iOS project changes (bundle ID, display name, localisations) were made by editing text files and have not been compiled. |
| App run on a device | ⛔ **Not done.** There is no device or emulator. Behaviour was checked only by widget tests. |

### 5.1 What the 27 tests cover

| File | Tests |
|---|---|
| `test/app_test.dart` | starts in Somali with 5 labelled tabs; Arabic → RTL; English + dark theme apply at runtime |
| `test/navigation/navigation_test.dart` | every tab opens its root; a tab keeps its stack across tab switches; counters open full screen above the bar; valid / unknown Hajj type; the settings screen changes the language |
| `test/core/settings_controller_test.dart` | defaults (so, system); persist + reload; damaged data → defaults; invalid fields fall back one by one; unsupported locale ignored |
| `test/core/asset_json_loader_test.dart` | load + cache; invalid and non-object JSON rejected; large file through the isolate path; the bundled manifest is the dev placeholder |
| `test/core/app_config_test.dart` | an explicit channel wins; release defaults to prod |
| `test/l10n/localizations_test.dart` | Material, Cupertino and app strings load for so/en/ar with the correct direction; every ARB file has every key of the Somali template |
| `test/offline_guard_test.dart` | no forbidden packages; no network APIs in `lib/`; no `INTERNET` in the main manifest |
| `integration_test/app_smoke_test.dart` | written; needs a device (not run) |

## 6. Remaining issues and blockers

| # | Issue | Impact | Status / next step |
|---|---|---|---|
| 1 | **Local Windows/JDK problem.** Gradle failed with `Unable to establish loopback connection` (`SocketException: Invalid argument: connect`). The user environment variable `TMP` is `C:\Android\PLATFO~1`, where JDK 17 cannot create its Unix-domain socket. | Android builds fail on this machine unless the workaround is used. | `tool/build_android.ps1` sets `TMP=%TEMP%` and `-Djdk.net.unixdomain.tmpdir` **for its own process only**. A permanent fix is to change the Windows `TMP` user variable to the same folder as `TEMP`. Your system settings were not changed. |
| 2 | Kotlin incremental compilation failed (`Could not close incremental caches`), because the pub cache is on `C:` and the project is on `D:`. | Build failure | Fixed with `kotlin.incremental=false` in `android/gradle.properties`. This makes Kotlin builds a little slower. It could be removed if the project or pub cache moves to the same drive. |
| 3 | `ACCESS_NETWORK_STATE` permission comes from a plugin. | Small: it is not network access, but the store listing will show it. | Decide in Phase 14, when audio can be tested on a device. It could be removed with `tools:node="remove"` once it is confirmed that just_audio still plays local assets without it. |
| 4 | iOS has not been compiled. | Unknown iOS build problems | Needs a Mac with Xcode (or CI with a macOS runner). The first iOS build should run before Phase 08. |
| 5 | No Android device or emulator on this machine. | The integration test and real-device checks were not run. | Create an Android emulator (Android Studio → Device Manager) or connect a phone with USB debugging. |
| 6 | The release build is signed with **debug keys** (Flutter template default). | It can't be uploaded to Google Play. | A release keystore is needed in Phase 21; keep it out of git. |
| 7 | `.gitkeep` files in the empty asset folders are bundled into the APK. | A few bytes | They go away as soon as real assets are added. |
| 8 | Somali system strings (dialogs, tooltips, pickers) are shown in English for now. | Visible only in system dialogs | Phase 04 (Somali Material/Cupertino strings). |
| 9 | All Somali and Arabic UI strings in the ARB files are placeholders. | Wording may be wrong | Native language review (content track C1). |
| 10 | The APK lists about 90 locales from AndroidX resources. | Cosmetic; a little extra size | Optional `localeFilters` (so, en, ar) in Phase 20. |

Open decisions from REQUIREMENTS §12 that still need you: D-03 is applied (no `INTERNET` in release); D-05 … D-14 are unchanged. D-11 (`wakelock_plus`) affects Phase 16.

## 7. Readiness for Phase 03

**Ready, with conditions.**
- **The foundation phase-gate items are met:**
  - analyze is clean and all tests pass
  - the structure is in place
  - the localisation, theme and navigation infrastructure works
  - the offline checks pass
  - the Android release build compiles
- **Not verified:**
  - iOS compilation
  - running on a real device or emulator

  Neither blocks the design system work in Phase 03, but both should be resolved before Phase 08 (the app shell).
- **Phase 03 needs:** visual identity input (logo, preferred colours), or approval for me to propose a neutral palette; and the choice of fonts (Latin, Arabic text, Quran font). The Quran font depends on the Quran text source (content track C1).

Phase 03 has **not** been started.
