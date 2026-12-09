# Security and Privacy Audit — Phase 20

Date: 2026-12-09. Method: source review of `lib/`, `android/`, `ios/`,
git history, the merged Android release manifest, the pub cache, and the
in-app privacy screen. **No network capture on a device was possible**
(no device), so "no network traffic" is established by inspection, not by
measurement.

## 1. Findings

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | API keys, tokens, credentials, secrets | None found | grep of tracked files and all 22+ commits for key/token patterns, `.jks`, `.keystore`, `key.properties`, `.env`, `google-services.json`: none tracked. `android/.gitignore` covers `key.properties`, `*.jks`, `*.keystore` |
| 2 | Network code | None | No `http`, `HttpClient`, `WebSocket`, `Uri.parse` or `dart:io` network use in `lib/` |
| 3 | Network packages | None direct | Direct dependencies: go_router, shared_preferences, just_audio, flutter_svg, intl. `http` is compiled in transitively through flutter_svg and vector_graphics (for `SvgPicture.network`), but the app loads SVGs only from bundled assets (`SvgPicture.asset`) and makes no network call; without the INTERNET permission a call would fail on Android anyway |
| 4 | Android permissions (merged release manifest) | No INTERNET, location, camera, microphone, contacts or storage | `build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml`. Present: `ACCESS_NETWORK_STATE` (from AndroidX Media3 via just_audio, normal permission), `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (signature-level, AndroidX) |
| 5 | iOS permissions | No `NS…UsageDescription` keys; no background modes | `ios/Runner/Info.plist` |
| 6 | Cleartext traffic | Not enabled (default false at target SDK 36) | Manifest |
| 7 | Analytics, crash reporting, ads, tracking, Firebase, Supabase, auth | None | `pubspec.lock` (88 packages) |
| 8 | GPS / location | Not used | No location package or permission |
| 9 | Debug logs in release | Fixed in Phase 20 | `safe_storage.dart` logged the storage key and exception in release; now debug builds only. No other `print`/`debugPrint` in `lib/` |
| 10 | Development features in release | Excluded | Design-system screen route only when `!kReleaseMode` (`app_router.dart`), Settings entry likewise; sample dua cards and sample pages hidden in production (Phase 20) |
| 11 | Content channel in release | Defaults to `prod` (`app_config.dart`, `kReleaseMode`). An explicit `--dart-define=CONTENT_CHANNEL=dev` would ship drafts; `tool/build_android.ps1` forces `prod` | RB-22 |
| 12 | Personal data collected | None sent anywhere. Stored locally: settings, bookmarks, search history (up to 8 queries), checklist incl. user-typed custom items, learning progress, guide sessions, counters | `shared_preferences` keys `*.v1` |
| 13 | Local storage security | Plain `shared_preferences` (Android XML in app-private storage; iOS UserDefaults). Not encrypted. Acceptable for this data (no credentials, no health or payment data). Custom checklist items are free text a user could fill with personal notes | — |
| 14 | OS backups | **Included by default.** Android: `allowBackup` not disabled, no `dataExtractionRules`, so Auto Backup and device transfer include `FlutterSharedPreferences.xml`. iOS: UserDefaults plist is in iCloud and computer backups | Kept on deliberately (users keep progress on a new phone); now disclosed (P20-04) |
| 15 | Native code | None custom | `MainActivity.kt` is an empty `FlutterActivity`; no iOS native code beyond the template |
| 16 | Deep links / exported components | No intent filters for links; only the launcher activity and AndroidX startup/profile receivers | Merged manifest |
| 17 | Code obfuscation | R8 minify and resource shrinking run by default for release; Dart `--obfuscate` not used (NFR-SEC-04) | `build/app/outputs/mapping/release/mapping.txt` exists. LOW: the app holds no secrets |

## 2. Privacy policy vs actual behaviour

| Claim (before Phase 20) | Actual | Status |
|---|---|---|
| Works offline, no backend, no account, no analytics, no ads, no location | Confirmed by inspection | Accurate |
| "Nothing leaves this device" (in-app, so/en/ar) | False when phone backup is on | **Corrected** in all three languages and in PRIVACY_POLICY.md |
| "Final merged manifest has not yet been inspected" | Inspected in Phase 20 | PRIVACY_POLICY.md updated with the permission list |
| Data deletion in Settings → Data management, each with confirmation | Confirmed by tests (`settings_screen_test.dart` "asks first; cancel keeps the data") | Accurate |

The new Somali and Arabic sentences were written in Phase 20 and need a
language reviewer (RB-11).

Still missing for the stores (RB-19, RB-21): a contact address, a public
URL for the policy, legal review, the Play Data-safety form and the App
Store privacy labels. Expected answers: no data collected; no data
shared; data stored on device only; included in OS backups.

## 3. Not verified

- Network capture of the APK on a device (no device).
- iOS privacy report from Xcode (no Mac); no app-level
  `PrivacyInfo.xcprivacy` yet (RB-16).
- Whether Media3 ever queries network state when playing local files
  (no recordings bundled). `ACCESS_NETWORK_STATE` was kept rather than
  removed, because removing it could not be tested on a device.
