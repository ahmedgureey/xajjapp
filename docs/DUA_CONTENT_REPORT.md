# Dua and Adhkar Content Report (Phase 11)

> **No dua, translation or recitation context has been reviewed or approved by a qualified scholar or Arabic specialist.** Everything below is draft. Production builds show none of it until the review board approves each record (validator rule C08).

## 1. What Phase 11 adds

| File | Records | Notes |
|---|---|---|
| `assets/data/duas.json` | 21 duas in 11 categories (6 existing updated, 15 new) | the 12 category definitions live here |
| `assets/data/adhkar.json` (new) | 5 morning and evening adhkar | same record shape as `duas.json` |
| `assets/data/audio_manifest.json` (new) | 0 recordings, 26 planned paths | see `AUDIO_INVENTORY.md` |
| `assets/data/hadith.json` | +11 hadith (Abu Dawud 2599, 2600, 466, 1905, 1522, 5088, 5068, 5074; Bukhari 1797, 6306; Tirmidhi 3513) | Arabic imported from hadith-api |
| `assets/data/quran.json` | +5 verses (2:127, 3:8, 7:23, 43:13, 43:14) | Arabic imported from Tanzil quran-uthmani |
| Guide files (`umrah.json`, `hajj_*.json`) | step `duaIds` extended | links kept in step with each dua's `relatedStepIds` |

## 2. Categories

The order follows the journey. The ID list is `AppRoutes.duaCategories`, and a test checks it against the file.

| ID | Title (en) | Records | Category note |
|---|---|---|---|
| `travel` | Travel | 2 | — |
| `miqat_ihram` | Miqat and ihram | 1 | Ihram has no special supplication besides the talbiyah. |
| `talbiyah` | Talbiyah | 1 | — |
| `mosque` | Entering the mosque | 3 | — |
| `tawaf` | Tawaf | 2 | No supplication is fixed for each round. |
| `safa_marwah` | Safa and Marwah | 2 | No supplication is fixed for each passage. |
| `arafah` | Arafah | 1 | — |
| `muzdalifah` | Muzdalifah | 1 | — |
| `mina_jamarat` | Mina and the Jamarat | 1 | — |
| `general` | General authentic supplications | 6 | Not tied to a rite; may be said at any time. |
| `morning_evening` | Morning and evening adhkar | 5 | — |
| `return_travel` | Returning from travel | 1 | — |

## 3. Record shape

Each record has these fields:

- `id`, `categoryId`.
- `kind`: `ritual` or `general` (see §4).
- `title` (so/en/ar).
- `arabic`: `{text, sourceId, evidenceId, isExcerpt}`.
- `translations.so/en`.
- `context` (so/en/ar).
- `evidenceIds`, `relatedStepIds`.
- `audioId`: `null` until a recording exists.
- `review`.

The brief's fields map to these as follows:

- Hadith reference and grading are not copied into the dua. They come from the linked evidence records, where the grading and grader names are kept.
- "Verification status" is `review`.
- "Local audio path" is reached through `audioId` in the audio manifest.

## 4. Prescribed versus general

| Kind | Meaning in the app | How it is shown |
|---|---|---|
| `ritual` | The cited evidence ties it to a rite, place or time (for example Safa, Arafah, setting out on a journey) | "Linked to this rite by its evidence" |
| `general` | Authentic, but not tied to a rite | "General supplication, any time", plus the note "It is not a required part of any rite" |

Assignments follow only what the evidence says:

- **No per-round duas.** No dua is attached to a numbered tawaf round or sa'i passage. The tawaf and Safa/Marwah categories say so explicitly. Tests check that no ID or title mentions a round.
- **Muzdalifah and the Jamarat.** The verses (2:198, 2:203) command remembrance without a fixed wording, and the context says so. The supplication after the first and middle jamrah (Bukhari 1751) is described as "at length", with no wording given.
- **Ihram.** Only the conditional formula (Bukhari 5089) is listed, with the note that Shafi'is and Hanbalis give it effect and Hanafis and Malikis do not.
- **No invented details.** No repetition count, reward or recitation requirement was added. The two counts that appear ("three times" in Abu Dawud 5088 and the threefold takbir in Abu Dawud 2599 / Bukhari 1797) are stated in those hadith themselves, and the context cites the hadith.
- **Mosque duas.** These are general (any mosque), but they are linked to the Umrah arrival step, because they apply when entering al-Masjid al-Haram.

## 5. Inventory

Evidence gradings are as listed by the hadith-api dataset. "ref only" means the record has no Arabic text (Muslim numbering, or a record from an earlier phase). Steps = number of guide steps that link the dua.

| ID | Category | Kind | Title (en) | Evidence | Steps |
|---|---|---|---|---|---|
| dua_talbiyah | talbiyah | ritual | The Talbiyah | Bukhari 1549 (sahih); Muslim 1184 (ref only) | 8 |
| dua_between_corners | tawaf | ritual | Between the Yemeni Corner and the Black Stone | Q 2:201; Abu Dawud 1892 (ref only) | 10 |
| dua_maqam | tawaf | ritual | Going to the Station of Ibrahim | Q 2:125; Muslim 1218 (ref only) | 7 |
| dua_safa | safa_marwah | ritual | Approaching Safa | Q 2:158; Muslim 1218 (ref only); Abu Dawud 1905 (sahih) | 7 |
| dua_safa_dhikr | safa_marwah | ritual | Remembrance on Safa and Marwah | Abu Dawud 1905 (sahih) | 7 |
| dua_arafah | arafah | ritual | The best supplication on the Day of Arafah | Tirmidhi 3585 (hasan gharib; one grader: daif) | 3 |
| dua_mashar | muzdalifah | ritual | Remembrance at al-Mash'ar al-Haram | Q 2:198; Abu Dawud 1905 | 3 |
| dua_tashreeq | mina_jamarat | ritual | Remembrance in the days of Tashreeq and at the Jamarat | Q 2:203; Bukhari 1750; Bukhari 1751 (ref only) | 12 |
| dua_travel | travel | ritual | The supplication of travel | Abu Dawud 2599 (sahih / hasan sahih); Q 43:13–14 | 4 |
| dua_farewell_traveller | travel | general | Bidding farewell to a traveller | Abu Dawud 2600 (sahih) | 0 |
| dua_ihram_condition | miqat_ihram | ritual | The condition in ihram | Bukhari 5089 | 4 |
| dua_masjid_entry | mosque | general | Entering the mosque | Abu Dawud 465 (sahih) | 1 |
| dua_masjid_exit | mosque | general | Leaving the mosque | Abu Dawud 465 (sahih) | 0 |
| dua_masjid_protection | mosque | general | Seeking refuge on entering the mosque | Abu Dawud 466 (sahih) | 1 |
| dua_taqabbal | general | general | Our Lord, accept from us | Q 2:127 | 0 |
| dua_la_tuakhidhna | general | general | Our Lord, do not take us to task | Q 2:286 | 0 |
| dua_la_tuzigh | general | general | Our Lord, do not let our hearts deviate | Q 3:8 | 0 |
| dua_zalamna | general | general | Our Lord, we have wronged ourselves | Q 7:23 | 0 |
| dua_dhikr_shukr | general | general | O Allah, help me to remember You | Abu Dawud 1522 (sahih) | 0 |
| dua_afw | general | general | O Allah, You are Pardoning | Tirmidhi 3513 (**disputed**: Shakir, Albani sahih; Bashar hasan sahih; Zubair Ali Zai daif) | 0 |
| dua_return | return_travel | ritual | Remembrance on returning from Hajj or Umrah | Bukhari 1797 | 3 |
| adh_sayyid_istighfar | morning_evening | general | The chief supplication for forgiveness | Bukhari 6306 | 0 |
| adh_bismillah | morning_evening | general | In the name of Allah, with whose name nothing harms | Abu Dawud 5088 (sahih) | 0 |
| adh_morning | morning_evening | general | Remembrance of the morning | Abu Dawud 5068 (sahih) | 0 |
| adh_evening | morning_evening | general | Remembrance of the evening | Abu Dawud 5068 (sahih) | 0 |
| adh_afiyah | morning_evening | general | Asking for well-being | Abu Dawud 5074 (sahih), first part only | 0 |

## 6. Where duas appear in the guides

| Steps | Duas added in Phase 11 |
|---|---|
| Preparation (4 guides) | dua_travel |
| Ihram (4 guides) | dua_ihram_condition |
| Umrah arrival | dua_masjid_protection (plus dua_masjid_entry, from Phase 08) |
| Sa'i steps (7) | dua_safa_dhikr |
| Muzdalifah (3) | dua_mashar |
| Aqabah, 11th, 12th, 13th (12) | dua_tashreeq |
| Farewell (3) | dua_return |

The step page lists each dua with its kind. The dua page lists the steps that use it ("Related Hajj and Umrah steps") and opens them.

## 7. Translations and contexts

- The Somali and English meanings, titles and recitation contexts were drafted by AI. They are marked `src_draft_translation` and `draft`, and they are explanations of meaning, not translations of the Quran.
- Arabic UI hides the translation (decision D-14). In Somali and English the Arabic always stays visible above the translation.
- Hadith records still have no Somali or English translation (validator warnings C04, and prod errors C09).

## 8. Not done in Phase 11

- No recordings (see `AUDIO_INVENTORY.md`).
- No transliteration (none was asked for, and none was invented).
- No page references to printed editions.
- No scholarly or Arabic review.
- Search, Learning Mode and Guided Mode are not yet connected. Records carry stable IDs and bookmark keys (`dua:<id>`) for them.
