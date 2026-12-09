# Android Test Report — Phase 19

## Environment

- Windows 11 Pro, Flutter 3.47.7 (stable), Dart 3.13.5
- No Android phone connected and no emulator installed. **No test in this
  report ran on an Android device.**

## Build

| Item | Result |
|---|---|
| Command | `flutter build apk --release --dart-define=CONTENT_CHANNEL=prod --target-platform android-arm64 --analyze-size` |
| Result | Built `build/app/outputs/flutter-apk/app-release.apk` |
| Size | 22,713,952 bytes (Phase 18: 22,713,952 bytes; same size) |
| Note | Gradle on this machine needs `JAVA_TOOL_OPTIONS=-Djdk.net.unixdomain.tmpdir=C:\Users\hp\.jdk-uds`; without it the build fails with "Unable to establish loopback connection" (an environment issue, not an app issue) |
| Signing | **Debug key** (`signingConfig = signingConfigs.getByName("debug")`) — must be replaced with a release key before any store upload (A10, release blocker) |
| Manifest | No INTERNET permission in the main (release) manifest |

## Tests

| Area | Method | Result |
|---|---|---|
| App logic, screens, navigation, l10n, themes, counters, storage | `flutter test` on the host (widget and unit tests) | 624 passed, 0 failed |
| Back navigation (Android back = route pop) | Widget tests, including the BUG-003 regression tests | PASS |
| Small screens and large text | Widget tests at 320×568 with text scale 2.0, so/en/ar, light/dark | PASS |
| Integration smoke test (`integration_test/app_smoke_test.dart`) | Needs a device or emulator | BLOCKED |
| Install, launch, cold start time on a phone | Needs a device | NOT PERFORMED |
| TalkBack | Needs a device | NOT PERFORMED |
| Airplane mode | Needs a device | NOT PERFORMED |
| System back gesture / predictive back | Needs a device | NOT PERFORMED |
| Different Android versions and screen densities | Needs devices | NOT PERFORMED |

Widget tests run the Flutter framework on the host. They are not a
substitute for testing the APK on real phones.

## Required before release

1. Install the APK on at least one low-end and one recent Android phone.
2. Run the integration smoke test on a device or emulator.
3. TalkBack pass over the critical journeys.
4. Airplane-mode pass.
5. Release signing key.
