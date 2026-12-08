# Hagaha Xajka iyo Cumrada — Requirements

| | |
|---|---|
| Document | REQUIREMENTS.md |
| Phase | 01 — Audit & Planning |
| Status | Draft, awaiting approval |
| Date | 2026-12-08 |
| Related | [SCREEN_FLOW.md](SCREEN_FLOW.md) · [CONTENT_MODEL.md](CONTENT_MODEL.md) · [IMPLEMENTATION_ROADMAP.md](IMPLEMENTATION_ROADMAP.md) |

> **Note on Somali and Arabic text in these documents.** Every Somali or Arabic label in this planning set is a working placeholder. It must be checked by a native Somali language reviewer and the religious review board before it ships. Quran and Hadith references given as examples are there to show structure. They are **not** approved content.

---

## 1. Project audit (current state)

### 1.1 What exists

| Item | Finding |
|---|---|
| Location | `D:\xajjapp\xajjapp` (Flutter project nested inside the `D:\xajjapp` workspace) |
| Origin | An unmodified `flutter create` template (the counter demo in `lib/main.dart`, the default `test/widget_test.dart`) |
| Toolchain | Flutter 3.47.7 stable, Dart 3.13.5 (`sdk: ^3.13.5`) |
| Dependencies | `cupertino_icons` only; dev: `flutter_test`, `flutter_lints ^6.0.0` |
| Platforms scaffolded | android, ios, **web, windows** (the last two are not in scope) |
| App identity | `applicationId` / `namespace` = `com.example.xajjapp`; package name `xajjapp`; description "A new Flutter project." |
| Assets / fonts / l10n | None |
| Version control | **Not a git repository** |
| Lints | Default `flutter_lints`, no custom rules |
| Tests | Default counter widget test only (it will break as soon as `main.dart` changes) |

### 1.2 Conclusion

There is no application code to keep. The architecture in these documents is designed from scratch. No application code was changed during this phase. The only new files are under `docs/`.

### 1.3 Clean-up the foundation phase must do (Phase 02, needs approval)

1. Run `git init`, add a `.gitignore` review, and make a first commit of the template.
2. Replace `com.example.xajjapp` with the final bundle ID on Android and iOS (decision D-01).
3. Remove the `web/` and `windows/` platforms, or keep them for internal content preview only (decision D-02).
4. Replace the template `main.dart` and `widget_test.dart`.
5. Turn on stricter lints (see §9.6).

---

## 2. Product vision

**Hagaha Xajka iyo Cumrada** ("Guide to Hajj and Umrah") is an offline mobile guide. It teaches Somali-speaking pilgrims, and English and Arabic speakers too, how to perform Hajj and Umrah step by step, according to the Sunnah of the Prophet Muhammad ﷺ. Every ruling is shown with its evidence and its classification. The main users are elderly or first-time pilgrims who may have weak eyesight, little experience with smartphones, and no mobile data in Makkah.

### 2.1 Target users

| Persona | Needs |
|---|---|
| **Elderly first-time pilgrim** (60+, Somali only, low digital literacy) | Very large text, few choices per screen, audio, plain Somali, works with no SIM or data |
| **Family helper** (adult child guiding a parent) | Guided Mode, counters, checklist, quick lookup of special cases |
| **Diaspora pilgrim** (Somali/English bilingual) | Switch languages, read evidence, understand differences between scholars |
| **Arabic-reading student** | Original Arabic Quran and Hadith text, references |
| **Woman pilgrim** | Clear guidance for women (ihram, menstruation, what differs from men) |

### 2.2 Success criteria

- A pilgrim can follow the complete Umrah, and any of the three Hajj types, with no internet at any point after installation.
- Every religious statement in the production build has a recorded approval from the review board.
- Core tasks pass usability tests with at least 5 participants aged 60+ (see §8.4).

---

## 3. Core constraints

| ID | Constraint |
|---|---|
| C-01 | Flutter, one codebase, Android and iOS. |
| C-02 | **Fully offline.** Zero network calls at runtime. No `INTERNET` permission in the release Android manifest (decision D-03). |
| C-03 | No database engine, no backend, no authentication, no analytics, no crash reporting SDK, no ads. |
| C-04 | Content comes from bundled JSON, SVG, image and audio assets. |
| C-05 | User state (settings, progress, bookmarks, checklist, counters) is kept in lightweight key-value storage (`shared_preferences`) as versioned JSON. |
| C-06 | Languages: **Somali (`so`, default)**, English (`en`), Arabic (`ar`, RTL). |
| C-07 | Light and dark themes, plus following the system setting. |
| C-08 | Minimal dependencies. Each third-party package must be justified in §9.2. |
| C-09 | No religious content reaches production unless it is approved (§7). |
| C-10 | No personal data leaves the device. The app does not collect personal data. |

---

## 4. Functional requirements

Priority: **M** = Must (v1.0), **S** = Should (v1.0 if time allows), **C** = Could (later).

### 4.1 Home and navigation (FR-NAV)

| ID | Requirement | P |
|---|---|---|
| FR-NAV-01 | A bottom navigation bar with 5 labelled tabs: Home, Guides, Duas, Tools, More. Each tab shows an icon **and** a text label. | M |
| FR-NAV-02 | Home shows a "Continue" card that resumes the last step or guided session. | M |
| FR-NAV-03 | Home shows large shortcut tiles: Umrah, Hajj, Tawaf counter, Sa'i counter, Duas, Checklist. | M |
| FR-NAV-04 | A search entry point is available from Home and from the app bar of content screens. | M |
| FR-NAV-05 | The Android back button and the iOS swipe-back gesture behave predictably. Leaving an active counter or guided session asks for confirmation. | M |
| FR-NAV-06 | Every content screen can be reached in at most 3 taps from Home. | S |

### 4.2 Hajj guides (FR-HAJ)

| ID | Requirement | P |
|---|---|---|
| FR-HAJ-01 | Separate guides for **Tamattu'**, **Qiraan** and **Ifraad**. | M |
| FR-HAJ-02 | A comparison screen that explains the three types: intention, whether ihram is kept between Umrah and Hajj, whether a sacrificial animal (hady) is required, how many Sa'i, and who each type suits. Content needs approval. | M |
| FR-HAJ-03 | A day-by-day timeline from 8 to 13 Dhul-Hijjah (Tarwiyah, Arafah, Nahr, the days of Tashreeq), with the actions for each day and the selected Hajj type. | M |
| FR-HAJ-04 | Each ritual step shows: its ruling category (§7.3), instructions, illustration, duas, evidence, notes for men or women, and common mistakes. | M |
| FR-HAJ-05 | Steps that are shared (for example Ihram, Tawaf, Sa'i) are written once and reused by the different guides through IDs. | M |
| FR-HAJ-06 | Pre-Hajj preparation (intention, miqat, what to avoid in ihram) and post-Hajj (Tawaf al-Wada'). | M |
| FR-HAJ-07 | The Nahr-day actions (stoning, sacrifice, shaving or trimming, Tawaf al-Ifadah) and the content on whether their order may change. | M |

### 4.3 Umrah guide (FR-UMR)

| ID | Requirement | P |
|---|---|---|
| FR-UMR-01 | A step-by-step Umrah guide: preparation → miqat and ihram → talbiyah → entering Masjid al-Haram → Tawaf → two rak'ahs → Zamzam → Sa'i → shaving or trimming → leaving ihram. | M |
| FR-UMR-02 | The Umrah guide is also used as the first part of the Tamattu' guide (shared step IDs). | M |
| FR-UMR-03 | Umrah can be done in Guided Mode with the built-in Tawaf and Sa'i counters. | M |

### 4.4 Educational illustrations (FR-ILL)

| ID | Requirement | P |
|---|---|---|
| FR-ILL-01 | Vector illustrations (SVG) for: the miqat map (schematic), ihram clothing for men and women, the direction of Tawaf, the Black Stone start line, Maqam Ibrahim, Safa–Marwa with the green markers, the route Mina → Arafah → Muzdalifah → Mina, and the three Jamarat. | M |
| FR-ILL-02 | Arrows show the direction of movement. **Tawaf is anticlockwise with the Ka'bah on the pilgrim's left.** This physical direction must never be mirrored in RTL layouts (see risk T-04). | M |
| FR-ILL-03 | Each illustration has alt text in all three languages for screen readers. | M |
| FR-ILL-04 | Tap to open full screen with pinch-zoom. | M |
| FR-ILL-05 | Each illustration has its own accuracy approval, linked to the step it illustrates. | M |
| FR-ILL-06 | Human figures, if any, follow the style decision D-07 (for example faceless or silhouette figures). | M |
| FR-ILL-07 | Simple step-by-step animation of the Tawaf and Sa'i routes. | C |

### 4.5 Quran and Hadith references (FR-REF)

| ID | Requirement | P |
|---|---|---|
| FR-REF-01 | Every ruling and practice links to one or more references: Quran (surah:ayah), Hadith (collection, number, numbering scheme, grading), or a cited scholarly work. | M |
| FR-REF-02 | Quran Arabic text comes from a verified digital source (for example the Tanzil Uthmani text or the King Fahd Complex text). It is imported by tool, never typed by hand, and checked against a checksum. | M |
| FR-REF-03 | Quran translations are presented as "translation of meanings", taken from a published, licensed translation, with the translator named. | M |
| FR-REF-04 | Hadith are shown with the Arabic text, a translation, the narrator, the source and the grading, with the scholar who graded it. Only hadith graded *sahih* or *hasan* by recognised scholars are used as evidence for a practice. | M |
| FR-REF-05 | Evidence is shown in a collapsible "Evidence / Daliil" panel, so the main instructions stay short. | M |
| FR-REF-06 | A "Sources and methodology" screen lists the sources, translations, the baseline school (D-05) and the reviewers. | M |

### 4.6 Duas, adhkar and offline audio (FR-DUA)

| ID | Requirement | P |
|---|---|---|
| FR-DUA-01 | Duas grouped by situation: ihram and talbiyah, entering the Masjid, Tawaf (between the Yemeni Corner and the Black Stone), Safa and Marwa, Arafah, Muzdalifah, Jamarat, travel, general. | M |
| FR-DUA-02 | Each dua shows the Arabic text, a transliteration (Somali and English conventions), a translation, when to say it, how many times, and its source. | M |
| FR-DUA-03 | Each dua is labelled either **from the Quran or Sunnah (ma'thur)** or **a general supplication with no fixed wording**. The app must never suggest that a general supplication is a set Sunnah wording. | M |
| FR-DUA-04 | Offline audio for the talbiyah and the main ma'thur duas: play, pause, replay, and a large speed control (0.75×, 1×). | M |
| FR-DUA-05 | Audio keeps playing when the screen is locked (background audio). | S |
| FR-DUA-06 | Loop or repeat mode for memorisation (for example the talbiyah). | S |

### 4.7 Guidance for men and women (FR-GEN)

| ID | Requirement | P |
|---|---|---|
| FR-GEN-01 | An optional profile setting: Man / Woman / Show both (default: Show both). | M |
| FR-GEN-02 | Instructions can be tagged `all`, `men` or `women`. With a profile set, the other group's instructions are collapsed but still reachable. | M |
| FR-GEN-03 | Dedicated topics: men's ihram clothing; women's ihram (clothing, niqab and gloves); idtiba' and raml (men only, and when); walking fast between the green markers (men); shaving or trimming (women trim only); menstruation and post-natal bleeding during Umrah and Hajj. Content needs approval. | M |
| FR-GEN-04 | Sensitive topics (for example travelling with a mahram) are only included after the board decides (D-09). | S |

### 4.8 Special circumstances and common mistakes (FR-SPC)

| ID | Requirement | P |
|---|---|---|
| FR-SPC-01 | A library of special-circumstance topics: illness and old age (wheelchair, being carried), appointing a deputy to stone the Jamarat, menstruation, losing count during Tawaf or Sa'i, breaking wudu during Tawaf, missing a waajib, violating an ihram restriction (fidyah), crowds and lost group members, and having a condition in the intention (ishtiraat). | M |
| FR-SPC-02 | Each topic states the ruling, the evidence, any scholarly difference, and clearly says **"ask a qualified scholar about your own case"** when a fatwa depends on details. | M |
| FR-SPC-03 | A "Common mistakes" list. Each mistake is linked to the step where it happens and shows the correct practice. | M |
| FR-SPC-04 | Emergency information that works offline: the Saudi emergency numbers and a placeholder for the user's group-leader contact, stored locally. The numbers must be checked before release. | S |

### 4.9 Learning Mode and Guided Mode (FR-MOD)

| ID | Requirement | P |
|---|---|---|
| FR-MOD-01 | **Learning Mode** (default): browse freely, read in depth, evidence and illustrations, for studying before the journey. | M |
| FR-MOD-02 | **Guided Mode**: a focused, one-step-per-screen flow for a chosen ritual (Umrah, or a Hajj type, or one Hajj day). Big "Done → Next" button. Short text. Audio for the dua. Counters embedded where needed. | M |
| FR-MOD-03 | Guided Mode saves its position after every action and resumes exactly there after the app is closed, killed or the phone restarts. | M |
| FR-MOD-04 | Guided Mode never selects a day automatically from the clock or GPS. The user picks the day. A Hijri calendar suggestion may be added later (D-10). | M |
| FR-MOD-05 | Guided Mode can be paused, restarted, or ended early. A step can be skipped, and is then shown as "skipped" in the progress view. | M |
| FR-MOD-06 | The screen can be kept awake during Guided Mode and counters (D-11). | S |

### 4.10 Tawaf and Sa'i counters (FR-CNT)

| ID | Requirement | P |
|---|---|---|
| FR-CNT-01 | A Tawaf counter with 7 rounds and a Sa'i counter with 7 laps. One very large tap target (at least 50% of the screen width and height). | M |
| FR-CNT-02 | The Sa'i counter shows where the user should be: lap 1 Safa → Marwa, lap 2 Marwa → Safa … lap 7 ends at Marwa. | M |
| FR-CNT-03 | Each tap gives haptic feedback and a short visual confirmation. Taps within 1.5 seconds of the last one are ignored, to prevent double counting (the exact value to be tuned in testing). | M |
| FR-CNT-04 | "Undo last" and "Reset" (reset asks for confirmation). | M |
| FR-CNT-05 | The count is saved after every tap and survives the app being killed. | M |
| FR-CNT-06 | When the 7th round or lap is reached: a clear completion message and a link to the next step (two rak'ahs after Tawaf; shaving or trimming after Sa'i in Umrah). | M |
| FR-CNT-07 | Help text, approved by the board: what to do if you are unsure of the count. | M |
| FR-CNT-08 | Optional start and finish time for each round. | C |

### 4.11 Progress tracking and travel checklist (FR-PRG)

| ID | Requirement | P |
|---|---|---|
| FR-PRG-01 | Progress for each ritual: steps done, skipped, and not yet done; shown as a simple list with checkmarks (not only a percentage). | M |
| FR-PRG-02 | Progress can be reset per ritual, with confirmation. | M |
| FR-PRG-03 | A travel checklist in categories: documents, health and medicine, ihram clothing, personal items, money, and things to learn before travelling. Items can be tagged for men or women. | M |
| FR-PRG-04 | The user can add, edit and delete their own checklist items. | S |
| FR-PRG-05 | Checklist state is saved locally. | M |

### 4.12 Offline search and bookmarks (FR-SRC)

| ID | Requirement | P |
|---|---|---|
| FR-SRC-01 | Full-text search across steps, topics, duas, glossary and mistakes, in the active language, with results grouped by type. | M |
| FR-SRC-02 | Normalisation: case-insensitive; Arabic diacritics removed; alef, ya and ta-marbuta forms unified; Somali apostrophes ignored. | M |
| FR-SRC-03 | Synonyms from the glossary, so that "xaj", "hajj" and "حج" all match (also Dawaaf / Tawaf / طواف, SaCyi / Sa'i / سعي). | M |
| FR-SRC-04 | Search also matches the other languages when the active language has no hits (S). | S |
| FR-SRC-05 | Bookmark any step, topic, dua or reference. A Bookmarks screen in More. | M |
| FR-SRC-06 | Recent searches (stored locally, can be cleared). | C |

### 4.13 Settings and accessibility (FR-SET)

| ID | Requirement | P |
|---|---|---|
| FR-SET-01 | Language: Somali / English / Arabic. Changes immediately without restarting. | M |
| FR-SET-02 | Theme: System / Light / Dark. | M |
| FR-SET-03 | Text size: an in-app setting with at least 4 steps (100%, 125%, 150%, 200%), combined with the system text scale and capped so the layout does not break. | M |
| FR-SET-04 | Profile: Man / Woman / Show both; preferred Hajj type. | M |
| FR-SET-05 | Show transliteration on or off; show Arabic text on or off (for non-Arabic readers). | S |
| FR-SET-06 | Reduce motion. | S |
| FR-SET-07 | Reset all user data (with confirmation). | M |
| FR-SET-08 | About, Sources and methodology, Reviewers, content version, app version, licences. | M |

### 4.14 Onboarding (FR-ONB)

| ID | Requirement | P |
|---|---|---|
| FR-ONB-01 | First launch: choose a language (shown in each language's own script), then an optional profile (man/woman, Hajj type), then a short welcome. At most 3 screens, and every screen has "Skip". | M |
| FR-ONB-02 | Onboarding is never shown again unless the user data is reset. | M |

---

## 5. Non-functional requirements

### 5.1 Accessibility (NFR-A11Y), designed for elderly users

| ID | Requirement |
|---|---|
| NFR-A11Y-01 | Body text at least 18 sp at 100% scale. Headings 22–28 sp. Line height at least 1.4 (1.6 for Arabic). |
| NFR-A11Y-02 | Touch targets at least 48×48 dp. Primary actions 56 dp high and full width. |
| NFR-A11Y-03 | Contrast WCAG 2.2 AA at minimum (4.5:1 body text, 3:1 large text and icons). Aim for AAA (7:1) for body text in both themes. |
| NFR-A11Y-04 | No information carried by colour alone. Ruling badges use colour, icon **and** text. |
| NFR-A11Y-05 | Every interactive element has a semantic label. All screens are usable with TalkBack and VoiceOver. Counters announce the new count. |
| NFR-A11Y-06 | Layouts work without clipping at 200% text scale on a 360 dp-wide screen. |
| NFR-A11Y-07 | No gestures that are the only way to do something (no swipe-only, no long-press-only actions). |
| NFR-A11Y-08 | Plain language: one idea per sentence; short paragraphs; numbered steps. |
| NFR-A11Y-09 | Reduce-motion setting (and the system setting) turns off non-essential animation. |

### 5.2 Localisation and RTL (NFR-L10N)

| ID | Requirement |
|---|---|
| NFR-L10N-01 | UI strings in ARB files via Flutter `gen-l10n`. Religious content lives in content JSON (see CONTENT_MODEL.md), not ARB. |
| NFR-L10N-02 | **Flutter does not ship Material or Cupertino localisations for Somali (`so`)** (confirmed in the local SDK, which has 117 Material locales and none for `so`). The app must provide its own `MaterialLocalizations`, `CupertinoLocalizations` and `WidgetsLocalizations` delegates for `so` (risk T-01). |
| NFR-L10N-03 | Arabic uses `TextDirection.rtl` for the whole UI. Use directional widgets only (`EdgeInsetsDirectional`, `AlignmentDirectional`, `start`/`end`). |
| NFR-L10N-04 | Arabic text inside Somali or English screens (Quran, duas) is always shown RTL with an Arabic font, whatever the UI language. Somali or English inside Arabic screens is shown LTR. |
| NFR-L10N-05 | Directional icons (back arrows, chevrons) mirror in RTL. **Illustrations of physical movement never mirror** (FR-ILL-02). |
| NFR-L10N-06 | Numbers: Western digits in Somali and English. Eastern Arabic digits in Arabic UI as an option (D-12). Quran references always use the surah:ayah form. |
| NFR-L10N-07 | Missing translation policy: see CONTENT_MODEL.md §6. A religious item is never shown in a language for which it is not approved. |

### 5.3 Performance (NFR-PERF)

| ID | Requirement |
|---|---|
| NFR-PERF-01 | Cold start to an interactive Home screen in under 2 s on a mid-range Android phone (about 3 GB RAM, 2021). Under 3.5 s on a low-end phone (2 GB RAM). |
| NFR-PERF-02 | 60 fps scrolling on content lists. No jank when opening a step. |
| NFR-PERF-03 | Content JSON is loaded lazily by module. Files larger than 200 KB are decoded in a background isolate (`compute`). |
| NFR-PERF-04 | Search results in under 150 ms for a 3-letter query. The index is built lazily on first search or prebuilt at build time. |
| NFR-PERF-05 | A counter tap is reflected on screen in under 50 ms. Saving is asynchronous and never blocks the UI. |
| NFR-PERF-06 | Install size budget: under 60 MB without audio; under 120 MB with the v1 audio set (decision D-08). Audio encoded as mono AAC or Opus at 48–64 kbps. |
| NFR-PERF-07 | No continuous background work. Battery use only during audio playback. |

### 5.4 Reliability and data (NFR-DATA)

| ID | Requirement |
|---|---|
| NFR-DATA-01 | All user data is stored under versioned keys (`settings.v1` …). Loading data that is damaged or from an unknown version falls back to defaults and never crashes. |
| NFR-DATA-02 | Writes are atomic for each key. Counters and guided position are written after every change. |
| NFR-DATA-03 | Content updates (new app versions) must not lose user progress. Progress refers to stable content IDs. Removed IDs are ignored without error. |
| NFR-DATA-04 | Excluded from cloud backup? Decision D-13 (iOS iCloud and Android Auto Backup). |

### 5.5 Privacy and security (NFR-SEC)

| ID | Requirement |
|---|---|
| NFR-SEC-01 | No network permission and no network code in release builds (check: there is no `INTERNET` permission in the merged release manifest; a CI check searches for `dart:io HttpClient`, `http` and similar packages). |
| NFR-SEC-02 | No personal data is collected. The store privacy labels say "Data not collected". |
| NFR-SEC-03 | A privacy policy page (required by the stores) that states the above. It is bundled in the app and also hosted somewhere for the store listing. |
| NFR-SEC-04 | Release builds are obfuscated (`--obfuscate --split-debug-info`). |

### 5.6 Platform support (NFR-PLAT)

| ID | Requirement |
|---|---|
| NFR-PLAT-01 | Android: the minimum SDK is the Flutter 3.47 default (to be confirmed in Phase 02). Target the latest API level that Google Play requires. |
| NFR-PLAT-02 | iOS: the minimum version is the Flutter 3.47 default (to be confirmed in Phase 02). |
| NFR-PLAT-03 | Phones in portrait. Tablets supported with a centred column of at most 640 dp. Landscape allowed but not optimised (C). |

---

## 6. Content scope (v1.0)

| Module | Items (estimate) |
|---|---|
| Umrah steps | ~12 |
| Hajj steps (shared and specific to each type) | ~30 |
| Hajj day timeline | 6 days × 3 types |
| Duas and adhkar | ~40 (about 15 with audio) |
| Special circumstances | ~20 topics |
| Common mistakes | ~30 |
| Men and women topics | ~10 |
| Glossary | ~80 terms |
| Illustrations | ~15 SVGs |
| Quran references | ~25 |
| Hadith references | ~40 |
| Checklist items | ~50 |

Each religious item needs: Somali, English and Arabic text, a ruling category where it applies, evidence, and an approval record. This is the **largest single effort** of the project. Content authoring and review must start in parallel with engineering, from Phase 05 (see the roadmap).

---

## 7. Religious content requirements

### 7.1 Principles

1. Follow the authentic Sunnah of the Prophet ﷺ as recorded in authentic sources. The Prophet ﷺ said that the pilgrims should take their rites from him (Sahih Muslim, the hadith of Jabir; reference to be confirmed by the board).
2. **Never fabricate.** No verse, hadith, reference or ruling may be written from memory by a developer, a translator or an AI tool. Every text is imported from a verified source and checked by a qualified reviewer.
3. Quran text is never paraphrased. Translations are always called "translation of meanings".
4. Weak (*da'if*) or fabricated (*mawdu'*) hadith are never used as evidence. If a well-known practice rests on a weak narration, the app may mention this only as an approved "common mistake" item.
5. Rulings are presented with their category and, where recognised scholars differ, the difference is shown fairly. Fringe opinions are not presented as equal to the mainstream.
6. Where an answer depends on a person's circumstances, the app tells the user to ask a qualified scholar. It does not give individual fatwas.
7. Illustrations, instructions and evidence for the same step must agree. They are reviewed together.

### 7.2 Baseline methodology (decision D-05)

Most Somalis follow the **Shafi'i** school. Many popular Hajj guides follow the classification used by the major Saudi fatwa bodies (close to the Hanbali school). The schools differ on several points, for example how they list the pillars and obligations of Hajj, and the ruling on Tawaf al-Wada'. The board must choose:

- **Option A** — Shafi'i baseline, with other mainstream views noted where they differ.
- **Option B** — Evidence-based presentation without one baseline school; each difference is shown as "the majority view … / another view …".
- **Option C** — A setting that lets the user choose the school (not recommended for v1: it multiplies the review work and confuses elderly users).

The content model supports all three (CONTENT_MODEL.md §5).

### 7.3 Ruling classification

Every ritual action carries exactly one primary classification, shown as a badge.

| Code | Somali (placeholder) | English | Meaning in the app |
|---|---|---|---|
| `rukn` | Rukun | Pillar | Hajj or Umrah is not valid without it; it cannot be made up with a sacrifice. |
| `wajib` | Waajib | Obligation | Required; leaving it out needs a compensating act (for example a sacrifice), according to the chosen methodology. |
| `sunnah` | Sunno | Sunnah | Recommended practice of the Prophet ﷺ; no penalty for leaving it. |
| `mubah` | Bannaan | Permissible | Allowed; shown only where users often think it is forbidden. |
| `mahzur` | Reebban (xilliga ihraamka) | Prohibited in ihram | A restriction of the state of ihram. |
| `bidah_warning` | Khalad / bidco | Not from the Sunnah | Practices to avoid (used in Common mistakes). |

Additional flag: `scholarlyDifference: true` shows a "Khilaaf culimo / Scholars differ" marker that opens the difference panel.

### 7.4 Verification and approval workflow

The workflow is described in detail in CONTENT_MODEL.md §8. Summary:

```
draft → language_review → sharia_review → (illustration_review) → approved
                ↑                 │
                └─── changes ─────┘
any edit to an approved item → its content hash changes → automatically back to draft
```

| Requirement | Detail |
|---|---|
| RC-01 | A **Religious Review Board**: at least 2 qualified scholars (sharia), and 1 native-speaker language reviewer for each language. Names and qualifications are recorded in `reviewers.json`, and published in the app if they agree. |
| RC-02 | A religious item needs approval from at least **2 sharia reviewers** and **1 language reviewer for each language it is shown in**. A general item (for example a checklist item) needs 1 language reviewer. |
| RC-03 | An approval is tied to a SHA-256 hash of the item's content. Any later change cancels the approval automatically. |
| RC-04 | The build tool (`tool/build_content.dart`) **excludes every item that is not approved** from the production asset bundle, and **fails the build** if a production guide refers to a missing or unapproved item. |
| RC-05 | The development build shows drafts with a visible "DRAFT — NOT REVIEWED" watermark, so reviewers can see them in context. |
| RC-06 | A review packet export (HTML or PDF, side by side in three languages, with evidence) so scholars can review without reading JSON. |
| RC-07 | Each release is tagged with a content version and a review log that lists all approvals included. |
| RC-08 | A reporting channel for users (shown in the About screen, for example an email address) for reporting a content error. Offline-friendly: the app only shows the address; it sends nothing. |

---

## 8. Quality and testing requirements

### 8.1 Automated tests

| Layer | Scope |
|---|---|
| Unit | Models and JSON parsing, search normalisation, counter logic (debounce, undo, the Sa'i direction), the guided-session state machine, migration of stored data. |
| Content validation | Run in CI and before every build: schema, ID uniqueness, links resolve, all languages present, approval and hash checks, Quran references in range (114 surahs, the real ayah count), assets exist, audio duration and size. |
| Widget | Each screen in each language (so, en, ar), both themes, and text scales of 100% and 200%. |
| Golden | Key screens: Home, step detail, counter, in light/dark × LTR/RTL. |
| Integration | Full Umrah guided flow; killing the app in the middle of a counter and resuming; changing language. |

### 8.2 Accessibility tests

Flutter's `meetsGuideline` checks (tap target size, labelled tap targets, text contrast) on every screen. Manual tests with TalkBack and VoiceOver.

### 8.3 Offline test

Run the whole app in airplane mode on a freshly installed phone. Check the release manifest for permissions.

### 8.4 Usability test

At least 5 participants aged 60+ who speak Somali (and if possible 2 Arabic speakers). Tasks: find the Tawaf dua, count 7 rounds, resume the guided Umrah, raise the text size. Pass mark: 80% task success without help.

---

## 9. Technical architecture

### 9.1 Architecture style

A **layered, feature-first** structure with no code generation and as few packages as possible.

```
Presentation (screens, widgets)  ──reads──▶  Controllers (ChangeNotifier)
                                                 │
                                                 ▼
                                   Repositories (ContentRepository, UserDataRepository)
                                                 │
                              ┌──────────────────┴─────────────────┐
                              ▼                                    ▼
                    AssetContentSource                  PreferencesStore
                 (rootBundle + JSON decode)          (shared_preferences)
```

- **State management (decision D-04): recommended — the SDK's own `ChangeNotifier` / `ValueNotifier`, exposed through one small `AppScope` (an `InheritedWidget`).** The app state is small (settings, progress, bookmarks, checklist, counters, guided session) and the content is read-only. A framework adds dependency and learning cost for little benefit. Alternative: `flutter_riverpod`, if the team already knows it.
- Content is **immutable** after loading. Models are plain Dart classes with hand-written `fromJson` constructors that validate as they parse.
- Dependency injection: repositories are created once in `main()` and passed to `AppScope`. Tests replace them with fakes.

### 9.2 Dependencies (proposed)

| Package | Why | Type |
|---|---|---|
| `flutter_localizations` (SDK) | Localisation delegates, RTL | runtime |
| `intl` | Needed by `gen-l10n`; plurals, number formatting | runtime |
| `go_router` | Declarative routes, nested tab navigation, back handling (maintained by the Flutter team) | runtime |
| `shared_preferences` | Lightweight local storage | runtime |
| `just_audio` | Offline playback of bundled audio assets, speed control | runtime |
| `flutter_svg` | Vector illustrations | runtime |
| `wakelock_plus` | Keep the screen on during counters and Guided Mode (only if D-11 is approved) | runtime, optional |
| `flutter_lints`, `flutter_test`, `integration_test` (SDK) | Quality | dev |
| `crypto` | Content hashes in the build tool only | dev |

**Not used on purpose:** `google_fonts` (it downloads fonts from the network; fonts are bundled instead), Firebase or any analytics, `sqflite`/`isar`/`hive` (no database needed), `get`/`bloc` (not needed), `http`/`dio`.

### 9.3 Folder structure

```
xajjapp/
├─ assets/
│  ├─ content/            # GENERATED by tool/build_content.dart — do not edit
│  │  ├─ manifest.json
│  │  ├─ guides.json  steps.json  topics.json  duas.json
│  │  ├─ references.json  glossary.json  checklist.json
│  │  ├─ illustrations.json  audio.json
│  │  └─ search_index.json        # optional, prebuilt
│  ├─ illustrations/      # *.svg
│  ├─ audio/              # *.m4a / *.opus
│  └─ fonts/              # bundled, licence files included
├─ content/               # SOURCE content (authored + reviewed), NOT bundled directly
│  ├─ guides/ steps/ topics/ duas/ references/ …
│  ├─ reviewers.json
│  └─ quran_source/       # verified Quran text and checksum
├─ docs/                  # these planning documents, review log
├─ lib/
│  ├─ main.dart           # main(): bootstraps, chooses flavor
│  ├─ app/
│  │  ├─ app.dart         # MaterialApp.router, theme, locale
│  │  ├─ app_scope.dart   # InheritedWidget exposing controllers
│  │  ├─ router.dart      # go_router config
│  │  └─ bootstrap.dart   # load prefs, create repositories
│  ├─ core/
│  │  ├─ theme/           # tokens, light/dark ThemeData, typography
│  │  ├─ l10n/            # ARB files, generated code, Somali delegates
│  │  ├─ widgets/         # shared components (see 9.4)
│  │  ├─ utils/           # text normalisation, directionality helpers
│  │  └─ constants/
│  ├─ data/
│  │  ├─ content/         # models + ContentRepository + AssetContentSource
│  │  └─ user/            # models + UserDataRepository + PreferencesStore + migrations
│  └─ features/
│     ├─ onboarding/
│     ├─ home/
│     ├─ guides/          # Umrah, Hajj types, day timeline, step detail
│     ├─ guided_mode/
│     ├─ counters/        # tawaf, sai
│     ├─ duas/            # list, detail, audio
│     ├─ references/
│     ├─ topics/          # gender, special circumstances, mistakes
│     ├─ checklist/
│     ├─ progress/
│     ├─ search/
│     ├─ bookmarks/
│     └─ settings/        # settings, about, sources, reviewers
│        └─ (each feature: screens/  widgets/  controller.dart)
├─ test/                  # mirrors lib/, plus goldens/
├─ integration_test/
└─ tool/
   ├─ build_content.dart  # validate + filter approved + emit assets/content
   ├─ validate_content.dart
   ├─ export_review.dart  # HTML review packet for scholars
   └─ import_quran.dart   # one-time import of verified Quran text
```

### 9.4 Reusable components (core/widgets)

| Component | Purpose |
|---|---|
| `AppScaffold` | Standard page with large title, back, search and bookmark actions |
| `BigActionButton` | Full-width 56 dp primary button |
| `NavTile` | Large tile with icon, title, subtitle (Home and hubs) |
| `StepCard` | Numbered step summary with ruling badge and done state |
| `RulingBadge` | Colour + icon + text for rukn/wajib/sunnah/…; opens an explanation |
| `ScholarlyDifferenceNote` | Expandable panel with the different positions and their evidence |
| `EvidencePanel` | Collapsible list of `ReferenceTile`s |
| `ArabicText` | Forces RTL, Arabic font, larger size and line height, optional diacritics |
| `QuranVerseBlock` | Uthmani text + translation of meanings + reference |
| `DuaCard` | Arabic, transliteration, translation, source tag, audio button |
| `AudioPlayerBar` | Play/pause, replay, speed; one player for the whole app |
| `IllustrationView` | SVG with semantic label, tap for full screen, `mirrorInRtl` respected |
| `AudienceSection` | Shows men / women / all instruction blocks according to the profile |
| `CounterDial` | Big tap target, count display, progress ring, undo |
| `ChecklistTile` | Large checkbox row |
| `EmptyState`, `ErrorState` | Friendly messages in all languages |
| `DraftWatermark` | Shown in development builds on unapproved content |

### 9.5 Build flavors

| Flavor | Content | Watermark | Use |
|---|---|---|---|
| `dev` | All items, including drafts | Yes | Developers, content authors, reviewers |
| `prod` | Approved items only; the build fails if a guide needs an unapproved item | No | Store releases |

Implemented with `--dart-define=CONTENT_CHANNEL=dev|prod` and a separate generated asset folder, so drafts are **physically absent** from the production package (not just hidden).

### 9.6 Code quality

- Lints: `flutter_lints` plus `prefer_const_constructors`, `always_declare_return_types`, `avoid_dynamic_calls`, `unawaited_futures`, `prefer_single_quotes`, `use_build_context_synchronously`.
- `dart format` and `flutter analyze` with zero warnings, enforced by a script or CI.
- Strict analysis: `strict-casts`, `strict-raw-types`.

---

## 10. Risks

### 10.1 Technical risks

| ID | Risk | Impact | Mitigation |
|---|---|---|---|
| T-01 | Flutter has no Somali Material/Cupertino localisations. Using `Locale('so')` without them throws errors or shows English system labels. | High | Write `SoMaterialLocalizations` (extending `DefaultMaterialLocalizations` with Somali strings), a Cupertino and a Widgets delegate. Test the date picker, dialogs and the back-button tooltip. |
| T-02 | Arabic Uthmani Quran text renders wrongly (missing marks, wrong ligatures) without a suitable font. | High | Bundle a Quran font made for the chosen text (for example the KFGQPC Uthmanic Hafs font with its matching text). Golden tests of sample verses. |
| T-03 | The ﷺ glyph (U+FDFA) and Arabic inside Somali text show as empty boxes in Latin fonts. | Medium | A font fallback chain (`fontFamilyFallback`) that includes the Arabic font. A test string in golden tests. |
| T-04 | **RTL mirroring flips illustrations or arrows**, so Tawaf would look clockwise in Arabic mode. That is a religious error. | High | `mirrorInRtl: false` is the default for all illustrations. Wrap them in `Directionality(ltr)`. A golden test in Arabic. The illustration reviewer checks the Arabic build. |
| T-05 | App size grows with audio. | Medium | A size budget, compressed formats, audio only for the key duas in v1, and a CI size check. |
| T-06 | Counter double taps in crowds; wrong counts. | High | Debounce, haptics, undo, a large display; usability test while walking. |
| T-07 | Lost progress after an OS kill or an update. | High | Save on every change, versioned keys, migration tests. |
| T-08 | Text scales above 200% break layouts. | Medium | A cap on combined scale, testing at 200%, scrollable layouts everywhere. |
| T-09 | `shared_preferences` grows too big (for example many custom checklist items). | Low | Small data only; limits on custom items (for example 200). |
| T-10 | Background audio needs platform configuration (iOS `UIBackgroundModes`, Android foreground service). | Medium | Only if FR-DUA-05 is accepted; otherwise playback in the foreground only. |
| T-11 | A `go_router` major version change in future. | Low | Pin the version; keep routing in one file. |
| T-12 | The project is not under version control. | High | `git init` first thing in Phase 02. |

### 10.2 Usability risks

| ID | Risk | Mitigation |
|---|---|---|
| U-01 | Elderly users get lost in deep navigation. | 5 tabs, at most 3 taps, a "Continue" card, Guided Mode. |
| U-02 | Too much text at the moment of the ritual. | Guided Mode shows short instructions; the details stay in Learning Mode. |
| U-03 | Glare and sunlight in Makkah; low-contrast screens. | AAA contrast target, large text, a high-contrast option (S). |
| U-04 | Users confuse the three Hajj types. | A comparison screen and a question-based helper ("Did you bring a sacrificial animal…?") — content needs approval. |
| U-05 | Low reading ability. | Audio, illustrations, icons with text. |
| U-06 | Phone battery runs out during Hajj days. | Dark mode, no background work, a printable PDF checklist (C). |

### 10.3 Religious content risks

| ID | Risk | Mitigation |
|---|---|---|
| R-01 | A fabricated or wrong verse, hadith or reference. | Imported text only; checksum for the Quran; 2 sharia reviewers; references validated by the tool. |
| R-02 | Wrong hadith numbers because collections use different numbering. | Record the `numberingScheme` for every hadith reference (CONTENT_MODEL.md §4.4). |
| R-03 | Mixing up the rulings of different schools without saying so. | A baseline decision (D-05); `scholarlyDifference` panels; the board signs the methodology statement. |
| R-04 | An illustration contradicts the text (for example the direction of Tawaf, the start line, the green markers). | Illustration review linked to the step; review with the step and the evidence side by side. |
| R-05 | A wrong or unnatural Somali translation changes the meaning. | A native Somali reviewer with religious knowledge; a glossary of fixed terms; back-translation of key rulings. |
| R-06 | Content changes after approval and no one notices. | Approval tied to a content hash; the build fails if they differ. |
| R-07 | Presenting individual fatwas for complex cases. | Standard "ask a scholar" text; special-circumstance topics limited to general rulings. |
| R-08 | Drawings of living beings are an issue for many scholars and users. | Style decision D-07 (for example icons and arrows only, or faceless figures). |
| R-09 | A general dua presented as a fixed Sunnah wording. | The mandatory `origin` field (ma'thur / general) on every dua. |
| R-10 | Licensing of the Quran text, translations and recitations. | Licence recorded for every source and audio file; only sources that allow redistribution. |
| R-11 | Outdated practical information (for example Saudi permit rules, Nusuk app steps, emergency numbers). | Keep the app to timeless rulings; practical items are marked "check before travel" and have a `lastVerified` date. |

---

## 11. Missing requirements and open questions

These items are not in the brief. They are needed, or should be decided, before the related phase.

1. **Final bundle ID, publisher account, app name in each store and language** (D-01).
2. **Who the reviewers are.** The approval workflow cannot work until at least 2 scholars and the language reviewers are named.
3. **Sources and licences**: which Quran text, which Somali and English translations of meanings, which hadith editions, which reciter for audio (and the recording rights).
4. **Baseline methodology** (D-05).
5. **Visual identity**: logo, colour palette, illustration style (D-07).
6. **Privacy policy** host for the stores (a store listing needs a URL even for an offline app).
7. **Content update policy**: content changes only through app updates (recommended, because the app is offline).
8. **Ziyarah of Madinah**: in scope or not? (Commonly expected by pilgrims; not in the brief.) Recommended for v1.1.
9. **Children's Hajj** and **Hajj on behalf of someone else (badal)**: in scope? Recommended as special-circumstance topics.
10. **Hijri date**: whether Guided Mode suggests the day from an offline Umm al-Qura calendar (D-10).
11. **Practical modules** (Nusuk, permits, transport): out of scope for v1 because they change often.
12. **Tablet and landscape** support level.
13. **Store age rating, category**, and screenshots in three languages.

---

## 12. Decisions requiring approval

| ID | Decision | Recommendation |
|---|---|---|
| D-01 | Bundle ID and publisher (for example `so.<org>.hagaha`) | Decide before Phase 02 |
| D-02 | Remove the `web` and `windows` platforms | Remove (keep a reviewer-preview web build only if useful) |
| D-03 | No `INTERNET` permission in release | Yes |
| D-04 | State management | SDK `ChangeNotifier` + `AppScope` (no package) |
| D-05 | Baseline methodology | Board decides: A (Shafi'i baseline) or B (evidence-based with differences) |
| D-06 | Review quorum | 2 sharia + 1 language reviewer per language |
| D-07 | Illustration style, depiction of people | Schematic: icons, arrows, faceless silhouettes only |
| D-08 | Audio scope and size budget for v1 | Talbiyah + ~15 key ma'thur duas, under 120 MB total |
| D-09 | Sensitive topics (mahram, etc.) | Board decides |
| D-10 | Hijri date suggestion in Guided Mode | Not in v1 |
| D-11 | Keep the screen awake (`wakelock_plus`) | Yes, only during counters and Guided Mode |
| D-12 | Eastern Arabic digits in the Arabic UI | Yes, as the default for Arabic |
| D-13 | Allow OS cloud backup of user data | Allow (it is harmless, non-personal data) |
| D-14 | Missing-language fallback for approved religious content | Fall back to Somali with a notice; never show unapproved text |
| D-15 | Location of these docs (`docs/` in the Flutter project) | Keep |
