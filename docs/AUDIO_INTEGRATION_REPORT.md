# Audio Integration Report (Phase 11)

## 1. Summary

The offline audio infrastructure is complete, tested with a fake engine, and ready for licensed recordings. **No recording is bundled**, so in the app every dua shows the notice "No recording yet …" and no player controls. The player has not been heard on a device, because there is no audio file to play.

## 2. Architecture

| Part | File | Role |
|---|---|---|
| `AudioEngine` | `lib/core/audio/audio_engine.dart` | Backend interface: load an asset, play, pause, seek, speed, loop, stop. |
| `JustAudioEngine` | same | `just_audio` 0.10 (already a dependency, REQUIREMENTS §9.2) with `handleInterruptions: true`. |
| `AudioController` | `lib/core/audio/audio_controller.dart` | The single app-wide player (`ChangeNotifier`, in `AppServices.audio`). |
| `DuaAudioBinding` | `lib/features/duas/presentation/dua_audio_section.dart` | Loads the dua's recording when its page opens and stops it when the page closes. |
| `DuaAudioSection` | same | Player UI, or the missing-recording notice. |
| `DuaArabicText` | same | Highlights the current sentence from verified segments only. |
| Manifest model | `AudioRecord`, `AudioSegment`, `AudioLicense`, `AudioManifest` in `content_models.dart` | Parsed by `ContentBundle`; checked by the validator. |

The engine is created lazily, on the first recording, and can be swapped through `bootstrap(audioEngine: …)` for tests. No platform audio is touched while no recording exists.

`DuaAudioBinding` wraps the whole page rather than the player. The page list is built lazily, so the player is rebuilt as it scrolls in and out of view, and that must not stop the recording. This was found by a test and fixed.

## 3. Features

| Brief item | Implementation |
|---|---|
| Play, pause, resume | `togglePlay` |
| Restart | `restart` (seek 0 and play) |
| Progress, duration, seek | `AudioPlayerControls` slider and times; seek clamped to the recording |
| Repeat | `toggleRepeat` (loop one) |
| Speed | `cycleSpeed`: 0.75 / 1.0 / 1.25 / 1.5 |
| Previous / next | Moves to the neighbouring dua in the category, which opens its own recording |
| Error handling | A file that cannot be loaded shows "This recording could not be played"; play is ignored and the app does not crash |
| One recording at a time | Opening another dua stops the current one; the dua switch is synchronous, so a closing page cannot stop the new recording |
| Phone calls and interruptions | `just_audio` pauses on interruption and when headphones are unplugged; the controller follows the engine state |
| Airplane mode | Assets only (`setAsset`); no streaming, network or runtime API |
| Correct audio when navigating | Each page binds its own dua ID; leaving a page stops only that page's recording |
| Sentence highlighting | Only from `segments` in the manifest (manual timing), never generated |

## 4. Dua page integration (S17)

The dua page shows:

- the category in the top bar;
- large Arabic text (30 pt, bundled Amiri font, line height 1.9 so diacritics are not clipped);
- the translation;
- "When it is said";
- expandable evidence;
- the recording section;
- "Related Hajj and Umrah steps";
- previous and next buttons.

It also has copy (Arabic text to the clipboard, with a confirmation) and bookmark actions. The bookmark is stored locally as `dua:<id>` (`BookmarksController`, key `bookmarks.v1`).

Saved duas appear in Bookmarks (S27b) under "All" and "Duas". Saving evidence and steps is not part of this phase.

The categories screen shows the 12 categories with counts. The list shows each dua's kind and, only when a recording exists, an audio mark. Step pages show the kind under each linked dua.

## 5. Tests

| File | Tests | Covers |
|---|---|---|
| `test/core/audio_controller_test.dart` | 11 | lazy engine; open; play, pause and resume; restart; seek clamp; speed and repeat; completion; interruption; single playback; close; load error |
| `test/content/dua_library_test.dart` | 19 | categories; excerpt rule; kinds; languages; step links; no rounds; prod hiding; audio manifest and folders; validator rules for duas and audio |
| `test/features/dua_library_screens_test.dart` | 16 | screens (listed below) |

The screen tests cover:

- categories, list and detail;
- evidence expansion;
- related steps;
- previous and next;
- copy;
- bookmarks, including after a restart;
- Arabic RTL with the translation hidden;
- English with the Arabic staying RTL;
- light and dark themes at 320 px with text scale 1.6, with no overflow;
- semantics and tap targets;
- production hiding;
- the player with a test recording (through a patched asset bundle and a fake engine): marks, play, highlighting, repeat, restart, interruption, stop on leave, next dua, and load error.

Existing tests were updated where Phase 11 changed behaviour:

- the 12 categories;
- the mosque dua's new category;
- the missing-recording notice replacing the disabled player;
- evidence behind an expandable header;
- `dua_tashreeq` on the Aqabah step.

Results:

| Command | Result |
|---|---|
| `dart format .` | applied |
| `flutter analyze` | no issues |
| `flutter test` | 359 passing (313 before Phase 11, plus 46 new) |
| `dart run tool/validate_content.dart` | 0 errors, 125 warnings |

## 6. Not verified

- Playback on a real Android or iOS device: there is no licensed file to play.
- Interruption behaviour on a device (phone call, other app audio): it relies on `just_audio`'s handling and was tested only through the fake engine.
- Background playback (screen off) is not configured. Recordings stop when their page closes.
