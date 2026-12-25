# Hagaha Xajka iyo Cumrada — Screen Flow

| | |
|---|---|
| Document | SCREEN_FLOW.md |
| Phase | 01 — Audit & Planning |
| Status | Draft, awaiting approval |
| Related | [REQUIREMENTS.md](REQUIREMENTS.md) · [CONTENT_MODEL.md](CONTENT_MODEL.md) |

Somali labels are placeholders for the language reviewer. Screen IDs (`S01`…) are used in code (route names), tests and the roadmap.

---

## 1. Navigation model

- **Root:** `MaterialApp.router` with `go_router`.
- **Shell:** a `StatefulShellRoute` with 4 tabs (changed from 5 in Phase 03, see §1.1). Each tab keeps its own back stack, so switching tabs does not lose your place.
- **Full-screen routes** (outside the shell, no bottom bar): every non-tab screen — guides, duas, tools, counters, onboarding, Guided Mode, illustration viewer. Search is now a tab (Phase 03). These are the "focus" screens, and a big bottom bar would distract or invite mis-taps there.
- **Back behaviour:** Back always goes one level up inside the current tab. Back on a tab root goes to Home. Back on Home exits the app (Android). Active counters and Guided Mode ask "Leave? Your progress is saved." before leaving.
- **Deep links:** none from outside (offline app). Internal links between content use the same routes (`/step/:id`, `/dua/:id`, `/ref/:id`, `/topic/:id`).

### 1.1 Bottom tabs

> **Changed in Phase 03 (approved 2026-12-08).** The official UI reference (`docs/design/reference_ui_showcase.png`) shows **4** tabs, not the 5 planned in Phase 01. The app now follows the reference. Guides, Duas and Tools are reached from tiles on Home and open as full-screen pages with a back button. The "More" hub (S27) is removed; About, Sources, Licences and Reviewers move under Settings. See `DESIGN_SYSTEM.md` §10.

| # | Tab | Somali | Icon | Root screen |
|---|---|---|---|---|
| 1 | Home | Hoyga | home_outlined | S04 |
| 2 | Search | Raadi | search | S26 |
| 3 | Saved | Kaydi | bookmark_border | S27b |
| 4 | Settings | Dejin | settings_outlined | S28 |

<details><summary>Phase 01 plan (superseded)</summary>

| # | Tab | Somali (placeholder) | Icon | Root screen |
|---|---|---|---|---|
| 1 | Home | Hoyga | home | S04 |
| 2 | Guides | Hagaha | menu_book | S05 |
| 3 | Duas | Ducooyinka | volunteer_activism | S15 |
| 4 | Tools | Qalabka | touch_app | S18 |
| 5 | More | Wax kale | more_horiz | S27 |

</details>

---

## 2. Navigation hierarchy

> **Phase 03 note.** The tree below is the Phase 01 plan. With the 4-tab nav (§1.1), branches 2 Guides, 3 Duas and 4 Tools hang off Home tiles as full-screen pages instead of tabs; Search is tab 2, Bookmarks tab 3, Settings tab 4 (with About, Sources, Licences, Reviewers under it). Screen IDs and content are unchanged.

```
App start
└─ S01 Splash (native launch colour + one Flutter frame with logo and name; no delay)
   ├─ [first launch] S02 Language ─▶ S03 Profile (optional) ─▶ S03b Welcome ─▶ S04
   └─ [returning]    S04 Home

Shell (bottom tabs)
├─ 1 Home ─ S04
│   ├─ Continue card ─▶ S13 Guided session  |  S10 Step detail
│   ├─ Tile Umrah ─▶ S06
│   ├─ Tile Hajj ─▶ S07
│   ├─ Tile Tawaf counter ─▶ S19
│   ├─ Tile Sa'i counter ─▶ S20
│   ├─ Tile Duas ─▶ tab 3
│   ├─ Tile Checklist ─▶ S21
│   └─ Search ─▶ S26
│
├─ 2 Guides ─ S05 Guides hub
│   ├─ S06 Umrah overview ─▶ S10 Step detail ─▶ S11 Reference | S12 Illustration | S17 Dua
│   │                    └─▶ "Start guided" ─▶ S13
│   ├─ S07 Hajj types (pick + compare)
│   │   ├─ S07b Compare types
│   │   ├─ S07c Which type is for me? (helper)
│   │   └─ S08 Hajj overview (type = tamattu | qiran | ifrad)
│   │       ├─ S09 Day timeline (8–13 Dhul-Hijjah) ─▶ S09b Day detail ─▶ S10
│   │       └─ "Start guided" ─▶ S13 (whole Hajj or one day)
│   ├─ S23 Men & women guidance ─▶ S24b Topic detail
│   ├─ S24 Special circumstances ─▶ S24b Topic detail
│   ├─ S25 Common mistakes ─▶ S25b Mistake detail ─▶ S10 (related step)
│   └─ S32 Glossary
│
├─ 3 Duas ─ S15 Dua categories
│   └─ S16 Dua list (category) ─▶ S17 Dua detail (+ audio)
│
├─ 4 Tools ─ S18 Tools hub
│   ├─ S19 Tawaf counter
│   ├─ S20 Sa'i counter
│   ├─ S21 Travel checklist ─▶ S21b Add/edit item
│   ├─ S22 My progress ─▶ S10
│   └─ S33 Emergency info (S)
│
└─ 5 More ─ S27 More hub
    ├─ S27b Bookmarks ─▶ (any content screen)
    ├─ S28 Settings
    │   ├─ S28b Language
    │   ├─ S29 Text size & accessibility
    │   └─ S28c Profile (gender, Hajj type)
    ├─ S30 About
    ├─ S30b Sources & methodology
    ├─ S31 Reviewers & approval
    └─ S30c Licences

Full-screen routes
├─ S12 Illustration viewer
├─ S13 Guided session  ─▶ S14 Guided completion
├─ S19 / S20 Counters (also reachable inside S13)
└─ S26 Search
```

---

## 3. Screen inventory

| ID | Screen | Route | Purpose | Key components | Reqs |
|---|---|---|---|---|---|
| S01 | Splash | `/splash` | Native launch colour, then one Flutter frame with logo and name; moves on right after the first frame (no delay) | native launch assets | NFR-PERF-01 |
| S02 | Choose language | `/onboarding/language` | 3 big buttons, each in its own language and script: "Soomaali", "English", "العربية" | BigActionButton | FR-ONB-01 |
| S03 | Profile (optional) | `/onboarding/profile` | Man / Woman / Show both; planned Hajj type or "Not sure"; Skip | choice cards | FR-GEN-01 |
| S03b | Welcome | `/onboarding/welcome` | 3 short points: offline, Learning vs Guided, text size; "Start" | — | FR-ONB-01 |
| S04 | Home | `/` | Continue card, 6 shortcut tiles, search | NavTile, Continue card | FR-NAV-02/03 |
| S05 | Guides hub | `/guides` | **Removed** (owner's request: it only repeated Home's "Continue reading"). The path redirects to Home. | — | FR-NAV |
| S06 | Umrah overview | `/guides/umrah` | Short intro, ordered list of steps with ruling badges and done state, "Start guided" | StepCard, BigActionButton | FR-UMR-01 |
| S07 | Hajj types | `/guides/hajj` | 3 cards (Tamattu', Qiraan, Ifraad), each with a one-line summary; "Compare" and "Which is for me?" | NavTile | FR-HAJ-01/02 |
| S07b | Compare types | `/guides/hajj/compare` | Side-by-side table, in rows (mobile friendly, not a wide grid) | comparison rows | FR-HAJ-02 |
| S07c | Which type? | `/guides/hajj/helper` | 2–3 yes/no questions ➝ a suggested type with explanation; content needs approval | question cards | U-04 |
| S08 | Hajj overview | `/guides/hajj/:type` | Intro to that type; preparation; day timeline entry; Tawaf al-Wada'; "Start guided" | StepCard | FR-HAJ-01/06 |
| S09 | Day timeline | `/guides/hajj/:type/days` | 6 days, each with its name (Yawm al-Tarwiyah …), place and main actions | timeline list | FR-HAJ-03 |
| S09b | Day detail | `/guides/hajj/:type/days/:day` | Steps for that day, in order; whether the order may change (Nahr day) | StepCard | FR-HAJ-07 |
| S10 | Step detail | `/step/:id` | The core content screen (see §4) | RulingBadge, IllustrationView, AudienceSection, DuaCard, EvidencePanel, ScholarlyDifferenceNote | FR-HAJ-04 |
| S11 | Reference detail | `/ref/:id` | One evidence record in the shared EvidenceView (Arabic, translation, reference, grading), bookmark, related steps; "not available" state with remove-bookmark (Phase 15) | EvidenceView | FR-REF |
| S12 | Illustration viewer | `/illustration/:id` | Full screen, pinch-zoom, caption, alt text | InteractiveViewer | FR-ILL-04 |
| S13a | Guided mode hub | `/guided` | Open guide (continue / resume / reset) and the four rituals: Tamattu', Qiraan, Ifraad, Umrah (Phase 12) | GuideSessionCard | FR-MOD-02 |
| S13b | Review before starting | `/guided/:ritual/review` | The chosen ritual's own steps in order; "Start guide"; confirmation before replacing another open guide | — | FR-MOD-02 |
| S13 | Guided step | `/guided/:ritual` | One step: ritual, step N of M, progress, day and place, illustration, short actions, condition, warnings, order note, supplications; detail and evidence collapsed; fixed bar with "Mark as completed", previous, next / finish; step list; menu: learning mode, pause, exit, reset. Counter slot only on Tawaf / Sa'i steps, empty until Phase 13 | GuidedCounterSlot | FR-MOD-02/03 |
| S13c | End of the guide | `/guided/:ritual/complete` | Steps not marked (each opens in the guide); plain statement that the app cannot judge validity or acceptance; mistakes and special circumstances; Home | — | FR-MOD-05 |
| S15 | Dua categories | `/duas` | Situations (ihram, Tawaf, Safa–Marwa, Arafah, …) | NavTile | FR-DUA-01 |
| S16 | Dua list | `/duas/c/:category` | Dua cards with origin tag (ma'thur / general) and audio icon | DuaCard (compact) | FR-DUA-02/03 |
| S17 | Dua detail | `/dua/:id` | Large Arabic, transliteration, translation, when, how many times, source, audio player, repeat | DuaCard, AudioPlayerBar | FR-DUA-02/04 |
| S18 | Tools hub | `/tools` | **Removed** (owner's request: it repeated Home). The path redirects to Home; My progress is opened from Search. | — | — |
| S19 | Tawaf counter | `/tools/tawaf?step=<id>` · `?practice=1` · `?ritual=<id>` · `?choose=1` | Tawaf/Sa'i tabs, session line with Change, ring "3 / 7", large +, −, Undo, Reset (confirmed), Black Stone start/end, ill_tawaf_top_view, unsure-of-count link, explicit "mark step" in a guide. No per-circuit dua. S19c chooses the step when none is known | CounterRing | FR-CNT |
| S20 | Sa'i counter | `/tools/sai` (same query) | As S19 plus the direction: "Passage 3: Safa → Marwah", position, Safa–Marwah track (never mirrored), 7 passage chips, ill_sai_passages. S20c chooses the step | CounterRing, SaiTrack | FR-CNT-02 |
| S21 | Travel checklist | `/tools/checklist` | Progress ring and "n of N ready", official-requirements and practical-vs-religious notes, link to Ihram prohibitions, category filter chips, hide completed, checkbox rows (official / Ihram tags), add / edit / delete own items (dialog), reset with confirmation (Phase 14) | CheckboxListTile, ProgressRing | FR-PRG-03 |
| S21b | Add/edit item | dialog on S21 (no route) | Text field, category; delete from the item menu with confirmation | form | FR-PRG-04 |
| S22 | My progress | `/tools/progress` | Current session: ritual, status, ring %, marked / remaining, current step, Continue, Mark steps, Reset (confirm); its Tawaf/Sa'i counts; other open sessions; Learning progress (separate); finished history with delete (confirm); no-validity note (Phase 14) | ProgressRing, AppListCard | FR-PRG-01 |
| S22b | Mark steps | `/tools/progress/steps` | Checkbox per step of the current session, grouped by section; optional (all positions sunnah/mubah) and conditional steps can be marked "Not doing" | CheckboxListTile | FR-PRG-01 |
| S23 | Men & women guidance | `/guides/audience` | Two sections (Men, Women) listing topics | NavTile | FR-GEN-03 |
| S24 | Special circumstances | `/guides/special` | List of topics, grouped (health, women, mistakes in rites, crowds) | NavTile | FR-SPC-01 |
| S24b | Topic detail | `/topic/:id` | Ruling, explanation, evidence, scholars' difference, "ask a scholar" note | EvidencePanel | FR-SPC-02 |
| S25 | Common mistakes | `/guides/mistakes` | List: mistake ➝ correct practice | — | FR-SPC-03 |
| S25b | Common mistake | `/mistake/:id` | One MistakeCard, bookmark, related steps (Phase 15; opened from search and Saved) | MistakeCard | FR-SPC-03 |
| S25b | Mistake detail | `/mistake/:id` | The mistake, why, the correct practice, evidence, link to the step | EvidencePanel | FR-SPC-03 |
| S26 | Search | `/search` (tab 2) | Debounced field with clear, filters (Dhammaan, Xaj, Cumro, Ducooyin, Daliillo, Axkaam, Xaaladaha gaarka ah), recent searches (remove, clear with confirm), suggested terms, result count, ranked results: icon, highlighted title, type · category, preview, bookmark; no-results state (Phase 15) | SearchResultCard | FR-SRC |
| ~~S27~~ | ~~More hub~~ (removed in Phase 03) | — | Bookmarks, Settings, About, Sources, Reviewers, Licences | NavTile | — |
| S27b | Bookmarks | `/bookmarks` (tab 3) | Count, clear all (confirm), unavailable-items notice with remove, search within, category filters, sort recent / title, cards with remove; empty state (Phase 15) | SearchResultCard | FR-SRC-05 |
| S28 | Settings | `/settings` (tab 4) | Phase 16: Language; Appearance (Light / Dark / System, text size with Somali + Arabic preview); Audio (speed, repeat, volume, counter sound and vibration); Accessibility (larger text, high contrast, reduce motion, enhanced readability); Data management (six separate confirmed actions); About links | AppListCard, SettingsSwitch | FR-SET |
| S28b | Language | `/settings/language` | Same as S02 | — | FR-SET-01 |
| S28c | Profile | `/settings/profile` | Same as S03 | — | FR-SET-04 |
| S29 | Text size & accessibility | (inside S28 since Phase 16) | Four sizes with live preview (Somali + Arabic sample), reduce motion, high contrast, readability | — | FR-SET-03 |
| S30 | About | `/settings/about` | Name, purpose, app version, content version, verification state, links to sources, privacy, credits (no contact details: none were provided) | — | FR-SET-08 |
| S30b | Sources & methodology | `/settings/sources` | Sources from religious_sources.json with review label (visibility rules apply) | — | FR-REF-06 |
| S30c | Licences | `/settings/licences` | Illustration, audio and font credits read from the data; open-source licences via `LicensePage` from S28 | `LicensePage` | — |
| S31 | Reviewers & approval | `/settings/reviewers` | Real counts from the data (approved of total, reviewers recorded), draft statement, approval process; no names unless recorded | — | RC-01 |
| S32 | Glossary | `/guides/glossary` | A–Z of terms in 3 languages with short definitions | — | FR-SRC-03 |
| S33 | Emergency info | `/tools/emergency` | Emergency numbers (to be checked), group leader name and phone (entered by the user, stored locally) | — | FR-SPC-04 |

---

## 4. Step detail (S10) layout

The order is fixed, so users always know where to look:

```
┌──────────────────────────────────────┐
│ ←  Dawaafka Cumrada            ☆  🔍 │  App bar: back, bookmark, search
├──────────────────────────────────────┤
│ [Rukun ▣]  [Khilaaf culimo ⚖]        │  RulingBadge + difference marker
│                                      │
│ Step 5 of 12 · Masjid al-Haram       │  position, place
│                                      │
│ ┌──────────────────────────────────┐ │
│ │      illustration (SVG)          │ │  tap ➝ S12
│ │  Ka'bah ⟲ arrows, start line     │ │
│ └──────────────────────────────────┘ │
│                                      │
│ 1. …                                 │  Numbered instructions (all)
│ 2. …                                 │
│ ▸ Men only:  …                       │  AudienceSection (collapsed if the
│ ▸ Women only: …                      │  profile is set to the other group)
│                                      │
│ ┌ Dua ───────────────────────── ▶ ┐  │  DuaCard + audio
│ └─────────────────────────────────┘  │
│                                      │
│ ▸ Evidence / Daliil (3)              │  EvidencePanel (collapsed)
│ ▸ Scholars differ                    │  ScholarlyDifferenceNote (if flagged)
│ ▸ Common mistakes (2)                │  links ➝ S25b
│                                      │
│ [   ✓ Mark as done   ]               │  only in Learning Mode with progress
│ ◀ Previous           Next ▶          │  sequential navigation
└──────────────────────────────────────┘
```

In RTL (Arabic) the whole layout mirrors **except** the illustration, which keeps its true physical orientation (REQUIREMENTS T-04).

---

## 5. Guided session state machine (S13)

```
        S13b review ─ "Start guide" ─▶ start(ritual)
                   │
                   ▼
   ┌──────────── ACTIVE, at step i ◀─────────────────────────┐
   │   previous / next / step list ─▶ step j (any order)     │
   │   "Mark as completed" ─▶ toggle step i (pilgrim only)   │
   │   last step: "Finish guide" ─▶ COMPLETED ─▶ S13c ──────┘ (open a step: ACTIVE again)
   │
   ├─ menu: Pause ─▶ PAUSED (position kept) ─▶ S13a / Home "Continue" ─▶ ACTIVE
   ├─ menu: Exit  ─▶ Home (guide kept as it is)
   └─ Reset (confirmation) ─▶ no guide
```

Phase 12 rules:
- Moving between steps never marks a step. Only the "Mark as completed" tap does; it is undone by tapping again. Nothing is marked from screen visits, audio, time or location.
- The position is saved after every change (`guided.v1`, docs/CONTENT_MODEL.md §10); completed steps are mirrored into `progress.v1`.
- One guide at a time. Starting another ritual asks for confirmation and removes the old guide's marks.
- Finishing records only that the guide was closed. S13c says the app cannot judge whether a Hajj or Umrah is valid or accepted.
- Counter steps (Tawaf, Sa'i) have an integration slot (`GuidedCounterSlot`) that shows nothing until Phase 13.

---

## 6. User journeys

### J1 — First launch, elderly Somali speaker
1. Opens the app ➝ S02, taps "Soomaali".
2. S03: taps "Nin" (man), "Tamattu'" ➝ S03b ➝ "Bilow".
3. S04 Home: large tiles in Somali. Taps the Text size hint ➝ S29 ➝ 150% ➝ back.
**Pass:** 3 screens or fewer to Home; nothing to type.

### J2 — Studying Umrah at home (Learning Mode)
1. S04 ➝ tile Umrah ➝ S06.
2. Opens "Ihraam" ➝ S10: reads the steps, plays the talbiyah audio, opens Evidence ➝ S11 (the verse), back.
3. Taps "Next" through the steps; bookmarks the Tawaf step.
**Pass:** every step reachable in sequence; audio plays offline.

### J3 — Performing Umrah in Makkah (Guided Mode, airplane mode)
1. S04 ➝ S06 ➝ "Start guided" ➝ S13 step 1 (Ihram at the miqat).
2. Done ➝ … ➝ Tawaf step: embedded counter; taps 7 times while walking; the phone locks and unlocks; the count is intact.
3. Two rak'ahs ➝ Zamzam ➝ Sa'i step: the counter shows "Lap 1: Safa → Marwa" … "Lap 7 ends at Marwa".
4. Shaving/trimming (the women's note shows "trim only") ➝ S14 complete.
**Pass:** no network; counts survive the app being killed; nothing breaks at 200% text.

### J4 — Hajj day 10 (helper with a parent)
1. S04 Continue card ➝ S13 (Hajj Tamattu', day 10).
2. Steps: stoning Jamrat al-'Aqabah ➝ sacrifice ➝ shaving/trimming ➝ Tawaf al-Ifadah ➝ Sa'i.
3. Opens "Order of the day-10 actions" ➝ S24b (the approved ruling on changing the order, with evidence).
**Pass:** resumes correctly; the special-circumstance topic is reachable from inside the step.

### J5 — Woman with menstruation during Hajj
1. Guides ➝ S23 ➝ Women ➝ "Menstruation during Hajj and Umrah" ➝ S24b.
2. Reads what she may and may not do, the evidence, and the "ask a scholar" note.
**Pass:** reachable in 3 taps; also found by search ("caado", "xayd", "حيض" — Somali terms to be confirmed).

### J6 — Lost count in Tawaf
1. In S19, unsure whether it is round 4 or 5 ➝ taps "Help: unsure of count" ➝ the approved guidance.
2. Uses Undo to set the count the guidance tells them.
**Pass:** guidance in at most 1 tap from the counter.

### J7 — Arabic-speaking user checks evidence
1. S02 ➝ "العربية": the whole UI is RTL.
2. S10 Tawaf: the illustration still shows anticlockwise movement; Evidence ➝ S11 shows the full Arabic hadith with the source and grading.
**Pass:** RTL is correct; the illustration is not mirrored.

### J8 — Preparing to travel
1. Tools ➝ S21 checklist; ticks off documents; adds "Daawada sonkorowga" (diabetes medicine) as a custom item.
2. Closes the app; a week later it is all still there.
**Pass:** checklist persists.

### J9 — Search
1. Search ➝ types "talbiya" (without the h) ➝ the talbiyah dua and the ihram step appear.
2. Types "طواف" in the Somali UI ➝ results through glossary synonyms.
**Pass:** results in under 150 ms; tolerant of spelling.

---

## 7. Screen-level states

Every screen must define these states:

| State | Behaviour |
|---|---|
| Loading | Under 300 ms: show nothing (avoid flicker). Longer: a centred progress indicator with text. |
| Content | Normal. |
| Empty | Friendly message plus an action (for example Bookmarks: "No saved items yet. Tap ☆ on any page."). |
| Content error | A damaged asset is not expected in production, but: "This section could not be opened" + Back. It is logged to the debug console only. |
| Draft (dev build only) | Watermark "DRAFT — NOT REVIEWED" over the content. |
| Locale not approved | The content is shown in Somali with a notice: "This section is not yet available in English." (decision D-14). |

---

## 8. Route table (implementation reference)

Updated in Phase 03 for the 4-tab navigation (S27 More hub removed) and in Phase 05. Routes marked ✓ are registered in `lib/navigation/app_router.dart`; the rest are planned. An invalid path parameter always opens `/not-found`.

```
/splash                     S01        ✓ first frame, then S02 or S04 (no delay)
/onboarding/language        S02  ✓
/onboarding/profile         S03
/onboarding/welcome         S03b
/                           S04        (tab 1)  ✓
/search                     S26        (tab 2)  ✓
/bookmarks                  S27b       (tab 3)  ✓
/settings                   S28        (tab 4)  ✓
/guides                     → Home (S05 removed)
/guides/umrah               S06  ✓
/guides/hajj                S07  ✓
/guides/hajj/compare        S07b
/guides/hajj/helper         S07c
/guides/hajj/:type          S08        type ∈ {tamattu, qiran, ifrad}  ✓
/guides/hajj/:type/days     S09
/guides/hajj/:type/days/:d  S09b       d ∈ {8..13}
/guides/audience            S23  ✓
/guides/special             S24  ✓
/guides/mistakes            S25  ✓
/guides/evidence/:ritual    S11b       ✓ ritual ∈ {umrah, hajj}
/guides/glossary            S32
/step/:id                   S10        (pushed on the current tab)  ✓
/ref/:id                    S11  ✓
/topic/:id                  S24b  ✓
/mistake/:id                S25b
/duas                       S15  ✓
/duas/c/:category           S16  ✓
/dua/:id                    S17  ✓
/tools                      → Home (S18 removed)
/tools/tawaf                S19        (full screen)  ✓
/tools/sai                  S20        (full screen)  ✓
/tools/checklist            S21  ✓
/tools/checklist/edit/:id?  S21b
/tools/progress             S22  ✓
/tools/emergency            S33
/settings/language          S28b
/settings/profile           S28c
/settings/text              S29        (merged into S28, Phase 16)
/settings/privacy           S30d       ✓
/settings/about             S30  ✓
/settings/sources           S30b ✓
/settings/licences          S30c ✓
/settings/reviewers         S31  ✓
/dev/design-system          —          (debug/profile builds only)  ✓
/illustration/:id           S12        (full screen)
/guided                     S13a       ✓ Guided mode: open guide + four rituals
/guided/:ritual             S13        (full screen)  ✓ ritual = hajj_tamattu | hajj_qiran | hajj_ifrad | umrah
/guided/:ritual/review      S13b       (full screen)  ✓
/guided/:ritual/complete    S13c       (full screen)  ✓
```
