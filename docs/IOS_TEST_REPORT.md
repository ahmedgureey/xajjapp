# iOS Test Report — Phase 19

## Status: NOT PERFORMED (BLOCKED)

This machine runs Windows. iOS builds need macOS with Xcode, and there is
no Mac and no iPhone available. **No iOS build was made and nothing was
tested on iOS.**

| Item | Result |
|---|---|
| `flutter build ios` / `flutter build ipa` | BLOCKED — needs macOS + Xcode |
| Install on iPhone or Simulator | BLOCKED |
| VoiceOver | BLOCKED |
| Airplane mode | BLOCKED |
| Audio session (A5, LOW) | Open — iOS audio session is not configured; check once recordings exist |

## What is known without a Mac

- The `ios/` project exists from the Flutter template.
- The app uses only packages that support iOS (go_router,
  shared_preferences, just_audio, flutter_svg, intl).
- Shared Dart code is covered by the 624 host tests, which apply to iOS
  as much as to Android, but platform behaviour (safe areas, gestures,
  fonts, audio session) is untested.

## Required before an iOS release

1. Build on a Mac with Xcode; fix any signing and deployment-target issues.
2. Run the app on a Simulator and on at least one iPhone.
3. VoiceOver pass over the critical journeys.
4. Configure the audio session if recordings are added.
