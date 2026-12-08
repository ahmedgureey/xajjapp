# Hagaha Xajka iyo Cumrada — Religious Content Model (implemented)

| | |
|---|---|
| Document | RELIGIOUS_CONTENT_MODEL.md |
| Phase | 06 — Religious Content and Evidence System |
| Status | Infrastructure built. No religious content is approved. |
| Related | CONTENT_MODEL.md (long-term plan), RELIGIOUS_SOURCES.md, CONTENT_VERIFICATION_GUIDELINES.md, CONTENT_VALIDATION_REPORT.md |

This document describes the schema that the code in `lib/core/content/` reads today. CONTENT_MODEL.md is the long-term plan. Where the two differ, this document describes what is built, and §9 maps the differences.

## 1. Principles built into the code

1. **No religious text is written by hand or generated.** Quran and hadith wording is imported from a chosen source by tooling and stored unchanged. The app never rewrites, shortens or "improves" it.
2. **Original, translation, explanation and app instructions are kept apart.** Each has its own field and its own review:
   - `arabic.text`: the original wording.
   - `translations.so` / `translations.en`: translations of the meaning, each approved separately.
   - `explanation`: a scholarly explanation with its own sources and review.
   - `instructions` (on steps): how-to text written by the app, never mixed with evidence.
3. **Nothing is approved automatically.** No code path sets a status. The status and approvals in the JSON are edited by the content editor only after the reviewers sign (CONTENT_VERIFICATION_GUIDELINES.md).
4. **Production shows approved content only.** In the `prod` channel, a record is shown only when it is `approved` **and** has the required approvals for its current revision **and** has no validation error.
5. **Offline.** Every file is bundled in `assets/data/`. No database, backend, network or runtime AI.

## 2. Files

All files live in `assets/data/` and share an envelope:

```json
{ "schemaVersion": 1, "file": "quran", "contentVersion": "0.1.0-dev", ... }
```

| File | Top-level key | Contents |
|---|---|---|
| `religious_sources.json` | `sources`, `reviewers` | Bibliographic sources and the reviewer registry |
| `quran.json` | `records` | Quran evidence records |
| `hadith.json` | `records` | Hadith evidence records |
| `umrah.json` | `guide` | Umrah guide and its steps |
| `hajj_tamattu.json`, `hajj_qiran.json`, `hajj_ifrad.json` | `guide` | Hajj guides, one per type |
| `duas.json` | `categories`, `records` | Dua categories and duas |
| `rulings.json` | `classifications`, `schools`, `records` | Ruling labels, schools, step rulings |
| `common_mistakes.json` | `records` | Mistake / correct-way pairs |
| `special_circumstances.json` | `records` | Illness, menstruation, missed steps … |
| `manifest.json` | `files` | `contentVersion` and the list of content files |

`home_hero.json` (the Home verse) is not a content file. The validator checks that its text matches `q:3:97` in `quran.json` (rule C12).

**Versions.** `schemaVersion` is the format version. The parser rejects a file with another value. `contentVersion` is the release version of the content. All files must carry the same value; a mismatch is reported (C05).

## 3. Identifiers

IDs are unique across **all** files (C02) and never reused once published.

| Kind | Format | Example |
|---|---|---|
| Quran | `q:<surah>:<ayah>` or `q:<surah>:<from>-<to>` | `q:3:97` |
| Hadith | `h:<collection>:<number>` (recommended) | `h:muslim:1218` |
| Source | `src_<name>` | `src_bukhari` |
| Guide | `guide_<ritual>` | `guide_umrah` |
| Step | `<ritual>_<name>` | `umrah_tawaf` |
| Ruling | `rul_<step>` (recommended) | `rul_umrah_tawaf` |
| Reviewer | `rev_<name>` | — |

The Quran ID is checked against `surah` and `ayahStart`/`ayahEnd`.

## 4. Common blocks

### 4.1 Localized text

```json
{ "so": "…", "en": "…", "ar": "…" }
```

Languages are `so` (default), `en`, `ar`. A missing language is left out, never an empty string. An empty string is an error, because it would hide a missing translation.

### 4.2 Review block

Every record, translation and explanation has one:

```json
"review": {
  "status": "draft | pending_review | verified | approved | rejected",
  "revision": 1,
  "approvals": [
    { "reviewerId": "rev_x", "role": "sharia", "revision": 1, "date": "YYYY-MM-DD" },
    { "reviewerId": "rev_y", "role": "language", "revision": 1, "date": "YYYY-MM-DD", "locales": ["so"] }
  ],
  "history": [
    { "revision": 1, "date": "YYYY-MM-DD", "by": "editor:name", "change": "what changed" }
  ]
}
```

| Status | Meaning | Shown in dev | Shown in prod |
|---|---|---|---|
| `draft` | Being written or imported | yes, with the draft label | no |
| `pending_review` | Waiting for reviewers | yes, with the draft label | no |
| `verified` | At least one sharia reviewer signed the current revision | yes, with the draft label | no |
| `approved` | Quorum reached (§4.3) | yes | yes |
| `rejected` | Refused by the board | no | no |

**Revision rule.** Any change to a record's text, reference or grading increases `revision` and adds a `history` entry. Approvals carry the revision they were given for. **Only approvals for the current revision count**, so editing approved content automatically takes it out of production until it is reviewed again. This replaces the content hash of CONTENT_MODEL.md §4.11.

### 4.3 Approval rules (decision D-06, `ContentPolicy`)

- A record is **approved** when its status is `approved` and **two different** registered, active reviewers with the `sharia` role approved the current revision.
- A translation is **approved** when its own status is `approved` and **one** registered, active `language` reviewer approved it for that language, with that language in both the approval's `locales` and the reviewer's `locales`.
- The same reviewer counted twice counts once. Inactive or unregistered reviewers do not count.

## 5. Evidence record (`quran.json`, `hadith.json`)

| Field | Quran | Hadith | Notes |
|---|---|---|---|
| `id` | required | required | §3 |
| `type` | `quran` | `hadith` | must match the file |
| `arabic.text` | required | required | Original wording, imported, never typed |
| `arabic.sourceId` | required | required | Where the wording was taken from |
| `arabic.isExcerpt` | optional | optional | `true` when only part of a verse or hadith is quoted |
| `translations.so`, `translations.en` | `{text, sourceId, review}` | same | Each approved separately. Arabic is never a "translation". |
| `sourceId` | `src_quran` | the collection's source | |
| `reference` | localized | localized | Human-readable, verifiable reference |
| `surah`, `ayahStart`, `ayahEnd` | required | — | surah 1–114, ayah ≥ 1, end ≥ start |
| `collection` | — | required | `sahih_bukhari`, `sahih_muslim`, `sunan_abi_dawud`, `jami_tirmidhi`, `sunan_nasai`, `sunan_ibn_majah` |
| `number` | — | required | Hadith number, as a string |
| `numberingScheme` | — | required | The numbering edition. It must be listed for that source in `religious_sources.json`. |
| `narrator` | — | required | localized |
| `grading.grade` | — | required | `sahih`, `hasan`, `daif`, `mawdu`. Only `sahih` and `hasan` can be approved as evidence. |
| `grading.gradedBy` | — | required outside Bukhari and Muslim | The grading scholar |
| `grading.sourceId` | — | required outside Bukhari and Muslim | The work containing the grading |
| `relatedStepIds` | optional | optional | Steps this evidence supports |
| `explanation` | optional | optional | `{text, sourceIds, review}` |
| `usedBy` | optional | optional | Other files showing the same text, e.g. `home_hero` |
| `review` | required | required | §4.2 |

## 6. Guides and steps

```json
"guide": {
  "id": "guide_umrah", "ritual": "umrah", "title": {…},
  "steps": [
    { "id": "umrah_tawaf", "order": 4, "title": {…},
      "rulingId": null, "evidenceIds": [], "instructions": [ { "text": {…} } ],
      "review": {…} }
  ],
  "review": {…}
}
```

Evidence is linked to a step in either direction: the step's `evidenceIds`, or the evidence's `relatedStepIds`. The repository merges both without duplicates.

Phase 06 contains **step titles only** for Umrah and guide headers for the three Hajj types. Instructions, rulings and evidence are written in the content track, after the methodology decision (D-05). They are not written in this phase.

## 7. Rulings and scholarly differences (`rulings.json`)

`classifications` holds the labels of the six categories in three languages:

| ID | so | en | ar |
|---|---|---|---|
| `rukn` | Rukun | Pillar (rukn) | ركن |
| `wajib` | Waajib | Obligatory (wajib) | واجب |
| `sunnah` | Sunnah | Sunnah | سنة |
| `mubah` | Mubaax (banaan) | Permissible (mubah) | مباح |
| `makruh` | Makruuh | Disliked (makruh) | مكروه |
| `haram` | Xaaraan | Prohibited (haram) | حرام |

`schools` holds `hanafi`, `maliki`, `shafii`, `hanbali`.

A step ruling records one or more **positions**:

```json
{ "id": "rul_x", "stepId": "umrah_x",
  "positions": [
    { "schools": ["hanafi"], "category": "wajib", "evidenceIds": ["…"], "scholarlySourceIds": ["…"], "note": {…} },
    { "schools": ["maliki", "shafii", "hanbali"], "category": "rukn", "evidenceIds": ["…"], "scholarlySourceIds": ["…"] }
  ],
  "review": {…} }
```

- With more than one position, the app shows **all** of them under "Scholarly differences". It never shows one position as if it were agreed.
- Every position cites the scholarly work that documents it (`scholarlySourceIds`).
- `rukn`, `wajib` and `haram` positions must cite evidence (C13).
- The step points to its ruling (`rulingId`), and the ruling points back (`stepId`). Both directions are checked.

## 8. Code

| File | Role |
|---|---|
| `content_types.dart` | Enums (status, grade, collection, category, school, role), `LocalizedText`, `PublicationChannel`. Pure Dart. |
| `content_issue.dart` | `ContentIssue` and the issue codes C01–C14 |
| `content_models.dart` | Typed records and the `JsonReader`, which never throws and collects problems instead |
| `content_bundle.dart` | `ContentFiles` (names, paths, schema version) and `ContentBundle.parse` |
| `content_policy.dart` | Approval quorum, visibility per channel, translation choice and fallback |
| `content_validator.dart` | Rules C01–C14, `ValidationReport` |
| `content_repository.dart` | Loads assets once (Flutter). `ContentSnapshot` gives `evidence(id)`, `evidenceForStep`, `evidenceForRitual`, `rulingForStep`, `translation`, `explanation`. |
| `shared/widgets/evidence_view.dart` | `EvidenceView` (one record) and `EvidenceSection` (a step's or rite's evidence, or the pending state) |
| `tool/validate_content.dart` | Command-line validator |

The parser and validator are pure Dart, so the same code runs in the app and in `dart run tool/validate_content.dart`.

**Translation choice** (`ContentPolicy.translationFor`, decision D-14):

1. Arabic interface: no translation; the original is shown alone.
2. Otherwise, the translation in the interface language, if it may be shown.
3. Otherwise, the Somali translation, marked as a fallback with a notice.
4. Otherwise, "The translation of the meaning is not approved yet." Text is never machine-translated or invented.

**Channels.** `AppConfig.contentChannel` (`--dart-define=CONTENT_CHANNEL`) maps to `PublicationChannel`. Release builds default to `prod`.

## 9. Differences from CONTENT_MODEL.md

| CONTENT_MODEL.md | Implemented | Reason |
|---|---|---|
| Statuses `draft, language_review, sharia_review, …, approved, rejected, deprecated` | `draft, pending_review, verified, approved, rejected` | Phase 06 brief. `language_review` and `sharia_review` are both `pending_review`. `deprecated` is not used yet; a withdrawn record becomes `rejected` with a history entry. |
| `contentHash` in approvals | `revision` number in approvals | Readable by reviewers, needs no extra package, and has the same effect: an edit invalidates earlier approvals. |
| Source tree `content/` compiled into a bundle | Files edited directly in `assets/data/` | Small volume for now. A build step can be added later without changing the models. |
| `reviewers.json` | `reviewers` inside `religious_sources.json` | One registry file, as requested in the brief |
