# Dua Verification Report (Phase 11)

> **Nothing in Phase 11 has been verified or approved by a qualified scholar or Arabic specialist.** "Checked" below means an automated or editorial check, never scholarly approval. No reviewer is named, and no record is marked approved.

## 1. How the Arabic wording was produced

No Arabic dua text was typed or diacritized by hand or by AI.

1. **Hadith.** Hadith were fetched from hadith-api (fawazahmed0, jsDelivr; editions `ara-bukhari`, `ara-abudawud`, `ara-tirmidhi`) and cached. The import (`p11/build.mjs`) checks that each record's number matches the request. The narrator and topic were read from the text before use.
2. **Quran.** Verses were fetched from api.alquran.cloud, edition `quran-uthmani` (Tanzil). The script checks the edition, surah and ayah numbers.
3. **Cutting the excerpt.** Each dua's Arabic is a slice of the imported text, cut by the script between two anchor words.
   - Anchors are matched while ignoring diacritics and alif forms, because typed anchors may order the marks differently.
   - The returned slice is always the source text, unchanged.
4. **Checking the excerpt.** The validator, and a test, check that `arabic.text` is an exact substring of the record named in `arabic.evidenceId`, and that this record is listed in `evidenceIds`. A typed or altered wording fails with error C12, in every channel.

Diacritics are therefore those of the source editions. They have not been compared with a printed mushaf or hadith edition.

## 2. Automated checks (all passing)

| Check | Where |
|---|---|
| The 12 categories match `AppRoutes.duaCategories`; each has at least one dua | `test/content/dua_library_test.dart` |
| Every Arabic text is an exact excerpt of its linked record and keeps its diacritics | test + validator (C12) |
| `kind` is `ritual` or `general` | test + validator (C05) |
| Titles and contexts in so/en/ar; so/en translations exist | test + validator (C04) |
| Step links agree in both directions (dua `relatedStepIds` ↔ step `duaIds`) | test + validator (C03 warning) |
| No dua tied to a numbered round | test |
| General duas are linked only to the arrival step (mosque duas) | test |
| Nothing approved, so production shows no dua | test (`ContentSnapshot` prod) |
| Every evidence reference resolves | validator (C03) |

Validator: `dart run tool/validate_content.dart` gives **0 errors, 125 warnings** (dev). With `--channel=prod` the errors are C08 (unapproved content, expected for every draft) and C09 (hadith without approved translations).

## 3. Points for the reviewers

### Wording and diacritics (Arabic specialist)

- Compare each excerpt with a printed edition: the Sunan of Abu Dawud in Muhyi al-Din Abd al-Hamid's numbering, Bukhari in Fath al-Bari numbering, Tirmidhi in Shakir's numbering, and the Madani mushaf for verses.
- The source spellings `شَىْءٌ` (alif maqsura with sukun) and `دُنْيَاىَ` are as given by the dataset. Confirm or replace them with the printed form.
- **`dua_return` (Bukhari 1797).** The excerpt keeps the dataset's commas (`لَهُ، لَهُ الْمُلْكُ، …`). Confirm the punctuation is acceptable for display.
- **`adh_afiyah` (Abu Dawud 5074).** Only the first part is used, up to `اسْتُرْ عَوْرَتِي`. The rest has a narrators' variant (`عَوْرَاتِي`, added by Uthman) inside the text, and the reviewer must decide how to present it.
- **`dua_travel` (Abu Dawud 2599).** The verses Az-Zukhruf 43:13–14 appear in braces in the hadith text and are not part of the excerpt. They are linked as separate evidence.

### Evidence and grading (hadith reviewer)

- **Tirmidhi 3513 (`dua_afw`)** is graded sahih by Shakir and al-Albani, hasan sahih by Bashar Awad, and daif by Zubair Ali Zai. The context says the grading is disputed.
- **Tirmidhi 3585 (`dua_arafah`)** is hasan gharib, and al-Tirmidhi notes a narrator who is not strong. This is unchanged from Phase 08.
- **Abu Dawud 2599** is accepted by all four listed graders. An earlier draft flag of "disputed" was wrong ("hasan sahih" is acceptance) and was corrected.
- **Muslim 1184 and 1218** stay references only, because the dataset's numbering is not Abd al-Baqi's.

### Rulings and assignments (fiqh reviewer)

- **`dua_ihram_condition`:** confirm the school summary (Shafi'i and Hanbali give the condition effect; Hanafi and Maliki do not).
- **`dua_mashar` and `dua_tashreeq`:** the "dua" shown is the Quranic command to remember Allah, not a formula. Confirm this presentation is acceptable, or remove them and keep only the context.
- **Mosque duas:** confirm linking them to the Umrah arrival step.
- **`kind`:** confirm each `ritual` / `general` assignment.

### Translations (language reviewers)

- All Somali and English meanings are AI drafts and need language approval (C07) before production.

## 4. What approval requires

For each record, the reviewers fill in `review.approvals`:

- the Sharia reviewer: evidence, grading and assignment;
- the Arabic reviewer: wording and diacritics;
- the language reviewers: so/en meanings.

The status is then set to `approved` with a revision entry. The validator blocks production while any part is missing. **Do not mark anything approved without an actual reviewer.**
