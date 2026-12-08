# Hagaha Xajka iyo Cumrada — Implementation Roadmap

| | |
|---|---|
| Document | IMPLEMENTATION_ROADMAP.md |
| Phase | 01 — Audit & Planning |
| Status | Draft, awaiting approval |
| Related | [REQUIREMENTS.md](REQUIREMENTS.md) · [SCREEN_FLOW.md](SCREEN_FLOW.md) · [CONTENT_MODEL.md](CONTENT_MODEL.md) |

---

## 0. How this roadmap works

- **21 phases.** Each phase ends with a review gate: the work is shown, the acceptance criteria are checked, and the next phase starts only after your approval.
- **Two tracks.**
  - **Engineering** (phases 02–20) builds the app with sample (draft) content.
  - **Content** (C1–C5, running alongside from phase 05) writes, translates and reviews the real religious content. It is usually the slower track, so it starts early.
- **Phase 21** joins the tracks: only approved content goes into the release.
- Every phase must leave `flutter analyze` at zero warnings, all tests passing, and the app runnable in the dev flavor.
- "Sample content" in engineering phases is a small draft set (for example 3 Umrah steps, 2 duas). It is used only to build and test screens. It is marked draft and is never shipped.

### 0.1 Phase overview

| # | Phase | Depends on | Track |
|---|---|---|---|
| 01 | Audit & planning | — | both |
| 02 | Project foundation | 01 | eng |
| 03 | Design system & theming | 02 | eng |
| 04 | Localisation & RTL infrastructure | 02 | eng |
| 05 | Content schema & validation tooling | 02 | eng + content |
| 06 | Content repository & loading | 05 | eng |
| 07 | Local persistence | 02 | eng |
| 08 | App shell, navigation & Home | 03, 04, 06, 07 | eng |
| 09 | Onboarding & Settings | 08 | eng |
| 10 | Step detail & Umrah guide | 08 | eng |
| 11 | Hajj guides & day timeline | 10 | eng |
| 12 | Illustration system | 10 | eng |
| 13 | References & evidence | 10 | eng |
| 14 | Duas, adhkar & offline audio | 08, 13 | eng |
| 15 | Men/women guidance, special circumstances, mistakes | 10, 13 | eng |
| 16 | Tawaf & Sa'i counters | 07, 08 | eng |
| 17 | Guided Mode | 10, 11, 16 | eng |
| 18 | Progress tracking & travel checklist | 07, 10 | eng |
| 19 | Offline search & bookmarks | 06, 10–15 | eng |
| 20 | Accessibility, performance & QA hardening | 09–19 | eng |
| 21 | Content freeze, final verification & release | 20, C5 | both |

```
01 ─▶ 02 ─┬─▶ 03 ─────────────┐
          ├─▶ 04 ─────────────┤
          ├─▶ 05 ─▶ 06 ───────┼─▶ 08 ─┬─▶ 09
          └─▶ 07 ─────────────┘       ├─▶ 10 ─┬─▶ 11 ─────┐
                                       │       ├─▶ 12      │
                                       │       ├─▶ 13 ─┬─▶ 14
                                       │       │       └─▶ 15
                                       ├─▶ 16 ─────────────┴─▶ 17
                                       └─▶ 18 (with 07, 10)
                         10–15 ─▶ 19 ;  09–19 ─▶ 20 ─▶ 21 ◀─ C5

Content track:  05 ─▶ C1 ─▶ C2 ─▶ C3 ─▶ C4 ─▶ C5 ─▶ 21
```

Phases 03, 04, 05 and 07 can run in parallel after 02. Phases 12, 13, 16 and 18 can run in parallel after their dependencies.

---

## Phase 01 — Audit & planning ✅ (this phase)

**Goal:** understand the starting point and agree the plan.

**Deliverables:** `docs/REQUIREMENTS.md`, `docs/SCREEN_FLOW.md`, `docs/CONTENT_MODEL.md`, `docs/IMPLEMENTATION_ROADMAP.md`.

**Acceptance criteria**
- [x] The existing project has been inspected and reported on (REQUIREMENTS §1).
- [x] No application code changed.
- [ ] You approve the documents and the decisions D-01 … D-15 (REQUIREMENTS §12).

---

## Phase 02 — Project foundation

**Goal:** a clean, versioned project skeleton with the agreed identity and structure.

**Depends on:** 01 (D-01 bundle ID, D-02 platforms, D-04 state management).

**Deliverables**
- `git init`, `.gitignore` reviewed, first commit of the template, then the clean-up commit.
- Bundle ID and app name changed on Android (`namespace`, `applicationId`) and iOS (`PRODUCT_BUNDLE_IDENTIFIER`, display name).
- `web/` and `windows/` removed (if D-02 is approved).
- The folder structure from REQUIREMENTS §9.3 with placeholder files.
- `analysis_options.yaml` with strict analysis and the extra lints (§9.6).
- `pubspec.yaml`: dependencies added in the phase that first needs them (not all at once).
- Flavors through `--dart-define=CONTENT_CHANNEL=dev|prod`; a `lib/app/bootstrap.dart` that reads it.
- `main.dart` shows an empty `MaterialApp` placeholder; the template counter test is replaced by a smoke test.
- Scripts: `tool/check.ps1` (and `.sh`) running format, analyze and test.
- Android release manifest without `INTERNET` (D-03); a check script that fails if it appears.
- Confirmed minimum Android SDK and iOS versions written into REQUIREMENTS NFR-PLAT.

**Acceptance criteria**
- `flutter analyze` 0 issues; `flutter test` passes.
- `flutter build apk --release` and `flutter build ios --no-codesign` (on a Mac or CI) succeed.
- The merged release manifest contains no `android.permission.INTERNET`.
- The app starts on an Android emulator and shows the placeholder screen.

---

## Phase 03 — Design system & theming

**Goal:** an accessible visual foundation that every screen uses.

**Depends on:** 02. Visual identity input (logo, colours) if available; otherwise a neutral proposal for approval.

**Deliverables**
- Design tokens: colours (light and dark), spacing (4-pt scale), radii, elevation, durations.
- Typography: bundled fonts (Latin, Arabic, Quran font if chosen by then), the type scale from NFR-A11Y-01, `fontFamilyFallback` that covers ﷺ and Arabic.
- `ThemeData` light/dark (Material 3), including large default button and list-tile sizes.
- Text scale logic: in-app scale × system scale, clamped (FR-SET-03).
- Core widgets: `AppScaffold`, `BigActionButton`, `NavTile`, `RulingBadge`, `StepCard` (visual only), `EmptyState`, `ErrorState`, `DraftWatermark`.
- A hidden "component gallery" screen in the dev flavor, showing every component in both themes.

**Acceptance criteria**
- All text/background colour pairs meet WCAG AA (contrast test in unit tests); body text pairs meet AAA or the exceptions are listed.
- Golden tests of the gallery: light/dark × 100%/200% text.
- `RulingBadge` can be told apart without colour (icon + text).
- You approve the look (screenshots of the gallery).

---

## Phase 04 — Localisation & RTL infrastructure

**Goal:** three languages, Somali as default, correct RTL.

**Depends on:** 02.

**Deliverables**
- `l10n.yaml`, `gen-l10n` with ARB files (`app_so.arb` as the template, `app_en.arb`, `app_ar.arb`).
- **Somali delegates** for `MaterialLocalizations`, `CupertinoLocalizations` and `WidgetsLocalizations` (risk T-01); Somali strings for system labels, marked for language review.
- `LocaleController` (default `so`; persisted later in Phase 07).
- Direction helpers: `ArabicText`, a `LtrIsolate` widget for illustrations, bidi isolation for mixed text.
- Number formatting per locale (D-12).
- A lint/check that forbids non-directional `EdgeInsets.only(left/right)` and `Alignment.centerLeft/Right` in `lib/` (custom script with grep).

**Acceptance criteria**
- Switching locale at runtime rebuilds the UI without restart.
- In `so`: no Flutter localisation errors; dialogs, back-button tooltips and the date picker show Somali text.
- In `ar`: the whole UI is RTL; a test illustration wrapped in `LtrIsolate` is **not** mirrored (golden test).
- A missing ARB key fails the build.

---

## Phase 05 — Content schema & validation tooling

**Goal:** the content pipeline exists and enforces the approval rules.

**Depends on:** 02. Starts content track C1.

**Deliverables**
- Dart model classes for all types in CONTENT_MODEL §4, with strict `fromJson` (unknown keys rejected).
- `tool/validate_content.dart` implementing rules V-01 … V-16.
- `tool/build_content.dart --channel=dev|prod` producing `assets/content/`.
- `tool/import_quran.dart` that fills `arabic` from `content/quran_source` and checks the checksum. (The verified Quran text itself is chosen in C1.)
- `tool/export_review.dart` producing the HTML review packet.
- Canonical JSON + SHA-256 hashing (dev dependency `crypto`).
- A sample draft content set (3 Umrah steps, 2 duas, 1 illustration, 2 references, all `draft`).
- `docs/CONTENT_AUTHORING.md`: how to add an item, the ID rules, how to record an approval.

**Acceptance criteria**
- Unit tests for every validation rule, each with a failing and a passing fixture.
- `build_content --channel=prod` on the sample set produces an **empty** bundle and fails because the guide refers to unapproved steps. This proves the production guard.
- `build_content --channel=dev` produces a bundle with the drafts.
- Changing one character in an "approved" fixture makes it stale (test).

---

## Phase 06 — Content repository & loading

**Goal:** the app reads the bundle quickly and safely.

**Depends on:** 05.

**Deliverables**
- `AssetContentSource` (lazy loading per file, `compute()` for big files, in-memory cache).
- `ContentRepository` with typed getters (`guide(ritual)`, `step(id)`, `dua(id)`, `ref(id)` …), the locale fallback policy (D-14) and the runtime release guard (CONTENT_MODEL §8.4 step 3).
- `LocalizedText.resolve(locale)` returning the text and whether a fallback was used.
- Error handling: a damaged or missing file gives a typed error that screens can show.

**Acceptance criteria**
- Unit tests with fake asset bundles: lazy loading, caching, fallback, the release guard drops a draft item.
- Loading the full sample bundle takes under 100 ms on a mid-range device (measured in a profile build).

---

## Phase 07 — Local persistence

**Goal:** user data survives restarts, kills and upgrades.

**Depends on:** 02.

**Deliverables**
- `PreferencesStore` over `shared_preferences`.
- `UserDataRepository` with the keys from CONTENT_MODEL §10, versioning and a migration framework.
- Controllers: `SettingsController`, `ProgressController`, `BookmarksController`, `ChecklistController`, `CountersController`, `GuidedSessionController` (state only; UI in later phases).
- `AppScope` providing all controllers; created in `bootstrap.dart` before `runApp` (settings loaded before the first frame, so there is no flash of the wrong language or theme).

**Acceptance criteria**
- Unit tests: round-trip of every key; damaged JSON ➝ defaults without a crash; a sample `v0 → v1` migration; unknown content IDs ignored.
- Writes are asynchronous and never block the UI thread (counter write test with a fake slow store).

---

## Phase 08 — App shell, navigation & Home

**Goal:** the navigable app.

**Depends on:** 03, 04, 06, 07.

**Deliverables**
- `go_router` configuration with the route table (SCREEN_FLOW §8) and a 5-tab `StatefulShellRoute`.
- Placeholder screens for every route, so navigation can be tested end to end.
- Home (S04): Continue card, 6 tiles, search entry.
- Back-button rules, including the "Leave?" confirmation hook for focus screens.

**Acceptance criteria**
- Widget tests: each tab keeps its own stack; Back on a tab root goes Home; Back on Home exits.
- Every route opens in all 3 locales without errors.
- Home matches the approved design at 100% and 200% text.

---

## Phase 09 — Onboarding & Settings

**Goal:** first-run experience and user preferences.

**Depends on:** 08.

**Deliverables**
- S02, S03, S03b onboarding; shown only when `onboardingDone` is false.
- S28 Settings, S28b, S28c, S29 (text size with live preview), theme, transliteration, Arabic text, reduce motion, reset all data.
- S27 More hub, S30 About, S30b Sources (reads `manifest.json`), S30c Licences (`LicensePage` with font and audio licences registered), S31 Reviewers.

**Acceptance criteria**
- Journey J1 (SCREEN_FLOW §6) passes as an integration test.
- Every setting persists across a restart.
- "Reset all" clears every key and returns to onboarding.

---

## Phase 10 — Step detail & Umrah guide

**Goal:** the core content screen and the first complete guide.

**Depends on:** 08.

**Deliverables**
- S10 Step detail with the fixed layout (SCREEN_FLOW §4): ruling badge, place, instructions with `AudienceSection`, placeholders for illustration, dua, evidence and mistakes (filled in by phases 12–15), previous/next navigation, bookmark button.
- Inline markup renderer (bold, internal links, ﷺ).
- S05 Guides hub, S06 Umrah overview with step list and done state.
- `ScholarlyDifferenceNote` component.

**Acceptance criteria**
- Journey J2 passes with sample content (excluding audio).
- The audience filter works: profile "woman" collapses men-only blocks and still lets the user open them.
- Golden tests of S10 in `so`/`ar` × light/dark.

---

## Phase 11 — Hajj guides & day timeline

**Goal:** Tamattu', Qiraan and Ifraad guides.

**Depends on:** 10.

**Deliverables**
- S07 Hajj types, S07b Compare, S07c "Which type?" helper (content-driven: the questions are a topic item, so the board approves them).
- S08 Hajj overview per type, S09 day timeline, S09b day detail.
- Shared steps shown correctly in each guide's context (step N of M per guide).

**Acceptance criteria**
- All three guides render from sample content using shared step IDs; no step text is duplicated in the content.
- The timeline shows days 8–13 in order with the correct names in all locales.
- Widget tests for the type-specific sections (for example hady shown for Tamattu' and Qiraan only — according to the content flag).

---

## Phase 12 — Illustration system

**Goal:** accurate, accessible, RTL-safe illustrations.

**Depends on:** 10. Illustration style decision D-07 and at least one draft drawing.

**Deliverables**
- `IllustrationView`: SVG rendering, localised label overlay on anchor groups, semantics from `alt`, tap to open S12.
- S12 full-screen viewer with pinch-zoom.
- SVG checks in the tool (no text elements, no unsupported features, size limit, anchors present for every label key).
- Illustration brief for the artist: `docs/ILLUSTRATION_BRIEF.md` (style, palette, every drawing with its `depicts.assertions`).

**Acceptance criteria**
- Golden test: the Tawaf direction drawing is identical in `so` and `ar` (not mirrored); labels appear in the correct language.
- TalkBack reads the alt text.
- The illustration loads in under 100 ms.

---

## Phase 13 — References & evidence

**Goal:** show Quran and Hadith evidence correctly.

**Depends on:** 10. A Quran font and text source chosen in C1.

**Deliverables**
- `EvidencePanel`, `ReferenceTile`, `QuranVerseBlock` (Uthmani text with the matching font), hadith view with narrator, source, numbering scheme and grading.
- S11 Reference detail with "Used in" back-links.
- Link from every evidence item's `supports` sentence.

**Acceptance criteria**
- Golden tests of 3 sample verses render without missing marks (compared with the source's reference images).
- Every reference shows its source edition and, for hadith, the grading and grader.
- Arabic text is RTL in all UI locales.

---

## Phase 14 — Duas, adhkar & offline audio

**Goal:** duas with offline audio.

**Depends on:** 08, 13.

**Deliverables**
- S15, S16, S17; `DuaCard` with the origin tag (ma'thur/general).
- `AudioController` (one app-wide `just_audio` player): play, pause, replay, speed 0.75×/1×, repeat; stops on leaving the screen.
- Background audio only if FR-DUA-05 is approved (iOS `UIBackgroundModes`, Android service configuration).
- Audio checks in the tool (V-11) and a size report.

**Acceptance criteria**
- Audio plays in airplane mode on Android and iOS devices.
- Only one recording plays at a time.
- Every dua shows its origin tag; a `general` dua never shows "From the Sunnah".
- The audio assets stay within the D-08 budget.

---

## Phase 15 — Men/women guidance, special circumstances & common mistakes

**Goal:** the topic libraries.

**Depends on:** 10, 13.

**Deliverables**
- S23, S24, S24b, S25, S25b; the "Ask a qualified scholar" box.
- Links from steps to related topics and mistakes, and back.
- S32 Glossary.
- S33 Emergency info with locally stored group-leader details (if FR-SPC-04 is approved).

**Acceptance criteria**
- Journey J5 passes with sample content (3 taps).
- Every mistake links to at least one step and the link works both ways.
- `practicalInfo` shows its "last verified" date.

---

## Phase 16 — Tawaf & Sa'i counters

**Goal:** reliable counters for use while walking in crowds.

**Depends on:** 07, 08.

**Deliverables**
- `CounterDial` (very large tap area, progress ring, round text, haptics, announcements for screen readers).
- S19 Tawaf and S20 Sa'i (direction display per lap: odd laps Safa → Marwa, even laps Marwa → Safa, lap 7 ends at Marwa).
- Debounce (start at 1.5 s, tuned in testing), Undo, Reset with confirmation, completion screen with the next-step link, "unsure of count" help (content item).
- Keep the screen awake while a counter is open (if D-11 is approved).

**Acceptance criteria**
- Unit tests: debounce, undo, maximum 7, Sa'i direction for each lap.
- Integration test: count to 4, kill the app, reopen ➝ 4.
- Field test while walking (at least 3 people, 7 rounds each): no double count and no missed tap reported.
- The tap area passes the accessibility guideline tests.

---

## Phase 17 — Guided Mode

**Goal:** the focused step-by-step mode for use during the rituals.

**Depends on:** 10, 11, 16.

**Deliverables**
- `GuidedSessionController` state machine (SCREEN_FLOW §5) with saving after each transition.
- S13 guided step screen (short instructions, illustration, dua audio, embedded counter), S14 completion.
- Start points: Umrah, each Hajj type (whole), each Hajj day.
- Home "Continue" card wired to the active session.
- Replace-session confirmation.

**Acceptance criteria**
- Journey J3 passes as an integration test in airplane mode, including killing the app in the middle of the Tawaf step.
- Journey J4 (resume on day 10) passes.
- The session never starts or moves on based on the clock or location.

---

## Phase 18 — Progress tracking & travel checklist

**Goal:** progress overview and travel preparation.

**Depends on:** 07, 10.

**Deliverables**
- S22 My progress (done / skipped / remaining with checkmarks; reset per ritual).
- "Mark as done" in Learning Mode on S10.
- S21 checklist with categories and progress; S21b add/edit/delete custom items (limit 200).

**Acceptance criteria**
- Journey J8 passes.
- Progress from Guided Mode and Learning Mode is the same data (one source).
- Removing a step from the content does not break the progress screen (test with a changed bundle).

---

## Phase 19 — Offline search & bookmarks

**Goal:** find anything quickly, offline.

**Depends on:** 06 and the content screens 10–15.

**Deliverables**
- Text normaliser (Arabic diacritics, alef/ya/ta-marbuta forms; Somali apostrophes; case) with unit tests.
- Search index (built lazily on first search, or prebuilt as `search_index.json` by the build tool if it is faster); glossary synonyms.
- S26 search screen with grouped results and highlighting.
- S27b bookmarks; bookmark button on S10, S11, S17, S24b, S25b.

**Acceptance criteria**
- Journey J9 passes.
- A 3-letter query returns results in under 150 ms on the mid-range test phone with the full content size (measured with a generated content set of the v1 size).
- Arabic queries with and without diacritics give the same results.

---

## Phase 20 — Accessibility, performance & QA hardening

**Goal:** release quality.

**Depends on:** 09–19.

**Deliverables**
- Accessibility guideline tests (`androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`) on every screen.
- Manual TalkBack and VoiceOver passes, with a report.
- 200% text pass on a 360 dp phone for every screen.
- Performance profile on a low-end and a mid-range Android phone and on an older iPhone: start time, scroll jank, memory. Fixes.
- Size report against the budget.
- Full golden suite; integration tests for J1–J9.
- Usability test with at least 5 Somali-speaking participants aged 60+ (REQUIREMENTS §8.4); findings fixed or logged.
- Offline audit: airplane-mode run of all journeys; manifest and code checks for network use.

**Acceptance criteria**
- All NFRs in REQUIREMENTS §5 met, or exceptions approved by you.
- Usability: at least 80% task success without help.
- No crash in a 2-hour monkey/exploratory test session.

---

## Phase 21 — Content freeze, final verification & release

**Goal:** a store-ready build that contains only approved content.

**Depends on:** 20 and content track C5.

**Deliverables**
- Content freeze: `contentVersion` 1.0.0 tagged.
- `build_content --channel=prod` passes with the full approved content; generated review log `docs/review_logs/1.0.0.md`.
- **Final verification in the app:** the board reviews the production build on a phone (not only the packets) — especially illustrations next to text, the Arabic UI, and audio. Sign-off recorded.
- Release builds: Android App Bundle (signed, obfuscated), iOS archive.
- Store material in 3 languages: name, description, screenshots, privacy label ("Data not collected"), privacy policy URL, age rating, category.
- `CHANGELOG.md`, release notes.
- Plan for corrections: how a reported content error leads to a fix release.

**Acceptance criteria**
- The prod build contains 0 unapproved items (the build tool report and a runtime check of the bundle).
- `manifest.contentHash` of the shipped build matches the approved review log.
- Final sign-off by the 2 sharia reviewers and each language reviewer on the production build.
- Internal testing track (Play Console) and TestFlight builds installed and checked offline.
- You approve the store submission.

---

## Content track (runs alongside engineering)

| Step | Starts after | Work | Done when |
|---|---|---|---|
| **C1 — Sources & board** | Phase 05 starts | Appoint reviewers (≥ 2 sharia, 1 language reviewer per language); decide the methodology (D-05); choose and license the Quran text, Quran font, translations of meanings, hadith editions, reciter; write the Somali style guide and term list. | `reviewers.json`, `manifest.sources`, methodology statement approved; licences on file in `docs/licences/`. |
| **C2 — Somali master drafts** | C1 | Write all steps, topics, mistakes and duas in Somali (master), with references and rulings, following the structure in CONTENT_MODEL. | All v1 items exist as `draft` and pass validation in the dev channel. |
| **C3 — Translation** | C2 (per item) | English and Arabic versions; import Quran and hadith texts with the tools. | All items have 3 locales; validation passes. |
| **C4 — Review cycles** | C3 (per item) | Language review ➝ sharia review ➝ illustration review, using review packets and the dev build; revisions. | Items move to `approved` with valid hashes. |
| **C5 — Content complete** | C4 | Every item in the v1 guides is approved; audio recorded, licensed and checked against the text. | `build_content --channel=prod` passes with the complete set. |

**Planning note:** C2–C4 are usually the critical path. If they are late, the engineering phases still finish, but Phase 21 cannot start. A smaller first release (for example **Umrah only**, with Hajj in v1.1) is an option to agree in Phase 01 if the board's time is limited.

---

## Phase gate checklist (used at the end of every phase)

- [ ] Deliverables listed for the phase exist.
- [ ] Acceptance criteria met; evidence attached (test output, screenshots, measurements).
- [ ] `tool/check` passes (format, analyze, tests, content validation in dev channel).
- [ ] No network code or permission added.
- [ ] No religious text added outside the content pipeline (no hard-coded verses, hadith or rulings in Dart or ARB files).
- [ ] Documents updated if a decision changed.
- [ ] Your approval to start the next phase.
