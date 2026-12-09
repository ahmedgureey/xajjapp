# Audio Recording Guidelines (Phase 11)

These rules apply to every recitation bundled in the app. A recording that does not meet them is not added.

## 1. Permission

- **Use only human recordings with a written licence or permission** from the reciter or rights holder, covering bundling in an offline mobile app and distribution through app stores.
- Record the licence type, the holder and a reference to where the signed permission is kept (`license.type`, `license.holder`, `license.permission`). The validator blocks approval and production without all three.
- Do not download recordings from websites, streaming services or other apps without permission, even where they are free to listen to.
- **No synthetic or AI-generated recitation** without the project owner's explicit approval. Text-to-speech must never be presented as a sheikh's recitation.

## 2. Matching the text

- Each file recites **exactly the Arabic text of one dua record**, from its first word to its last, with nothing added: no introduction, no translation, no repetition unless the text itself repeats.
- The Arabic reviewer listens to the whole file against the on-screen text and confirms it matches before the record is approved. This approval goes into the audio record's `review.approvals`.
- If the recording follows a different wording or reading, either the recording is not used or the text is changed through the normal content review (never the other way round, silently).

## 3. Sentence timestamps (optional highlighting)

- `segments` are added **only from manual timing by a person** listening to the file, each with `startMs`/`endMs` in the audio and `start`/`end` as UTF-16 offsets in the dua's Arabic text.
- Never generate timestamps automatically (forced alignment, speech recognition, or even spacing) for display. Leave `segments` empty if no verified timing exists; the text is then shown without highlighting.
- The reviewer checks the highlighting in the app at normal and 0.75× speed.

## 4. Technical format

| Item | Requirement |
|---|---|
| Container | `.m4a` (AAC-LC) preferred, `.mp3` accepted |
| Bitrate | 64–96 kbps mono for speech, to keep the app small |
| Sample rate | 44.1 or 48 kHz |
| Loudness | about −16 LUFS integrated, true peak below −1 dBTP, consistent across files |
| Silence | at most 0.5 s at the start and end |
| Noise | no background music, echo effects or clipping |
| File name | `<duaId>.m4a` in the folder planned in `audio_manifest.json` |

## 5. Review record

Each audio record needs a `review` with the Arabic reviewer's match check and the licence check, a revision history, and the status `approved` only after both. Unapproved recordings are hidden in production like any unapproved content.
