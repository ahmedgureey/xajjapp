# Bookmarks Implementation Report (Phase 15)

## What can be saved

| Content | Key | Bookmark button |
|---|---|---|
| Hajj and Umrah steps | `step:<id>` | S10 top bar, Guided Mode (S13) top bar, search results |
| Step rulings | `ruling:<id>` | ruling section of S10, search results |
| Duas and adhkar | `dua:<id>` | S17 top bar (Phase 11), search results |
| Quran verses and hadith | `evidence:<id>` | every evidence card (EvidenceView), S11 top bar, search results |
| Men's / women's guidance, prohibitions, fidya, special circumstances | `topic:<id>` | S24b top bar (was "coming soon"), search results |
| Common mistakes | `mistake:<id>` | S25b top bar, search results |

All buttons use the shared `BookmarkButton`: outlined bookmark when not
saved, filled gold when saved, tooltip "Kaydi" / "Ka saar kaydka", short
confirmation. Every button listens to the same `BookmarksController`, so
a change shows on every screen at once (tested between search, Saved,
step and ruling). Saving a step in Guided Mode does not change the
guide's progress.

## Functions

| Requirement | Implementation |
|---|---|
| Add / remove / toggle | `add`, `remove`, `toggle` |
| No duplicates | `add` ignores a saved key; duplicates in storage are dropped on load |
| View all saved content | S27b |
| Filter by category | the same seven filters as search |
| Search within saved items | the search engine run over the saved records only |
| Sort | recently saved (default) or title |
| Clear all | after confirmation |
| Saved count | "n saved items" (live region) |
| Remove | button on each card |
| Empty state | explains how to save |
| Unavailable items | hidden, counted in a notice, removable in one tap |

## Saved screen (S27b)

Cards reuse the search result card: category icon, title, type and
category, short description, draft label (development build), remove
button. A card opens its content.

## Content protection

- Bookmarks store keys only, never text. The title and description shown
  are read from the current content each time.
- A bookmark whose record is not visible in this build (removed, changed,
  or not approved) is not shown. It stays stored until the user removes
  it, so a later approved version brings it back. In production every
  saved item is hidden this way until content is approved.

## Storage

See LOCAL_STORAGE_REPORT.md (Phase 14) and CONTENT_MODEL.md §10:
`bookmarks.v1` schema 2 holds id, type, contentId and addedAt, with
migration from the Phase 11 schema and a one-time backup.
