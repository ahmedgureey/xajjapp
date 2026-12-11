# Hagaha Xajka iyo Cumrada

An offline Flutter guide to Hajj (Tamattu', Qiran, Ifrad) and Umrah, in
Somali, English and Arabic. No backend, no account, no analytics, no
network use at run time.

**Status (Phase 20 final audit): not ready to publish.** All religious
content is draft and waits for review by a qualified board; see
[docs/RELEASE_BLOCKERS.md](docs/RELEASE_BLOCKERS.md) and
[docs/FINAL_AUDIT.md](docs/FINAL_AUDIT.md).

## Setup

- Flutter 3.47.7 (stable), Dart 3.13.5. Android SDK 36, JDK 17.
- `flutter pub get`
- Run (debug, dev content channel): `flutter run`

Details: [docs/PROJECT_SETUP_REPORT.md](docs/PROJECT_SETUP_REPORT.md).

## Checks

```
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
dart run tool/validate_content.dart            # dev channel
dart run tool/validate_content.dart --channel=prod
dart run tool/release_gate.dart                # must not say BLOCKED before release
```

`tool/check.ps1` runs the usual set.

## Build

- Android release APK, production content channel:
  `powershell -File tool/build_android.ps1`
  (forces `--dart-define=CONTENT_CHANNEL=prod`; never build a release
  with `CONTENT_CHANNEL=dev`, which would include draft content).
  While no content is approved, the prod APK shows empty screens.
- Android TEST APK for the owner's phone (draft content, with its draft
  mark): `powershell -File tool/build_android_test.ps1`. It writes
  `hagaha-test-<version>.apk` (universal) and `hagaha-test-arm64-<version>.apk`
  (most phones) to `build/app/outputs/flutter-apk/`. All APKs share one
  versionCode, the pubspec build number (`force-version-code-ignoring-abi`
  in `android/gradle.properties`). Keep it as it is (the owner does not want a
  new version for each build): the same versionCode installs as an update,
  only a lower one is refused ("package appears to be invalid"). Do not publish them.
- Release signing is **not configured**: the release build currently uses
  the debug key. Never commit a keystore or `key.properties`.
- iOS needs macOS with Xcode; no iOS build has been made yet.

## Layout

| Path | Contents |
|---|---|
| `lib/core` | Content loading, validation and publication policy, state controllers, storage, theme, audio |
| `lib/features` | One folder per screen area |
| `lib/navigation` | Routes (go_router) |
| `lib/l10n` | ARB files (`app_so.arb` is the template) and generated code |
| `assets/data` | Content JSON with review records |
| `tool` | Validator, release gate, build scripts |
| `docs` | Requirements, design system, content model, verification and test reports |

Architecture and content rules: [docs/CONTENT_MODEL.md](docs/CONTENT_MODEL.md),
[docs/RELIGIOUS_CONTENT_MODEL.md](docs/RELIGIOUS_CONTENT_MODEL.md),
[docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md),
[docs/LOCAL_STORAGE_REPORT.md](docs/LOCAL_STORAGE_REPORT.md).

## Religious content

Religious text is never typed by hand: Quran text is imported by script
from Tanzil, hadith text from the hadith-api dataset, and everything is
published only after approval by recorded reviewers. Automated checks
are not scholarly verification.
