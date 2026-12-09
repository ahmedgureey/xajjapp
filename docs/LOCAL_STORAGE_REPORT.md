# Local Storage Report (Phase 14)

Storage is the existing `PreferencesStore` (shared_preferences; one JSON
object per key). No database, backend, account, analytics, tracking,
external API or network access was added.

## Keys

| Key | Owner | Schema | Contents |
|---|---|---|---|
| `settings.v1` | SettingsController | 1 | language, theme, onboarding |
| `guided.v1` | GuideSessionController | **2** (Phase 14) | mode, currentId, sessions, learning position, lessons |
| `guided.v1.backup` | GuideSessionController | 1 | copy of Phase 12 data, written once before migration |
| `progress.v1` | GuideSessionController | 1 | mirror of each ritual's open session (completed ids) |
| `counters.v1` | CounterController | 1 | feedback settings, one session per counted step |
| `checklist.v1` | ChecklistController | 1 | checked ids, custom items, hideCompleted |
| `bookmarks.v1` | BookmarksController | 1 | saved items |

Full JSON shapes: docs/CONTENT_MODEL.md §10.

### Required fields (brief §11)

| Field | Where |
|---|---|
| Session ID | `guided.v1.sessions[].id` |
| Ritual type | `sessions[].ritual` |
| Current mode | `guided.v1.mode` |
| Current step ID | `sessions[].stepId` |
| Completed step IDs | `sessions[].completed` |
| Counter session references | counter ids `tawaf:<stepId>` / `sai:<stepId>` derive from the step ids; at finish `sessions[].counters` keeps id → count |
| Checklist states, custom items | `checklist.v1.checked`, `checklist.v1.custom` |
| Created / updated timestamps | `sessions[].startedAt`, `updatedAt`, `finishedAt` |
| Session status | `sessions[].status` |
| Schema version | `v` in every key |

## Safety

- **Safe writes:** every Phase 13–14 write goes through `safeWrite`. A
  failing write is logged and reported as `false`; the controller keeps
  its in-memory state and the next change writes everything again (tested
  with a store that always throws). shared_preferences replaces a key's
  value in one operation, so a value is never half written.
- **Validation on read:** unknown rituals, empty ids, duplicate ids,
  wrong types, negative counts and non-string list entries are dropped.
  Two open sessions of one ritual: the extra one is kept as history.
  Damaged JSON reads as empty (NFR-DATA-01).
- **Migration:** `guided.v1` schema 1 (Phase 12) → 2 on load. The session
  gets an id, keeps its ritual, step, completed steps and status; the
  learning position is kept; the old value is copied to
  `guided.v1.backup` once. Tested with real Phase 12 data and with every
  Phase 12 widget test, which seed schema 1.
- **Newer data:** a `guided.v1` with `v` above 2 (written by a newer app,
  then downgraded) is read where possible and never overwritten; S22
  says so.
- **Content updates:** progress uses stable step ids. Ids missing from a
  new guide version are ignored in the numbers and kept in storage.
- **History size:** at most 50 finished sessions.

## Not done

- Storage was not tested on Android/iOS hardware, nor through a real app
  update from the Phase 12 build. The migration is covered by unit and
  widget tests only.
