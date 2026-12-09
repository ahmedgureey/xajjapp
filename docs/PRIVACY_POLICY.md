# Privacy Policy — Hagaha Xajka iyo Cumrada

Draft (Phase 16, 2026-12-09; corrected in Phase 20, 2026-12-09). It describes the app as it is built today.
It is shown in the app (Settings → Privacy) in Somali, English and
Arabic. It has not been reviewed by a lawyer, and no contact address is
given because none has been provided by the project owner.

## Summary

The app works offline. It has no account, no server, no analytics, no
advertising and no location tracking. What you enter stays on your
phone.

## What the app does not do

- It does not connect to the internet. All guides, duas, evidence,
  illustrations and fonts are bundled in the app. There is no backend,
  database server or external API.
- It does not ask you to sign up or sign in.
- It does not collect, send or sell data about you. There are no
  analytics, crash-reporting or tracking libraries.
- It shows no advertising.
- It does not use GPS or ask for your location.

## What is stored on your phone

Using the platform's local key-value storage (`shared_preferences`):

| Data | Purpose |
|---|---|
| Language, theme, text size, accessibility and audio settings | to show the app the way you chose |
| Saved items (bookmarks): content ids and dates | your Saved list |
| Recent searches (up to 8) | quick repeat searches |
| Travel checklist ticks and items you added | your checklist |
| Learning progress and step-by-step guide sessions | to continue where you left off |
| Tawaf and Sa'i counts, counter sound / vibration | the counters |

The app itself never sends any of this anywhere.

**Phone backups (corrected in Phase 20).** The app does not switch off the
phone's own backup. If you have turned it on:

- Android: Auto Backup (Google account) and device-to-device transfer
  may include the app's stored settings and progress (`allowBackup` is
  not disabled in the manifest).
- iPhone: iCloud and computer backups include the app's stored
  preferences (UserDefaults).

Those copies are made by the phone's operating system under the phone
maker's terms, not by this app. Backups were left on so that progress is
not lost when you change phones.

## Deleting your data

- Settings → Data management: separate actions for search history,
  saved items, checklist, learning progress, ritual progress and
  settings. Each asks for confirmation.
- Uninstalling the app deletes all of it.

Bundled religious content cannot be deleted by these actions; it is part
of the app.

## Permissions

Checked in Phase 20 on the merged manifest of a release build
(`build/app/intermediates/merged_manifests/release`):

- No INTERNET permission and no location, camera, microphone, contacts
  or storage permission.
- `ACCESS_NETWORK_STATE` is added by the audio library (AndroidX Media3,
  used by just_audio). It only lets the library check whether a network
  exists; the app makes no network connection. It is a normal,
  non-dangerous permission and the user is not asked for it.
- `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` is a signature-level
  permission that AndroidX adds for the app's own use.

Debug and profile builds add INTERNET for the Flutter development tools
only. The iOS app declares no permission usage descriptions.

## Changes

If the app ever starts using the internet or new kinds of data, this
policy will be updated before that version is released.
