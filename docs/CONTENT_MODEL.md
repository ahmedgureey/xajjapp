# Hagaha Xajka iyo Cumrada — Content Model

| | |
|---|---|
| Document | CONTENT_MODEL.md |
| Phase | 01 — Audit & Planning |
| Status | Draft, awaiting approval |
| Related | [REQUIREMENTS.md](REQUIREMENTS.md) · [SCREEN_FLOW.md](SCREEN_FLOW.md) |

> **Phase 06 update.** The schema actually implemented is described in [RELIGIOUS_CONTENT_MODEL.md](RELIGIOUS_CONTENT_MODEL.md). It uses five review statuses (`draft, pending_review, verified, approved, rejected`) and a revision number instead of a content hash. §9 of that document maps the differences. This document remains the long-term plan.

> **About the examples.** The JSON examples show structure only. Every example has `"status": "draft"`. Quran and hadith texts in the examples are written as `<imported …>` placeholders **on purpose**: no religious text is typed by hand in this project, not even in documentation. References such as `2:158` show the format; the board confirms every reference before use.

---

## 1. Design principles

1. **Source vs. bundle.** Authors and reviewers work in `content/` (source). A build tool validates the source and writes `assets/content/` (the bundle). The app only reads the bundle. Production bundles contain approved items only.
2. **Everything has a stable ID.** IDs never change after first release, because user progress and bookmarks refer to them. Format: `lowercase_snake`, prefixed by type (`step_`, `dua_`, `topic_`, `q:`, `h:` …).
3. **Write once, reference everywhere.** Guides are ordered lists of step IDs. Steps refer to duas, illustrations, references and mistakes by ID. The text of one Tawaf step is used by Umrah, Tamattu', Qiraan and Ifraad.
4. **Three languages side by side.** Every text field is a `LocalizedText` object holding `so`, `en` and `ar`. Reviewers see all three together, and one approval record covers the item.
5. **Approval is data.** Each item carries its own `review` block, tied to a hash of its content.
6. **JSON only, no code in content.** Light formatting through a very small markup subset (§2.3).

---

## 2. Common types

### 2.1 `LocalizedText`

```json
{ "so": "Dawaafka", "en": "Tawaf", "ar": "الطواف" }
```

- `so` is **required** for every item (the default language).
- `en` and `ar` are required for an item to be approved in that language (§6).
- Empty strings are not allowed; leave the key out instead.

### 2.2 `LocalizedTextList`

```json
{ "so": ["…", "…"], "en": ["…", "…"], "ar": ["…", "…"] }
```

The lists must have the same length in every language (checked by the validator), so numbered steps stay aligned.

### 2.3 Inline markup (allowed in instruction and body text only)

| Markup | Meaning |
|---|---|
| `**text**` | bold (emphasis on a key word) |
| `[[step:step_tawaf_umrah]]` | link to another item (step, topic, dua, ref, mistake, glossary) — shown with the target's title |
| `{{salawat}}` | inserts ﷺ with the correct font |

No HTML, no headings, no images in text. The validator rejects anything else.

### 2.4 Enumerations

```text
Locale          so | en | ar
Audience        all | men | women
RitualType      umrah | hajj_tamattu | hajj_qiran | hajj_ifrad
Ruling          rukn | wajib | sunnah | mubah | mahzur | bidah_warning
Place           home | miqat | makkah | masjid_haram | mataf | safa | marwa | masa |
                mina | arafah | muzdalifah | jamarat | anywhere
HajjDay         8 | 9 | 10 | 11 | 12 | 13            (Dhul-Hijjah)
ReviewStatus    draft | language_review | sharia_review | illustration_review |
                approved | rejected | deprecated
ReviewTier      religious | general
ReviewerRole    sharia | language | illustration | editor
DuaOrigin       quran | sunnah | general
CounterType     tawaf | sai
RefType         quran | hadith | scholarly
HadithGrade     sahih | hasan              (only these may be used as evidence)
```

---

## 3. Source layout

```
content/
├─ meta/
│  ├─ manifest.json          content version, baseline methodology, locales
│  ├─ reviewers.json         review board registry
│  └─ methodology.json       the approved methodology statement (S30b)
├─ guides/
│  ├─ umrah.json
│  ├─ hajj_tamattu.json
│  ├─ hajj_qiran.json
│  └─ hajj_ifrad.json
├─ steps/                    one file per step, e.g. step_tawaf_umrah.json
├─ topics/                   special circumstances, men/women, comparison text
├─ mistakes/
├─ duas/
├─ references/
│  ├─ quran_refs.json        which verses are used + translations
│  ├─ hadith/                one file per hadith reference
│  └─ scholarly.json
├─ illustrations/            metadata *.json next to the *.svg sources
├─ audio/                    metadata *.json (audio files live in assets/audio)
├─ glossary.json
├─ checklist.json
└─ quran_source/
   ├─ quran-uthmani.txt      verified text, imported by tool, never edited
   ├─ LICENSE.txt
   └─ checksum.sha256
```

One file per item keeps reviews and git diffs small. The build tool merges them into a few bundle files.

---

## 4. Schemas

Notation: `?` means optional. Every item type except the glossary has `id`, `review` and `schemaVersion`.

### 4.1 Guide

A guide is an ordered list of sections, each holding step IDs.

```json
{
  "schemaVersion": 1,
  "id": "guide_hajj_tamattu",
  "ritual": "hajj_tamattu",
  "title":   { "so": "Xajka Tamattuc", "en": "Hajj al-Tamattu'", "ar": "حج التمتع" },
  "summary": { "so": "…", "en": "…", "ar": "…" },
  "intention": { "topicId": "topic_niyyah_tamattu" },
  "hadyRequired": true,
  "sections": [
    {
      "id": "sec_umrah_part",
      "title": { "so": "Qaybta Cumrada", "en": "The Umrah part", "ar": "أعمال العمرة" },
      "day": null,
      "stepIds": ["step_ihram", "step_talbiyah", "step_tawaf_umrah", "step_two_rakah_maqam",
                  "step_zamzam", "step_sai", "step_halq_taqsir_umrah", "step_exit_ihram_tamattu"]
    },
    {
      "id": "sec_day_8",
      "title": { "so": "Maalinta Tarwiyada", "en": "Day of Tarwiyah", "ar": "يوم التروية" },
      "day": 8,
      "stepIds": ["step_ihram_hajj_makkah", "step_go_to_mina", "step_mina_prayers"]
    }
  ],
  "review": { "…": "see §4.11" }
}
```

Validator rules: every `stepId` exists; a production guide may only refer to approved steps (the build fails otherwise); `day` must be ascending.

### 4.2 Step

```json
{
  "schemaVersion": 1,
  "id": "step_tawaf_umrah",
  "rituals": ["umrah", "hajj_tamattu"],
  "title":   { "so": "Dawaafka Cumrada", "en": "Tawaf of Umrah", "ar": "طواف العمرة" },
  "summary": { "so": "…", "en": "…", "ar": "…" },

  "ruling": {
    "category": "rukn",
    "note": { "so": "…", "en": "…", "ar": "…" },
    "scholarlyDifference": null
  },

  "place": "mataf",
  "timing": {
    "day": null,
    "window": { "so": "…", "en": "…", "ar": "…" }
  },

  "instructions": [
    { "audience": "all",   "text": { "so": "…", "en": "…", "ar": "…" } },
    { "audience": "men",   "text": { "so": "…", "en": "…", "ar": "…" } },
    { "audience": "women", "text": { "so": "…", "en": "…", "ar": "…" } }
  ],

  "guided": {
    "shortInstructions": { "so": ["…", "…"], "en": ["…", "…"], "ar": ["…", "…"] },
    "counter": "tawaf",
    "completionPrompt": { "so": "…", "en": "…", "ar": "…" }
  },

  "illustrationIds": ["ill_tawaf_direction", "ill_black_stone_line"],
  "duaIds": ["dua_between_yemeni_corner_black_stone"],
  "evidence": [
    { "refId": "q:22:29", "supports": { "so": "…", "en": "…", "ar": "…" } },
    { "refId": "h:muslim:1218:fab", "supports": { "so": "…", "en": "…", "ar": "…" } }
  ],
  "mistakeIds": ["mistake_tawaf_inside_hijr", "mistake_kissing_all_corners"],
  "topicIds": ["topic_lost_count", "topic_wudu_break_tawaf"],

  "review": { "…": "see §4.11" }
}
```

Rules:
- `instructions` must have at least one `all` entry.
- `guided.shortInstructions` has at most 5 lines, each at most 120 characters in Somali (readability in Guided Mode).
- Every `evidence.refId` exists in the reference set, and **every `rukn` or `wajib` step must have at least one evidence item** (the build fails otherwise).
- `evidence.supports` says in one sentence what the reference proves, so reviewers can check that the evidence fits the claim (REQUIREMENTS R-04).

### 4.3 Scholarly difference

Used inside `ruling.scholarlyDifference` of a step, or in a topic.

```json
{
  "baselinePosition": "pos_a",
  "summary": { "so": "…", "en": "…", "ar": "…" },
  "positions": [
    {
      "id": "pos_a",
      "heldBy": ["shafii", "hanbali"],
      "ruling": "wajib",
      "text": { "so": "…", "en": "…", "ar": "…" },
      "evidence": [{ "refId": "…", "supports": { "so": "…" } }]
    },
    {
      "id": "pos_b",
      "heldBy": ["maliki"],
      "ruling": "sunnah",
      "text": { "so": "…", "en": "…", "ar": "…" },
      "evidence": []
    }
  ],
  "advice": { "so": "…", "en": "…", "ar": "…" }
}
```

- `heldBy` values: `hanafi | maliki | shafii | hanbali | majority | other`, plus `scholarlyRefIds` for an "other" position.
- `baselinePosition` follows the board's methodology (decision D-05). Under option B it may be `null`, and the positions are shown as equals with the majority listed first.
- The step's `ruling.category` must equal the baseline position's `ruling` (validator).

### 4.4 References

#### Quran reference

```json
{
  "id": "q:2:158",
  "type": "quran",
  "surah": 2,
  "ayahStart": 158,
  "ayahEnd": 158,
  "arabic": "<imported from content/quran_source by tool/import_quran.dart>",
  "translations": {
    "so": { "text": "<from licensed Somali translation of meanings>", "sourceId": "src_tr_so_1" },
    "en": { "text": "<from licensed English translation of meanings>", "sourceId": "src_tr_en_1" }
  },
  "review": { "…": "…" }
}
```

- `arabic` is **filled by the tool**, never by an author. The validator recomputes it from `quran_source` and fails if it differs.
- `surah` is 1–114, and the ayah range is checked against the real ayah count of that surah (a table in the tool).
- An Arabic UI shows the Arabic text only. There is no "translation" into Arabic.
- `sourceId` points to `sources` in `manifest.json` (translator, edition, year, licence).

#### Hadith reference

```json
{
  "id": "h:muslim:1218:fab",
  "type": "hadith",
  "collection": "sahih_muslim",
  "number": "1218",
  "numberingScheme": "fuad_abdulbaqi",
  "bookChapter": { "en": "<book / chapter as in the edition>", "ar": "<…>" },
  "narrator": { "so": "…", "en": "…", "ar": "…" },
  "arabic": "<imported from a verified edition; excerpt boundaries recorded below>",
  "excerpt": { "isExcerpt": true, "note": { "so": "…", "en": "…", "ar": "…" } },
  "translations": {
    "so": { "text": "<…>", "sourceId": "src_hadith_tr_so" },
    "en": { "text": "<…>", "sourceId": "src_hadith_tr_en" }
  },
  "grading": {
    "grade": "sahih",
    "gradedBy": "<scholar or 'in Sahih Muslim'>",
    "sourceId": "src_grading_1"
  },
  "sourceEditionId": "src_ed_muslim_1",
  "review": { "…": "…" }
}
```

- **`numberingScheme` is required.** The same hadith has different numbers in different editions (REQUIREMENTS R-02). The scheme is part of the ID, so two schemes can never be confused.
- Collections (enumeration): `sahih_bukhari | sahih_muslim | sunan_abi_dawud | jami_tirmidhi | sunan_nasai | sunan_ibn_majah | muwatta_malik | musnad_ahmad | other` (with `collectionName`).
- `grading.grade` must be `sahih` or `hasan` for any reference used as `evidence`. Grades other than these are rejected by the validator (a weak hadith may appear only inside a `mistake` item, with `usedAs: "weak_narration_warning"`).
- If `excerpt.isExcerpt` is true, the note says what was left out. The reviewer checks that the excerpt does not change the meaning.

#### Scholarly reference

```json
{
  "id": "s:majmu_nawawi_8_xxx",
  "type": "scholarly",
  "work": { "en": "<title>", "ar": "<title>" },
  "author": { "en": "<author>", "ar": "<author>" },
  "volume": "8",
  "page": "<page>",
  "sourceEditionId": "src_ed_majmu",
  "quoteOrSummary": { "so": "…", "en": "…", "ar": "…" },
  "review": { "…": "…" }
}
```

### 4.5 Topic (special circumstances, men/women, comparisons, methodology)

```json
{
  "schemaVersion": 1,
  "id": "topic_menstruation_hajj",
  "kind": "special_circumstance",
  "group": "women",
  "audience": "women",
  "title": { "so": "…", "en": "…", "ar": "…" },
  "body":  { "so": ["…", "…"], "en": ["…", "…"], "ar": ["…", "…"] },
  "ruling": { "category": "mubah", "note": null, "scholarlyDifference": null },
  "evidence": [{ "refId": "…", "supports": { "so": "…" } }],
  "askScholar": true,
  "relatedStepIds": ["step_tawaf_ifadah"],
  "practicalInfo": null,
  "review": { "…": "…" }
}
```

- `kind`: `special_circumstance | audience_guidance | comparison | methodology | intention | general`.
- `askScholar: true` shows the standard "Ask a qualified scholar about your own case" box.
- `practicalInfo` (for time-sensitive facts such as emergency numbers): `{ "text": LocalizedText, "lastVerified": "2026-11-01" }`. The build warns if `lastVerified` is older than 12 months.

### 4.6 Mistake

```json
{
  "schemaVersion": 1,
  "id": "mistake_tawaf_inside_hijr",
  "stepIds": ["step_tawaf_umrah", "step_tawaf_ifadah"],
  "mistake": { "so": "…", "en": "…", "ar": "…" },
  "correct": { "so": "…", "en": "…", "ar": "…" },
  "severity": "invalidates",
  "evidence": [{ "refId": "…", "supports": { "so": "…" } }],
  "review": { "…": "…" }
}
```

`severity`: `invalidates | requires_expiation | against_sunnah | bidah | etiquette`.

### 4.7 Dua

```json
{
  "schemaVersion": 1,
  "id": "dua_talbiyah",
  "category": "ihram",
  "title": { "so": "Talbiyada", "en": "The Talbiyah", "ar": "التلبية" },
  "origin": "sunnah",
  "arabic": "<imported from the verified text of the source hadith>",
  "transliteration": { "so": "<Somali convention>", "en": "<English convention>" },
  "translation": { "so": "…", "en": "…" },
  "when": { "so": "…", "en": "…", "ar": "…" },
  "repeat": { "count": null, "note": { "so": "…", "en": "…", "ar": "…" } },
  "audience": "all",
  "audienceNote": { "so": "…", "en": "…", "ar": "…" },
  "sourceRefIds": ["h:bukhari:1549:fb"],
  "audioId": "aud_talbiyah",
  "stepIds": ["step_ihram", "step_talbiyah"],
  "review": { "…": "…" }
}
```

- `origin` is **required** (REQUIREMENTS R-09):
  - `quran` / `sunnah`: at least one `sourceRefId` of a matching type is required, and the Arabic must match the source text. The app shows a "From the Sunnah" / "From the Quran" tag.
  - `general`: no specific wording is claimed. The app shows "General supplication — any wording may be used". `sourceRefIds` may point to evidence that supplication is recommended at that time and place.
- `category`: `ihram | entering_masjid | tawaf | maqam | zamzam | safa_marwa | arafah | muzdalifah | jamarat | travel | general`.
- `audienceNote`: for example the note that women say the talbiyah quietly (wording needs approval).

### 4.8 Illustration

```json
{
  "schemaVersion": 1,
  "id": "ill_tawaf_direction",
  "file": "assets/illustrations/tawaf_direction.svg",
  "width": 1080,
  "height": 1080,
  "mirrorInRtl": false,
  "alt": { "so": "…", "en": "Diagram of the Ka'bah from above; arrows go anticlockwise; the Ka'bah stays on the pilgrim's left; the start line is at the Black Stone corner.", "ar": "…" },
  "caption": { "so": "…", "en": "…", "ar": "…" },
  "labels": [
    { "key": "black_stone", "text": { "so": "…", "en": "Black Stone", "ar": "الحجر الأسود" } },
    { "key": "yemeni_corner", "text": { "so": "…", "en": "Yemeni Corner", "ar": "الركن اليماني" } }
  ],
  "depicts": {
    "movement": "anticlockwise",
    "startPoint": "black_stone",
    "assertions": [
      "kaaba_on_left",
      "hijr_ismail_outside_path",
      "seven_rounds_indicated"
    ]
  },
  "stepIds": ["step_tawaf_umrah", "step_tawaf_ifadah", "step_tawaf_wada"],
  "artist": "<name>",
  "license": "<licence>",
  "review": { "…": "…" }
}
```

- **Labels are not baked into the SVG.** The SVG has empty anchor groups (`<g id="label-black_stone">`) and the app draws the localised text over them. One drawing therefore serves all 3 languages, and labels never mirror.
- `mirrorInRtl` defaults to `false` and **must** be `false` when `depicts.movement` is set (validator).
- `depicts.assertions` is a checklist for the illustration reviewer. Each assertion must be ticked in the review (§4.11, `checks`).
- The style follows decision D-07 (schematic, no faces).

### 4.9 Audio

```json
{
  "schemaVersion": 1,
  "id": "aud_talbiyah",
  "file": "assets/audio/talbiyah.m4a",
  "codec": "aac",
  "bitrateKbps": 64,
  "channels": 1,
  "durationMs": 14200,
  "sizeBytes": 115000,
  "sha256": "<computed by tool>",
  "speaker": "<reciter name>",
  "transcriptOf": "dua_talbiyah",
  "license": { "type": "<licence>", "holder": "<owner>", "evidenceFile": "docs/licences/aud_talbiyah.pdf" },
  "review": { "…": "…" }
}
```

- The tool fills `durationMs`, `sizeBytes` and `sha256` from the file, and fails if the file is missing or the hash differs.
- A sharia reviewer listens to every recording and confirms that it matches the `transcriptOf` text exactly (pronunciation and wording). That is a check in the review.
- No audio without a recorded licence (REQUIREMENTS R-10).

### 4.10 Glossary and checklist

```json
{
  "id": "gl_tawaf",
  "term": { "so": "Dawaaf", "en": "Tawaf", "ar": "طواف" },
  "synonyms": { "so": ["dawaf", "tawaaf", "dhawaaf"], "en": ["tawaaf", "circumambulation"], "ar": ["الطواف", "يطوف"] },
  "definition": { "so": "…", "en": "…", "ar": "…" },
  "link": "step:step_tawaf_umrah",
  "review": { "…": "…" }
}
```

```json
{
  "id": "chk_passport",
  "category": "documents",
  "audience": "all",
  "text": { "so": "Baasaboor (ugu yaraan 6 bilood ka hadhay)", "en": "Passport (at least 6 months valid)", "ar": "…" },
  "practicalInfo": { "lastVerified": "2026-11-01" },
  "reviewTier": "general",
  "review": { "…": "…" }
}
```

Checklist categories: `documents | health | ihram_clothing | personal | money | learning`. The glossary synonyms feed the search index (FR-SRC-03). Somali synonyms are placeholders for the language reviewer.

### 4.11 Review block

```json
"review": {
  "tier": "religious",
  "status": "approved",
  "contentHash": "sha256:9f2c…",
  "revision": 3,
  "approvedLocales": ["so", "en", "ar"],
  "approvals": [
    { "reviewerId": "rv_sh_01", "role": "sharia",       "locales": ["so","en","ar"], "date": "2027-02-11", "hash": "sha256:9f2c…" },
    { "reviewerId": "rv_sh_02", "role": "sharia",       "locales": ["so","en","ar"], "date": "2027-02-14", "hash": "sha256:9f2c…" },
    { "reviewerId": "rv_ln_so", "role": "language",     "locales": ["so"],           "date": "2027-02-09", "hash": "sha256:9f2c…" },
    { "reviewerId": "rv_ln_en", "role": "language",     "locales": ["en"],           "date": "2027-02-09", "hash": "sha256:9f2c…" },
    { "reviewerId": "rv_ln_ar", "role": "language",     "locales": ["ar"],           "date": "2027-02-10", "hash": "sha256:9f2c…" }
  ],
  "checks": { "kaaba_on_left": "rv_il_01" },
  "notes": [
    { "reviewerId": "rv_sh_01", "date": "2027-02-03", "text": "Changed wording of note 2; see revision 2." }
  ]
}
```

**Content hash.** SHA-256 over the item's canonical JSON (keys sorted, no whitespace) **without** the `review` block. Every approval stores the hash it approved.

**Approval rules (validated at build time):**

| Rule | Religious tier | General tier |
|---|---|---|
| sharia approvals with the current hash | ≥ 2 distinct reviewers (D-06) | — |
| language approval with the current hash | ≥ 1 for **each** locale in `approvedLocales` | ≥ 1 per locale |
| illustration approval | required for illustrations; every `depicts.assertions` entry ticked in `checks` | — |
| `so` in `approvedLocales` | required | required |
| `status` | `approved` | `approved` |

An approval whose `hash` is not the current `contentHash` does not count. The result is that **editing an approved item silently removes it from the next production build** until it is reviewed again. The validator reports such items as "approval stale".

### 4.12 Reviewer registry

```json
{
  "id": "rv_sh_01",
  "name": "<full name>",
  "roles": ["sharia"],
  "locales": ["so", "ar"],
  "qualifications": "<e.g. degree, institution, ijazah>",
  "publicListing": true,
  "active": true
}
```

Only `active` reviewers with the right role count for approval. Reviewers with `publicListing: false` are not shown in S31. Contact details are **not** stored in the repository.

---

## 5. Manifest and methodology

```json
{
  "schemaVersion": 1,
  "contentVersion": "1.0.0",
  "channel": "prod",
  "generatedAt": "<set by tool>",
  "defaultLocale": "so",
  "locales": ["so", "en", "ar"],
  "methodology": {
    "option": "A",
    "baselineSchool": "shafii",
    "statementTopicId": "topic_methodology"
  },
  "sources": [
    { "id": "src_quran_text", "kind": "quran_text", "name": "<e.g. Tanzil Uthmani>", "version": "<…>", "license": "<…>" },
    { "id": "src_tr_so_1", "kind": "quran_translation", "lang": "so", "translator": "<…>", "edition": "<…>", "license": "<…>" },
    { "id": "src_ed_muslim_1", "kind": "hadith_edition", "name": "<…>", "numberingScheme": "fuad_abdulbaqi" }
  ],
  "counts": { "steps": 0, "duas": 0, "topics": 0 },
  "contentHash": "<hash of the whole bundle>"
}
```

The app shows `contentVersion` in About (S30) and the `sources` in S30b.

---

## 6. Multilingual architecture

| Layer | Where | Tool |
|---|---|---|
| UI strings (buttons, labels, errors) | `lib/core/l10n/app_so.arb`, `app_en.arb`, `app_ar.arb` | Flutter `gen-l10n` |
| Material/Cupertino system strings | Custom Somali delegates (`so` is not supported by Flutter); English and Arabic from `flutter_localizations` | hand-written |
| Content (religious and general) | `LocalizedText` fields in content JSON | content pipeline |

**Fallback policy (decision D-14):**

1. Show the item in the active locale if that locale is in `approvedLocales`.
2. Otherwise show the Somali version (always approved, it is the default) with the notice "Not yet available in English/Arabic".
3. Never show text in a locale that is not approved, even if the text exists.
4. UI strings: `so` ARB is the template; a missing key in `en`/`ar` fails the build (`gen-l10n` with `required-resource-attributes` and a CI check for untranslated messages).

**Direction rules:**

- The UI direction follows the locale (`ar` → RTL).
- `ArabicText` widget: always RTL, Arabic font, whatever the UI locale.
- Transliteration: always LTR.
- Mixed text in one paragraph (for example a Somali sentence with an Arabic term): wrap the Arabic span with Unicode isolates (FSI/PDI); the content tool adds these automatically around Arabic-script runs in `so`/`en` text.

**Somali language conventions** (to be fixed by the language reviewer in a style guide, `docs/STYLE_GUIDE_SO.md`, Phase 05): standard Somali Latin orthography; a fixed term list (Ihraam, Dawaaf, Saci, Carafo, Muzdalifa, Minaa, Jamaraad, Talbiyo …); how Arabic terms are transliterated; ﷺ after the Prophet's name (`{{salawat}}`).

---

## 7. Bundle (generated) format

`tool/build_content.dart` writes:

| File | Contents | Loaded |
|---|---|---|
| `manifest.json` | §5 | at start |
| `guides.json` | all guides | at start (small) |
| `steps.json` | map `id → step` | on first open of Guides |
| `duas.json` | map `id → dua` | on first open of Duas |
| `references.json` | map `id → ref` | on first evidence view |
| `topics.json`, `mistakes.json` | maps | on first use |
| `illustrations.json`, `audio.json` | metadata maps | with steps / duas |
| `glossary.json`, `checklist.json` | lists | on first use |
| `search_index.json` | optional, prebuilt token index per locale | on first search |

The production bundle removes: drafts, `review.notes`, reviewer IDs of non-public reviewers, and any locale that is not approved for an item. It keeps `contentVersion` and the approval date for display in S31.

---

## 8. Verification and approval workflow

### 8.1 Roles

| Role | Does |
|---|---|
| Author / editor | Writes and edits content in `content/` (status `draft`). Imports Quran and hadith text with the tools. |
| Language reviewer (one per locale) | Checks grammar, naturalness, consistency with the term list, and that the meaning matches the Somali master text. |
| Sharia reviewer (≥ 2) | Checks rulings, classification, evidence, that the evidence supports the claim, scholarly differences, and audio wording. |
| Illustration reviewer | Checks that the drawing matches the step and the evidence, and ticks every `depicts.assertions` item. A sharia reviewer may hold this role. |
| Release manager | Runs the production build, tags the release, archives the review log. |

### 8.2 Flow

```
 author: create item (draft)
     │
     ▼
 tool/validate_content.dart  ── fails? ─▶ fix
     │ ok
     ▼
 status: language_review ─▶ language reviewers approve per locale (with hash)
     │
     ▼
 status: sharia_review ─▶ 2 sharia reviewers approve (with hash)
     │                 └─ request changes ─▶ draft (revision +1)
     ▼
 [illustrations only] illustration_review ─▶ assertions ticked
     │
     ▼
 status: approved  (validator confirms quorum + hashes)
     │
     ▼
 tool/build_content.dart --channel=prod  ─▶ assets/content/ (approved only)
     │
     ▼
 release tag + docs/review_logs/<contentVersion>.md (generated)
```

### 8.3 How reviewers work without touching JSON

1. `tool/export_review.dart --status=sharia_review` produces a static HTML packet (and printable PDF through the browser): each item in three columns (so / en / ar), the evidence with the full text, illustrations, and the item's hash.
2. Reviewers mark approve / request changes on paper, in a shared document or a form; the editor records the result in the item's `review` block with the hash from the packet.
3. A hash in the packet that no longer matches the item means the item changed after the packet was printed, and the approval is rejected by the validator.
4. The development build (with the draft watermark) lets reviewers see items in context on a phone.

Git keeps the history: every approval is a commit by the editor that mentions the reviewer and the packet date.

### 8.4 Production guard (defence in depth)

1. **Build time:** the prod bundle contains only approved items; the build fails if a guide needs a missing step, or a `rukn`/`wajib` step has no evidence.
2. **Package level:** drafts are not in `assets/` of a prod build at all (separate generated folder; `pubspec.yaml` lists only `assets/content/`).
3. **Runtime:** in `kReleaseMode`, `ContentRepository` ignores any item whose `review.status != approved` and reports it in debug logs. This is a second guard, in case the first two are bypassed by mistake.
4. **Release check:** a script compares the `manifest.contentHash` of the built app with the approved review log before upload.

---

## 9. Validation rules (summary for `tool/validate_content.dart`)

| # | Rule | Severity |
|---|---|---|
| V-01 | JSON parses; `schemaVersion` known; required fields present | error |
| V-02 | IDs unique across all types; ID prefix matches type | error |
| V-03 | All links (`stepIds`, `refId`, `duaIds`, `[[…]]` markup) resolve | error |
| V-04 | `so` present on every `LocalizedText`; list lengths equal across locales | error |
| V-05 | Quran: surah 1–114, ayah within the surah's count, `arabic` equals the imported source | error |
| V-06 | Hadith: `numberingScheme` present; evidence grade is `sahih` or `hasan` | error |
| V-07 | Dua `origin` is `quran`/`sunnah` ⇒ a matching source ref exists | error |
| V-08 | `rukn`/`wajib` steps have ≥ 1 evidence | error |
| V-09 | `ruling.category` equals the baseline position's ruling | error |
| V-10 | Illustrations with `movement` ⇒ `mirrorInRtl == false` | error |
| V-11 | Asset files exist; audio hash, size and duration match | error |
| V-12 | Approval quorum and hashes (prod channel) | error (prod) / warning (dev) |
| V-13 | Guided short instructions ≤ 5 lines, ≤ 120 chars | warning |
| V-14 | `practicalInfo.lastVerified` older than 12 months | warning |
| V-15 | Only allowed inline markup | error |
| V-16 | Unknown keys (typos such as `"instrutions"`) | error |

---

## 10. User data model (local storage)

Stored with `shared_preferences`, one JSON string per key. Each value has a `v` (version) field. Unknown or damaged values are replaced by defaults (REQUIREMENTS NFR-DATA-01).

```jsonc
// settings.v1 — schema 2 (Phase 16). Schema 1 ({v, locale, theme,
// onboarded}) reads without loss; missing or invalid fields fall back to
// the defaults one by one. A value with v > 2 is used but not overwritten.
// Counter sound/vibration stay in counters.v1 "feedback" (Phase 13).
{ "v": 2,
  "locale": "so",            // so | en | ar (default so)
  "theme": "system",         // light | dark | system
  "onboarded": true,
  "textSize": "normal",      // small 0.9 | normal 1.0 | large 1.15 | extraLarge 1.3
                             // (× the phone's text scale, capped at 2.0)
  "highContrast": false,
  "reduceMotion": false,     // the phone's "remove animations" also applies
  "readable": false,         // enhanced readability (line spacing ×1.15)
  "audioSpeed": 1.0,         // 0.75 | 1.0 | 1.25 | 1.5
  "audioRepeat": false,
  "audioVolume": 1.0 }       // 0.0 – 1.0, relative to the phone volume

// progress.v1 — mirror of each ritual's OPEN guide session (written by
// GuideSessionController; kept for older readers). guided.v1 is the source.
{ "v": 1, "rituals": {
    "umrah": { "umrah_prep": "done", "umrah_tawaf": "done" }
} }

// guided.v1 — schema 2 (Phase 14). Guide sessions, study progress.
// Schema 1 (Phase 12: one "guide" object) is migrated on load; a copy of
// the old value is kept once under "guided.v1.backup". A value with
// v > 2 (newer app) is read but never overwritten.
{ "v": 2, "mode": "guided",                       // "learning" | "guided"
  "currentId": "umrah-lq8x3k0",                   // the session on screen
  "sessions": [                                   // one OPEN session per ritual; finished = history (max 50)
    { "id": "umrah-lq8x3k0",                      // unique, never reused
      "ritual": "umrah",                          // umrah | hajj_tamattu | hajj_qiran | hajj_ifrad
      "status": "active",                         // active | paused | completed
      "stepId": "umrah_tawaf",                    // last visited step (stable ID)
      "completed": ["umrah_prep", "umrah_miqat"], // marked by the pilgrim only
      "excluded": ["umrah_arrival"],              // optional/conditional steps "not doing"
      "startedAt": "…", "updatedAt": "…",
      "finishedAt": null,                         // set by "Finish guide"
      "counters": {} }                            // counter id -> count, copied at finish
  ],
  "learning": { "ritual": "umrah", "stepId": "umrah_sai" },   // last step read
  "lessons": { "umrah": { "viewed": ["umrah_sai"], "studied": ["umrah_tawaf"] } } }

// counters.v1 (Phase 13): one session per counted guide step, never one
// global counter. Practice (Learning Mode) sessions are never stored.
{ "v": 1,
  "feedback": { "vibrate": true, "sound": false },
  "sessions": {
    "tawaf:umrah_tawaf": { "id": "tawaf:umrah_tawaf", "type": "tawaf",
      "ritual": "umrah", "stepId": "umrah_tawaf", "count": 3,
      "status": "inProgress", "updatedAt": "…", "undo": [0, 1, 2] } } }

// bookmarks.v1 — schema 2 (Phase 15). Stable content keys only, never a
// copy of religious text. Schema 1 (Phase 11: {"version":1,"items":["dua:<id>"]})
// is migrated on load; the old value is kept once under "bookmarks.v1.backup".
// A value with v > 2 is read but never overwritten.
{ "v": 2, "items": [                               // newest first, no duplicates
  { "id": "step:umrah_tawaf",                      // bookmark ID = type:contentId
    "type": "step",                                // step | ruling | dua | evidence | topic | mistake
    "contentId": "umrah_tawaf",
    "addedAt": "2027-05-01T08:01:00.000Z" } ] }

// search.v1 (Phase 15): recent queries on this device only (max 8)
{ "v": 1, "recent": ["dawaaf", "طواف"] }

// checklist.v1 (Phase 14). Item ids come from assets/data/checklist.json.
{ "v": 1, "checked": ["chk_passport"],
  "custom": [ { "id": "custom_lq8x3k0_0", "category": "health", "text": "Daawada sonkorowga", "checked": false } ],
  "hideCompleted": false }

// emergency.v1 (S33, user-entered only)
{ "v": 1, "groupLeaderName": "", "groupLeaderPhone": "" }
```

- Progress and bookmarks refer to content IDs. IDs removed in a later content version are skipped silently (REQUIREMENTS NFR-DATA-03).
- A `migrations` list in `UserDataRepository` upgrades `v1 → v2` etc. Every migration has a unit test with stored sample data.
- Counter `history` keeps the timestamps of the taps of the current count (for undo and FR-CNT-08), capped at 7 entries.

---

## 11. Offline asset and audio management

| Topic | Rule |
|---|---|
| Fonts | Bundled in `assets/fonts/` with their licence files: a Latin UI font, an Arabic text font (for example Noto Naskh Arabic, OFL) and a Quran font that matches the chosen Quran text. No runtime font download. |
| Illustrations | SVG, optimised (no embedded bitmaps, no text elements, no filters that `flutter_svg` does not support). Checked by the tool. Target under 60 KB each. |
| Audio | Mono AAC (`.m4a`) at 48–64 kbps (works on both iOS and Android with `just_audio`). Loudness normalised. Short silence trimmed. Total budget per decision D-08. |
| Audio playback | One app-wide player (`AudioController`) so two duas never play at once. Stops when the user leaves the screen, unless background audio (FR-DUA-05) is approved. |
| Loading | `rootBundle.loadString` + `jsonDecode`; large files through `compute()`. Parsed content cached in memory for the session. |
| Size check | `tool/size_report.dart` prints asset sizes by folder; the build fails when the budget is exceeded. |
| Android | `aapt` must not compress the audio files further (`noCompress` for `m4a` is the default). |
| Updates | Content changes only arrive with app updates. The bundle `contentVersion` is compared with `settings` on start; if changed, the guided session is checked against the new step list and reset if its steps no longer exist (with a message). |
