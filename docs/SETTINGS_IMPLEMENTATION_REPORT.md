# Settings Implementation Report (Phase 16)

Status: implemented and tested with automated tests. Not tested on an
Android or iOS device.

## Settings screen (S28)

All changes apply at once and are saved on the device. The screen reuses
the design system (AppListCard, SectionHeader, LanguageSelector,
AppSegmentedControl, InfoNote, the shared confirm dialog). The only new
widget is `SettingsSwitch`, a SwitchListTile with an icon. Every row has
its own icon (`AppIcons`, Material outlined, no emoji).

| Section | Controls |
|---|---|
| Luqadda (Language) | Soomaali, English, العربية (Phase 04 selector) |
| Muuqaalka (Appearance) | Light, Dark, System; text size: small, default, large, extra large, with a live preview (Somali / UI-language sentence and an Arabic sample with diacritics at religious-text size) |
| Codka (Audio) | playback speed 0.75× / 1× / 1.25× / 1.5×; repeat; volume 0–100 %; note "audio never starts by itself"; counter sound (off by default); counter vibration |
| Gaarsiinta (Accessibility) | larger text, high contrast, reduce motion, enhanced readability |
| Maaraynta xogta (Data) | six separate actions, each with explanation and confirmation |
| Ku saabsan (About) | About, religious sources, content verification, privacy policy, audio / illustrations / fonts, open-source licences |

## Language

- Somali stays the default. Switching rebuilds the app in the new
  language immediately; the choice is stored and restored at start
  (before the first frame).
- Arabic switches the whole UI to RTL (tested). Illustrations and
  physical directions are not mirrored: they were never wrapped in
  directional widgets (Phase 09), and nothing in this phase changes that.
- Switching language keeps an open guide session (tested): the session
  is stored by id and is independent of the UI language.

## Theme

- Light, Dark and System (follows the phone, tested by changing the
  platform brightness). Applies immediately, stored.
- All colours come from `AppPalette`; no screen uses hardcoded theme
  colours. High contrast is a palette variant, not a new theme.

## Text size

| Option | Factor |
|---|---|
| Small | 0.9 |
| Default | 1.0 |
| Large | 1.15 |
| Extra large | 1.3 |

The factor multiplies the phone's own text scale (so system
accessibility sizes are kept), capped at 2.0, the scale every screen is
tested at (`screens_overflow_test`: 3 languages × 2 themes × up to 200 %
on 320×568). Arabic religious text uses its own larger style and grows
with the same scale; diacritics are part of the text and are never
removed (the preview test checks the exact string). Content scrolls
naturally (AppScrollPage). "Larger text" in Accessibility is a shortcut
for Large / Default.

## Audio

Settings hold the default speed, repeat and volume. `bootstrap` applies
them to the `AudioController` and re-applies on every change; the player
uses them for every recording it opens. `applyPreferences` never calls
play (tested), and nothing in the app starts a dua recording without a
tap. The speed and repeat buttons on the player still work for the
current session. Volume is new in the `AudioEngine` interface
(`just_audio` `setVolume`), relative to the phone volume.

No dua recordings are bundled yet (`audio_manifest.json` has 0 records),
so the audio settings cannot be heard in this build.

Counter sound and vibration stay in `counters.v1` (Phase 13); Settings
edits them there, so the counter screen and Settings always agree.
Sound stays off by default.

## Accessibility preferences

- **High contrast:** stronger secondary text, borders, unselected
  navigation and accent text, darker background in dark mode; brand
  green and gold unchanged. The phone's own high-contrast setting uses
  the same palette (`highContrastTheme`). Text reaches at least 7:1
  (WCAG AAA) on background and surface in both themes (tested).
- **Reduce motion:** page transitions become instant,
  `MediaQuery.disableAnimations` is set, and the theme change has no
  animation. The phone's "remove animations" setting has the same effect
  and the screen says so. Ink feedback on taps is kept (essential
  feedback). The app has no flashing effects.
- **Enhanced readability:** line height ×1.15 and secondary text in the
  primary text colour.

## Data management

| Action | Removes | Keeps |
|---|---|---|
| Clear search history | recent searches | everything else |
| Clear bookmarks | saved items | the content itself |
| Reset travel checklist | ticks | custom items |
| Reset learning progress | viewed / studied steps, reading position | guide sessions |
| Reset ritual progress | all guide sessions (open and finished), Tawaf and Sa'i counts | learning progress, counter feedback |
| Restore default settings | appearance, text size, accessibility, audio, counter feedback | language, onboarding, all user data |

Every action shows what it removes and asks for confirmation ("This
cannot be undone" for deletions); cancel changes nothing (tested). Each
action is tested to clear only its own data. No action touches the
bundled content: it is read-only in the app bundle.

## Storage (settings.v1, schema 2)

Fields: locale, theme, onboarded, textSize, highContrast, reduceMotion,
readable, audioSpeed, audioRepeat, audioVolume, and `v: 2`.

- Defaults for every field; invalid values fall back field by field.
- Schema 1 (Phase 04) is read without loss and written as schema 2 on
  the next change (tested).
- A value from a newer app version (`v > 2`) is used and never
  overwritten (tested).
- Read synchronously before the first frame, so restart and update
  restore language, theme and text size with no flash.

See CONTENT_MODEL.md §10.

## About pages

- **S30 About:** app name, purpose, app version (`AppInfo`, kept equal to
  pubspec.yaml by a test: 0.1.0+1), content version and channel, the
  draft status, links.
- **S30b Religious sources:** the records of `religious_sources.json`
  with their review label. Production hides them while they are drafts.
- **S31 Content verification:** counts read from the data (development
  content: approved 0 of all records; reviewers recorded: 0), the draft
  statement and the approval process. No reviewer names are invented.
- **S30d Privacy policy:** see PRIVACY_POLICY.md.
- **S30c Audio, illustrations and fonts:** read from the data: 41
  original vector illustrations (licence and rights holder as recorded),
  "no dua recordings included yet", and the two SIL OFL 1.1 fonts.
- **Open-source licences:** Flutter's `LicensePage` (packages and the
  registered font licences).

No developer contact, reviewer names or licence details were invented:
none were provided, so none are shown.

## Remaining blockers

- No real-device run: TalkBack, VoiceOver, haptics, the volume control
  and system accessibility settings were not tested on hardware.
- No dua recordings to exercise the audio defaults.
- Contact details and reviewer information for About / verification
  must come from the project owner.
