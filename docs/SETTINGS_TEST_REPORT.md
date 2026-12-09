# Settings Test Report (Phase 16)

Date: 2026-12-09. Flutter 3.47.7, Dart 3.13.5, Windows 11.

## Commands actually run

| Command | Result |
|---|---|
| `dart format .` | 183 files, 0 changed |
| `flutter analyze` | No issues found |
| `flutter test` | **583 passed, 0 failed** (545 before Phase 16) |
| `dart run tool/validate_content.dart` | 0 errors, 125 warnings (draft-review warnings, unchanged) |

## New tests (38)

`test/core/settings_v2_test.dart` (15, automated):
defaults; schema 1 migration without loss; every preference persists
over a restart; invalid values fall back field by field; speed refused /
volume clamped; newer schema read-only; restore defaults keeps language
and other data; audio preferences reach the player without playing;
ritual reset keeps learning; learning reset keeps sessions; counter reset
keeps feedback, restore feedback defaults (sound off); high-contrast
contrast ≥ 7:1 in both themes with brand colours kept; readable and
reduced-motion themes; text size order; About version equals pubspec.

`test/features/settings_screen_test.dart` (19, automated widget tests):
all sections and controls; language switch at once, RTL, persisted, open
guide kept; theme light / dark / system (phone brightness); text size
× phone scale, cap at 2.0, Arabic preview with diacritics; accessibility
switches apply and persist; the phone's high-contrast and
remove-animations flags are respected; audio speed, repeat, volume reach
the player without autoplay; counter sound and vibration saved; data
action asks first and cancel keeps data; each data action clears only
its own data; About version and draft statement; verification counts
from the data; sources with draft labels; acknowledgments from the data
(no audio claimed); privacy facts and the licences page;
tap-target / label / contrast guidelines in four appearances; Arabic +
extra large + high contrast + readability on 320×568 at 1.6× system text
on seven screens with no exception.

`test/accessibility/screens_a11y_test.dart` (4, automated): 24 main
screens × 4 appearances against tap-target, label and text-contrast
guidelines (see ACCESSIBILITY_AUDIT.md).

`screens_overflow_test` now also covers S30b, S30c, S30d and S31.

## Existing tests changed

- Settings controller: stored schema is now `"v":2`.
- Phase 05 Settings: "text size and audio are coming soon" became "no
  longer coming soon".

## Browser check (web build, 375×812)

Settings in Somali light: sections, theme cards, text size choices and
preview; choosing "Aad u weyn" enlarged the whole screen at once. Arabic
dark high contrast from stored settings: RTL layout, stronger borders,
audio and accessibility sections readable.

## Coverage of the requested tests

| Requested | Done |
|---|---|
| Language switching | automated |
| Theme switching, system theme | automated |
| Font size, large text | automated |
| Arabic diacritics and RTL | automated |
| Audio preferences | automated (fake audio engine; no recordings exist) |
| High contrast, reduced motion | automated |
| TalkBack and VoiceOver | **not done** (semantics checked in widget tests only) |
| Settings persistence | automated |
| Destructive confirmation, data preservation | automated |
| Small and large screens | automated (320×568 and the default 800×600 test view) |
| Airplane mode | **not done on a device**; the app makes no network calls and loads only bundled assets |

## Not tested

Android and iOS devices, TalkBack, VoiceOver, haptics, real volume,
airplane mode, outdoor readability.
