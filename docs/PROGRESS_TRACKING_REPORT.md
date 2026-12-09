# Progress Tracking Report (Phase 14)

Status: implemented. All religious content it reads is still draft and
hidden in production. No new ruling, verse, hadith or dua was written.

## What was built

| Requirement | Implementation |
|---|---|
| Independent tracking for Tamattu', Qiraan, Ifraad, Umrah | `GuideSessionController` (schema 2): one open session per ritual, plus finished history |
| Total / completed / remaining steps, percentage | `RitualProgress.of(content, session)`: computed from the guide's current steps, never stored |
| Current step, last visited step | `GuideSession.stepId` (the last step visited in Guided Mode) |
| Current ritual session | `GuideSessionController.session` / `currentId` |
| Mark and unmark by hand | Guided step page (Phase 12) and S22b "Mark steps" |
| Dashboard | S22 `/tools/progress` |
| Continue where you left off | Home "Continue" card: ritual, current step, percent; one tap resumes |
| Learning vs Guided | `lessons` (viewed / studied) kept apart from guide sessions |
| Counter integration | Counts shown per counted step; kept in history at finish |
| Sessions, history, reset | Unique ids, finished sessions kept (max 50), reset and delete with confirmation |

## Progress calculation

Steps come from `content.stepsOf(ritual)`. Each step gets a `StepNeed`
read from content only:

| Need | Source | Counted |
|---|---|---|
| conditional | the step has a `condition` text (e.g. Sa'i early / late, day 13) | only once marked done (it applies to this pilgrim) |
| optional | every visible ruling position is `sunnah` or `mubah` | yes, unless the pilgrim marks "Not doing" |
| required | any visible position is rukn, wajib, shart (or haram) | always; "Not doing" is refused, even if stored |
| unclassified | no visible ruling (e.g. Hajj preparation, or production) | always |

From the draft rulings this makes these steps optional: `umrah_prep`,
`umrah_arrival`, `tamattu_makkah_stay`, `tamattu_mina8`, `qiran_mina8`,
`ifrad_mina8`, `ifrad_sacrifice`. Steps where schools differ (e.g. Tawaf
al-Qudum, sunnah/wajib; Farewell Tawaf, wajib/sunnah) count as required,
so the app never tells anyone a disputed step may be dropped.

- `percent` = completed applicable / applicable, rounded; it shows 100
  only when nothing is left.
- Completed ids no longer in the guide (content update) are ignored in
  the numbers but kept in storage.
- Any step order is allowed; marking does not depend on order.

## Sessions

- `start(ritual)`: resumes that ritual's open session if there is one;
  otherwise creates a new one with a unique id (`umrah-<time36>`).
  Another ritual's active session is paused, never deleted. The
  "change ritual" dialog now says the other guide is kept.
- `finish()`: status completed, `finishedAt`, and the ritual's counter
  counts copied into the session. Reaching 100% does not finish anything.
- The end screen can reopen a finished session (Phase 12 behaviour) only
  if its ritual has no other open session.
- Reset (S22, Guided hub) deletes only the current session; delete (S22
  history) deletes one finished session. Both ask first.

## Learning progress

- Opening a step in Learning Mode records it as viewed.
- "Calaamadee inaan bartay" (Mark as studied) on the step page is the
  explicit action; it toggles.
- S22 shows "n / N studied · m viewed" and the last studied step, under a
  note that learning never counts as performing the rites. Nothing in
  Learning Mode changes a guide session (tested).

## Counter integration

- S22 lists the counted steps of the current ritual with their status;
  each opens its own counter session.
- Counters stay independent. 7/7 marks nothing (tested again here).
- A new session of a ritual that was finished before clears that
  ritual's counts last changed at or before the finish, so a second
  Umrah starts at 0/7; the old counts remain in the history entry.
  Counts made after the finish (e.g. counted before starting the guide)
  are kept.

## Religious limitations

- "Optional" and "conditional" come from draft rulings and draft guide
  text. Until a qualified reviewer approves them, they are labelled draft
  ("Sunno ama bannaan (qabyo)"). In production none of this is visible.
- There is no madhhab setting, so a step is optional only when all
  schools in the draft agree.
- The app never says a Hajj or Umrah is valid or accepted; the S22 note
  says so explicitly, also for 100%.
- Special-circumstance exceptions (e.g. menstruation and the Farewell
  Tawaf) are not modelled as "Not doing" options; they stay in the
  special-circumstances guidance. This is a remaining gap.

## Remaining blockers

- Content review by a qualified scholar (all phases).
- No on-device test (see PROGRESS_TEST_REPORT.md).
