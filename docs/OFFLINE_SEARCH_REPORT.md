# Offline Search Report (Phase 15)

Status: implemented. Search runs on the device over the bundled JSON
content. It uses no database, no search service, no network and no
generated answers.

## What is searched

| Record | Key | Category filter | Opens |
|---|---|---|---|
| Guides (Hajj Tamattu', Qiraan, Ifraad; Umrah) | `guide:<ritual>` | Xaj / Cumro | guide overview |
| Guide steps (title, instructions, actions, warnings, condition, place, order note) | `step:<id>` | Xaj / Cumro | S10 step |
| Step rulings (position notes) | `ruling:<id>` | Axkaam + Xaj / Cumro | S10 step (ruling section) |
| Duas and adhkar (title, context, Arabic, translations) | `dua:<id>` | Ducooyin | S17 dua |
| Quran verses and hadith (reference, narrator, Arabic, translations, explanation) | `evidence:<id>` | Daliillo | S11 evidence (new real screen) |
| Men's and women's guidance, Ihram prohibitions, fidya | `topic:<id>` | Axkaam | S24b topic |
| Special circumstances | `topic:<id>` | Xaaladaha gaarka ah | S24b topic |
| Common mistakes | `mistake:<id>` | Xaj / Cumro (from its rites) | S25b mistake (new) |
| Names of the app's pages (current language) | `page:<route>` | by page | that page |

The development build has 319 content records (3 languages each).

## Approval

The index uses the same visibility rules as every screen
(`ContentSnapshot`, Phase 06):

- **Production:** only fully approved records. Every record is still a
  draft, so the production index is empty (tested). Production search
  finds page names only.
- **Development:** draft records are searchable and carry the
  "QABYO — LAMA HUBIN" label on every result.
- Rejected records and records with validation errors are never indexed.
- Search writes nothing and generates nothing: a result is always an
  existing record, opened on its own screen.

## Architecture

- `lib/features/search/search_text.dart`: normalization for matching
  only, with a map back to the original characters for highlighting.
- `search_terms.dart`: 35 groups of equivalent spellings of rite, place
  and topic names (for example tawaf / dawaaf / طواف; sai / saci / سعي;
  caado / xayd / menstruation / حيض). These are search aids, not
  religious wording.
- `search_index.dart`: `SearchDoc` (key, kind, categories, title,
  fields, route, draft flag) and `SearchIndex`. The index is built in
  memory once per loaded content snapshot. It is rebuilt from the bundled
  files on every start, so a content update is always reflected; nothing
  is stored. Duplicate keys are dropped.
- `search_preview.dart`: previews and highlight ranges.
- `presentation/search_screen.dart`, `search_result_card.dart`: S26.

## Multilingual matching

| Feature | How |
|---|---|
| Case-insensitive Latin text | lower case, accents removed (ā, ṭ, é …) |
| Arabic with or without diacritics | harakat, tanween, shadda, sukun, superscript alef, tatweel and Quranic marks removed |
| Arabic letter forms | أ إ آ ٱ → ا, ى ئ → ي, ة → ه, ؤ → و |
| Arabic article | الطواف also matches طواف (ال، وال، بال، فال، كال، لل) |
| Somali spelling | doubled vowels count once (Dawaaf = Dawaf, Ixraam = Ixram); apostrophes ignored (Sa'i = Sai); definite endings ignored (Dawaafka → Dawaaf) |
| Partial words | prefix match on any word; substrings of 4+ letters |
| Cross-language | the spelling groups expand each query word, and every record is indexed in all three languages, so English or Arabic queries find Somali-titled records and the other way round |

Normalized text is never shown. The original Arabic text is not changed;
this is tested.

## Ranking

Every query word (or one of its spellings) must match. Per word, the best
of: whole word in the title (100), word start in the title (60), title
substring (30), whole word in the body (20), word start (10), body
substring (5). The whole query equal to a title (in its base form) adds
1000; a title starting with it adds 200. Ties are broken by type (guide,
step, ruling, dua, evidence, topic, mistake, page), then by shorter title.

Example (development content): Tawaf, Dawaaf, dawaafka, طواف and الطَّوَافُ
all return the Umrah step "Dawaafka" first.

## Previews and quotations

- A preview is the first matching non-quoted text (instructions, context,
  summary, notes), cut at word boundaries to about 140 characters, with
  the matches in bold on a gold background (not colour alone).
- Quran, hadith and dua wording and their translations are searched but
  never cut into a preview. When the match is only there, the result says
  "Found in the text of the verse, hadith or dua" and opens the full,
  unchanged text.

## Navigation

- A result opens its detail screen (step, dua, evidence, ruling via its
  step, topic, mistake, page) with `push`. Search is a shell tab, so the
  query, filter, results and scroll position are kept on return (tested).
- Opening a result never starts, changes or completes a guide session or
  marks a step (tested with an active session).
- Missing or no-longer-visible records show a "not available" state
  (S11, S25b; S17 and S24b keep their pending states) and never invent
  content.

## Search screen (S26)

Debounced field (250 ms) with clear button; seven category filters;
recent searches (tap to reuse, remove one, clear all after
confirmation); suggested terms in the current language; live result
count; result cards with category icon, highlighted title, type and
category, preview, draft label and bookmark button; empty and no-results
states. Home has a new search entry under the header that opens the
Search tab.

## Remaining limits

- The spelling groups are hand-made and cover common terms only. A
  native editor in each language should review them.
- No stemming beyond the Arabic article and the Somali definite endings.
- Production shows no religious results until content is approved by
  the review board.
