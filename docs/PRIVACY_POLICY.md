# Privacy Policy — Hagaha Xajka iyo Cumrada

Draft (Phase 16, 2026-12-09). It describes the app as it is built today.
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

Nothing in this table leaves the device.

## Deleting your data

- Settings → Data management: separate actions for search history,
  saved items, checklist, learning progress, ritual progress and
  settings. Each asks for confirmation.
- Uninstalling the app deletes all of it.

Bundled religious content cannot be deleted by these actions; it is part
of the app.

## Permissions

The release build declares no internet or location permission in the
app's own Android manifest (debug and profile builds add internet access
for Flutter development tools only). The final merged manifest of a
release build has not yet been inspected; this must be checked before
publishing.

## Changes

If the app ever starts using the internet or new kinds of data, this
policy will be updated before that version is released.
