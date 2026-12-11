# Arabic Language Audit — full diacritization, grammar and spelling

Date: 2026-12-11
Scope: every Arabic string in the app (UI, guide content, rulings, evidence records, places, illustrations).
Status: **applied in the working copy, not committed.** Every content edit is recorded in the item's review history as `editor:ai-draft`.

> **This is an AI language edit, not a verification.** The diacritics, i‘rab and spelling were produced by AI language models and checked by script. They are not checked by a qualified Arabic linguist or scholar. No item is marked approved. **100% linguistic or religious accuracy is not claimed.** Every changed record needs review by a qualified Arabic reviewer, and the items in §8 need a scholar.

This audit replaces one rule of `ARABIC_CONTENT_REVIEW.md` (2026-12-10), which added diacritics to explanatory text only where a word was ambiguous. The owner has now asked for full tashkeel everywhere. The rule for verbatim religious text has not changed: it is never edited (§5).

---

## 1. Summary

| Measure | Count |
|---|---|
| Files containing Arabic | 31 (21 data files, 3 ARB files, 7 Dart files) |
| Arabic text records found | 2,612 |
| Arabic words found | about 21,200 |
| Editable strings, de-duplicated (UI, guide text, explanations) | 1,673 unique strings (11,902 words), used in 2,179 fields |
| Fields changed (diacritics added, plus the corrections below) | **2,179** (427 in `app_ar.arb`, 1,752 in the content files) and 1 Dart constant |
| Verbatim religious texts (Qur’an, hadith, duas, adhkar, home verse) | 101 checked against their sources; **0 changed** |
| Spelling corrections (letters changed) | 1 |
| Grammar corrections | 3 (§4.2) |
| Morphology decisions recorded | 1 |
| Uncertain readings recorded for review | 102 |
| Strings containing Qur’an, hadith or dua wording | 84: vowels copied from a verified source for 14; 70 left without diacritics |
| Review blocks given a new revision and history entry | 437 |
| Somali or English text changed | 0 |
| `dart format .` / `flutter analyze` / `flutter test` | clean / no issues / **626 passed, 0 failed** |
| `dart run tool/validate_content.dart` | 0 errors, 125 warnings (same as before the audit) |

---

## 2. Files reviewed

| File | Arabic records | Fields changed | Notes |
|---|---|---|---|
| `lib/l10n/app_ar.arb` | 429 | 427 | all UI strings, including ICU plurals and selects |
| `assets/data/places.json` | 214 | 202 | names, summaries, sections; photographer names not changed (§3.3) |
| `assets/data/hadith.json` | 260 | 175 | narrators, references, topic notes; 47 verbatim narrations not changed |
| `assets/data/illustrations.json` | 180 | 180 | titles, captions, legends (also in `tool/build_illustration_metadata.dart`) |
| `assets/data/hajj_tamattu.json` / `hajj_qiran.json` / `hajj_ifrad.json` | 148 / 144 / 143 | 146 / 142 / 142 | Hajj guides and timelines |
| `assets/data/rulings.json` | 126 | 124 | fiqh positions per school |
| `assets/data/ihram_prohibitions.json` | 105 | 101 | |
| `assets/data/special_circumstances.json` | 92 | 89 | |
| `assets/data/umrah.json` | 75 | 75 | |
| `assets/data/common_mistakes.json` | 72 | 69 | |
| `assets/data/men_guidance.json` / `women_guidance.json` | 69 / 75 | 68 / 68 | |
| `assets/data/duas.json` | 81 | 56 | titles, notes, context; 21 verbatim duas not changed |
| `assets/data/fidya_rulings.json` | 42 | 32 | |
| `assets/data/checklist.json` | 26 | 26 | |
| `assets/data/religious_sources.json` | 26 | 26 | source names |
| `assets/data/quran.json` | 42 | 21 | references (surah names); 21 verses not changed |
| `assets/data/adhkar.json` | 15 | 10 | 5 verbatim adhkar not changed |
| `assets/data/home_hero.json` | 2 | 0 | owner-approved verse and reference: not touched |
| `lib/core/constants/app_locales.dart` | 1 | 1 | native language name `الْعَرَبِيَّةُ` |
| `lib/features/search/*.dart`, `lib/features/places/places_search.dart` | 58 | 0 | search keys: must stay bare (§3.3) |
| `lib/features/dev/…/design_system_screen.dart` | 3 | 0 | dev-only sample text |
| `lib/shared/widgets/*.dart` | 4 | 0 | doc comments and the `ع` badge |
| `tool/build_illustration_metadata.dart` | 178 | 163 literals | kept in step with `illustrations.json` (§9) |

---

## 3. Method

### 3.1 First pass — grammar, morphology, spelling, i‘rab and diacritics

1. **Inventory.** A script listed every string with an Arabic letter in the JSON, ARB and Dart files, with its file and path.
2. **Classification.**
   - **Editable:** every `ar` field of the trilingual content and every value in `app_ar.arb`.
   - **Protected, never edited:** verbatim religious text (`arabic.text` in `quran.json`, `hadith.json`, `duas.json` and `adhkar.json`, plus `home_hero.json`).
   - **Excluded:** search keys, photographer names, dev sample text, history logs, and Arabic words quoted inside Somali or English fields.
3. **De-duplication.** Identical strings were vocalized once, so one word always gets the same vowels.
4. **Diacritization.** Five batches, grouped by file so each batch had its context, were vocalized by AI linguist agents under one written rule set:
   - Analyse each sentence first.
   - Give full internal vowels and the case or mood ending from the word's position.
   - Write no mark on hamzat al-wasl. Write sun and moon letters correctly.
   - Write tanween fath before the final alif (ـًا).
   - Keep diptotes without tanween.
   - Change no word. Record every letter change and every doubt.
5. **Script checks on every output string:**
   - Remove the diacritics and compare: the letters must equal the original, otherwise the change must be in the notes.
   - Digits, Latin text, ﷺ, brackets, placeholders and ICU syntax must be unchanged.
   - No shadda without a vowel; no double vowels; no `اً` order; no bare words.
   - **Result: 1 letter change (noted), 0 unnoted changes, 0 placeholder changes.**
6. **Consistency check across batches.** 123 words had more than one vocalization. Each rare form was read in context. All were legitimate: a different word (سُنَّة / سَنَة, الْحَجَر / الْحِجْر, الرَّجُل / الرِّجْل, الْمُحْرِم / الْمَحْرَم), a different voice (يُحْرِمُ / يَحْرُمُ), or a different case.

### 3.2 Second pass — Qur’an, hadith, religious terms, meaning

1. **Verbatim texts re-checked against their sources.** The sources were downloaded again into the session scratchpad: Tanzil `quran-uthmani` and `quran-simple` from api.alquran.cloud, and hadith-api (fawazahmed0) from jsDelivr. Nothing was bundled into the app.

   | Text | Records | Result |
   |---|---|---|
   | Qur’an (`quran.json`) | 21 | 18 exact, 3 exact excerpts (one is the home verse in `quran-simple`) |
   | Hadith narrations (`hadith.json`) | 47 | 13 exact excerpts; 34 identical once the source's invisible direction marks (U+200F) are ignored |
   | Duas (`duas.json`) | 21 | 1 exact, 20 exact excerpts of their evidence |
   | Adhkar (`adhkar.json`) | 5 | 5 exact excerpts |
   | Home verse (`home_hero.json`) | 1 | exact excerpt of Al Imran 3:97 (`quran-simple`) |

   The same check after the edits gives the same result: **no verbatim religious text changed.**
2. **Qur’an, hadith or dua wording inside editable text.** The agents flagged every string that quotes or closely follows a verse, a hadith or a dua (84 strings, listed in A.3). None was vocalized by AI. Instead:
   - **14 strings** occur word for word in a verified source. Their vowels were **copied from that source** by script: Tanzil `quran-simple` for verses, hadith-api for hadith. The script then checked that only diacritics differ from the original. Punctuation added by the source was removed. The source's dotless yā’ in شىء was kept as ي.
   - **70 strings** do not occur word for word, being a summary, a paraphrase or a cut quote. They were **left exactly as they were, without diacritics**, for a qualified reviewer.
3. **Terminology and meaning.**
   - No ruling, school position, amount or term was changed.
   - Established terms are vocalized the same way everywhere: الْإِحْرَامُ، التَّلْبِيَةُ، طَوَافُ الْإِفَاضَةِ، السَّعْيُ، الْهَدْيُ، الْفِدْيَةُ، الْمُحْرِمُ، الْمِيقَاتُ، رُكْنٌ، وَاجِبٌ، سُنَّةٌ.

### 3.3 What was not changed, and why

- **Verbatim religious text** (101 records): it must stay identical to its source (licence, and the rule against unverified diacritics).
- **The source orthography of hadith-api** is kept, for example unvocalized `صلى الله عليه وسلم` and `رضى الله عنهما` inside narrations.
- **Search keys** (`search_terms.dart`, `search_text.dart`, `places_search.dart`): search strips diacritics before matching, so the keys must stay bare. Diacritized content is still found: searching لبيك finds لَبَّيْكَ (tested).
- **Photographer names** (`places.json` → `image.author`): these are real people's names as they gave them.
- **Somali and English fields**, including Arabic words quoted inside them.
- **Unit abbreviations** م and كم, and the one-letter `ع` language badge.

### 3.4 Conventions applied

- **Sentences:** full i‘rab, including the last word (وصل).
- **Isolated titles, labels and buttons:** full vowels, with the final letter in the case of an implied predicate (مرفوع), e.g. الْعُمْرَةُ، الْإِعْدَادَاتُ. Action buttons such as حذف and مسح are read as maṣdars.
- **ICU fragments inserted into other sentences** (`ritualName`, `saiPlace`, `compassPoint`): the same fragment appears after a preposition, as an object and as a predicate. Any fixed case ending would be wrong in some sentence, so these fragments use the pausal form (no final case vowel): الْحَجّ، حَجّ التَّمَتُّع، الْمَرْوَة، شَمَال شَرْق.
- **Hamzat al-wasl:** no mark on the alif. Where the article meets a wasl, the lām takes kasra (الِاسْتِعْدَادُ).
- **Demonstratives and الرحمن:** written هَذَا، ذَلِكَ، الرَّحْمَنِ, without the dagger alif.
- **Plural of خطوة:** خُطُوَات. **عرفات** takes tanween (عَرَفَاتٍ). **مزدلفة** and **عرنة** are diptotes.

---

## 4. Corrections

### 4.1 Diacritization

2,179 fields received full diacritics. Before-and-after examples:

| File · field | Before | After |
|---|---|---|
| `app_ar.arb` · `navHome` | الرئيسية | الرَّئِيسِيَّةُ |
| `app_ar.arb` · `progressLabel` | التقدم: {done} / {total} ({percent}٪) | التَّقَدُّمُ: {done} / {total} ({percent}٪) |
| `umrah.json` · intention | تُعقد نية العمرة عند الميقات، ومحلها القلب. | تُعْقَدُ نِيَّةُ الْعُمْرَةِ عِنْدَ الْمِيقَاتِ، وَمَحَلُّهَا الْقَلْبُ. |
| `hadith.json` · reference | صحيح البخاري، رقم ١ (ترقيم فتح الباري) — يُتحقق منه | صَحِيحُ الْبُخَارِيِّ، رَقْمُ ١ (تَرْقِيمُ فَتْحِ الْبَارِي) — يُتَحَقَّقُ مِنْهُ |
| `hadith.json` · narrator | عمر بن الخطاب | عُمَرُ بْنُ الْخَطَّابِ |
| `rulings.json` · position note | الإحرام (نية الدخول في النسك) ركن لا يصح النسك بدونه. والإحرام من الميقات واجب. | الْإِحْرَامُ (نِيَّةُ الدُّخُولِ فِي النُّسُكِ) رُكْنٌ لَا يَصِحُّ النُّسُكُ بِدُونِهِ. وَالْإِحْرَامُ مِنَ الْمِيقَاتِ وَاجِبٌ. |
| `places.json` · summary | المسجد الحرام أقدس بقاع الإسلام، تتوسطه الكعبة المشرفة، ويضم مقام إبراهيم وبئر زمزم والصفا والمروة. | الْمَسْجِدُ الْحَرَامُ أَقْدَسُ بِقَاعِ الْإِسْلَامِ، تَتَوَسَّطُهُ الْكَعْبَةُ الْمُشَرَّفَةُ، وَيَضُمُّ مَقَامَ إِبْرَاهِيمَ وَبِئْرَ زَمْزَمَ وَالصَّفَا وَالْمَرْوَةَ. |
| `illustrations.json` · legend | الحجر الأسود وخط البداية والنهاية | الْحَجَرُ الْأَسْوَدُ وَخَطُّ الْبِدَايَةِ وَالنِّهَايَةِ |
| `ihram_prohibitions.json` · point | ما سقط من الشعر بلا قصد، كالذي يسقط عند الغسل، فلا شيء فيه. | مَا سَقَطَ مِنَ الشَّعْرِ بِلَا قَصْدٍ، كَالَّذِي يَسْقُطُ عِنْدَ الْغُسْلِ، فَلَا شَيْءَ فِيهِ. |
| `women_guidance.json` · summary | تلبس المرأة ثيابها الساترة المعتادة بأي لون، ولا يلزمها لباس خاص. | تَلْبَسُ الْمَرْأَةُ ثِيَابَهَا السَّاتِرَةَ الْمُعْتَادَةَ بِأَيِّ لَوْنٍ، وَلَا يَلْزَمُهَا لِبَاسٌ خَاصٌّ. |
| `duas.json` · title (vowels from Tanzil 2:127) | ربنا تقبل منا | رَبَّنَا تَقَبَّلْ مِنَّا |
| `hadith.json` · note (vowels from Bukhari 1) | إنما الأعمال بالنيات. | إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ. |

### 4.2 Spelling, grammar, i‘rab and morphology

| Type | Where | Before | After | Reason |
|---|---|---|---|---|
| Spelling (hamza) | `special_circumstances.json`, wudu point | إن انتقض **وضوؤك** في الطواف فتوضأ. | إِنِ انْتَقَضَ **وُضُوءُكَ** فِي الطَّوَافِ فَتَوَضَّأْ. | A middle hamza after a long و is written on the line. |
| Grammar (plural agreement) | `app_ar.arb` · `bookmarksCount` | `other{{count} عنصرًا محفوظًا}` | `many{{count} عُنْصُرًا مَحْفُوظًا} other{{count} عُنْصُرٍ مَحْفُوظٍ}` | The counted noun is accusative after 11–99 and genitive after 100 and above. The string had no `many` branch, so 100 showed the accusative. A test was added. |
| Grammar (i‘rab in slots) | `app_ar.arb` · `ritualName`, `saiPlace`, `compassPoint` | case vowels fixed in the fragment | pausal fragment (§3.4) | One case ending cannot fit every sentence these fragments are inserted into, e.g. after a preposition in دليل {ritual} and as an object in هل تبدأ {next}. |
| Morphology (recorded, not changed) | `app_ar.arb` (counter button) | أنقص | أَنْقِصْ | The hamzat al-qaṭ‘ shows the form IV imperative of أَنْقَصَ, not form I (اُنْقُصْ). |

**No other word needed a letter change.** All other edits are diacritics only, as confirmed by the script check (§3.1).

---

## 5. Qur’an, hadith and dua protection

- No Qur’an, hadith, dua or dhikr text (`arabic.text`) was edited. All 101 still match their sources (§3.2).
- No religious meaning, ruling or piece of evidence was added or changed. No new religious content was introduced.
- Wording that quotes scripture inside an explanation got vowels only by copying them from a verified source (14 strings). Otherwise it was left untouched (70 strings).
- The owner-approved home verse (`home_hero.json`, status `owner_approved`) was not touched, so its approval stands.
- **Review history:** every changed record got a new revision and a history entry: *"Arabic language edit: full diacritics (tashkeel) and i‘rab added; … Meaning unchanged. AI edit; needs a qualified Arabic reviewer."*
  - No record was approved before this edit, so no approval was lost. The rule "any correction to previously approved religious content must trigger a new review" is kept, because each changed record now has a revision no reviewer has seen.
- `docs/CONTENT_APPROVAL_REGISTER.json` was refreshed with `tool/release_gate.dart --write-register`. Only revision numbers changed.
  - The release gate still blocks with the same findings as before: G01 531 production errors, G04 498 of 498 not approved, G06 4 open issues.

---

## 6. Arabic rendering

| Check | Result |
|---|---|
| Glyph coverage | IBM Plex Sans Arabic (UI) and Amiri (religious text) contain every diacritic used (U+064B–U+0652, U+0670, U+0653–U+0655). Amiri covers every character in the religious texts. Checked by reading the fonts' `cmap` tables. |
| Line height | **Changed.** When the app language is Arabic, UI text now has a minimum line height of 1.5 (`AppSizes.arabicMinLineHeight`), set once in `AppTheme.build`, so every component inherits it. Fully vowelled text has marks above and below the letters; the old 1.2 for labels left too little room. Religious text already used Amiri at 1.9. Somali and English are unchanged. |
| RTL | Unchanged: the whole UI is RTL in Arabic, and religious text is always RTL with locale `ar` (tests pass). |
| Overflow / clipping | `screens_overflow_test.dart`: every screen fits in Arabic, light and dark, at 320×568 with 2.0× text. All 626 tests pass. |
| Visual check | Checked in the app (web, profile build, 375×812, Arabic): Home, the Umrah guide and the language picker. Marks are clear, do not overlap, and are not clipped. Shaping is correct (e.g. الِاسْتِعْدَادُ، 8 خُطُوَاتٍ). Not checked on a physical Android or iOS device. |

---

## 7. Uncertain words and sentences

102 readings have two valid answers or depend on knowledge a reviewer should confirm. The chosen reading and the alternative for each are in **A.2**. Main groups:

- **Names:**
  - numbering editors after ترقيم (مُحَمَّدِ فُؤَادٍ عَبْدِ الْبَاقِي، أَحْمَدَ شَاكِرٍ، مُحْيِي الدِّينِ عَبْدِ الْحَمِيدِ);
  - narrators (يَعْمَر، مُضَرِّس، أُسَيْد، قَزَعَة);
  - the modern name زُبَيْر عَلِي زَئِي;
  - places: جُدَّة / جِدَّة, and names of lesser-known mosques and mountains.
- **Two valid readings:** حَجَّة / حِجَّة الْوَدَاعِ، يَسْدِلْنَ / يَسْدُلْنَ، اتَّزِرْ / ائْتَزِرْ، الثَّانِيَ عَشَرَ (or with a quiescent yā’), حِمَّص، أَنْمُلَة، مِظَلَّة، مِنْشَفَة.
- **Prohibition or negation** (لا + jussive or indicative) in summaries that echo a hadith (277, 300, 331, 541, 1202): these follow hadith wording, so they were left without diacritics (A.3). A reviewer should choose the reading, usually a prohibition, when vocalizing them from the source.
- **Case of words in apposition or with adverbial use:** عَكْسَ / عَكْسُ, and direction words (شَمَالَ، دَاخِلَ).

The notes from batch E are written in Arabic; the other notes are in English.

---

## 8. Content requiring qualified human review

1. **Every changed record (2,179 fields)** needs an Arabic reviewer: an AI edit is not a verification.
2. **84 strings with Qur’an, hadith or dua wording (A.3):**
   - 14 got their vowels from the source; a reviewer should confirm that the source and the cut are right.
   - 70 are still without diacritics, and a scholar should decide how to present them. Many hadith "topic notes" are really the wording of the narration, word for word or close to it.
3. **Wording that differs from the known text** (letters left unchanged, flagged by the agents):
   - `hadith.json` #206 has منهم where the narration has فمنا.
   - #228 has تم حجه where the source has أتم حجه.
   - #310 and #322 are shortened.
4. **Possible wrong reference** (`places.json`, #814, left without diacritics): "للطائفين والقائمين (البقرة 125)". Al-Baqara 125 reads وَالْعَاكِفِينَ; the wording with وَالْقَائِمِينَ is al-Hajj 26. Either the wording or the reference must be corrected by the content owner.
5. **Paraphrases of verses** (e.g. of al-Baqara 196 and al-Ma’ida 95, in `rulings.json`, `fidya_rulings.json` and `ihram_prohibitions.json`): left without diacritics. They are not Qur’an text and must not be shown as if they were.
6. **The 102 uncertain readings** in A.2.

---

## 9. Remaining issues

| # | Issue | Severity | Proposed action |
|---|---|---|---|
| AR-1 | No qualified Arabic reviewer has checked this edit | High | Have the review board's Arabic linguist review all changed records; approvals are entered only by reviewers |
| AR-2 | 70 strings with scripture-like wording have no diacritics | Medium | A scholar decides: quote from the verified source (with its diacritics) or rewrite as a clear summary |
| AR-3 | Wording differences and the al-Baqara 125 reference (§8.3–8.4) | High | Content owner corrects against the sources |
| AR-4 | `tool/build_illustration_metadata.dart` was already out of step with `illustrations.json` before this audit (36 Somali and 5 Arabic strings at the last commit) | Medium | Do **not** run the tool until it is synced. Running it would undo earlier reviewed edits. The Arabic strings changed in this audit were updated in both places. |
| AR-5 | Hadith narrations keep the source's style: `صلى الله عليه وسلم` and `رضى الله عنهما` are unvocalized, and `رضى` is written with a dotless yā’ | Low | Keep, to stay verbatim, or choose a vocalized edition with the board |
| AR-6 | Digits: ICU strings show Western digits (3 خُطُوَاتٍ) while hadith references use Arabic-Indic digits (رَقْمُ ١) | Low | Choose one style for Arabic; not changed, because it is a design decision |
| AR-7 | Rendering not checked on physical phones | Low | Check one Android and one iOS device in Arabic at the largest text size |

---

## 10. How to reproduce the checks

- The inventory, the batch outputs, the agents' notes, the source checks and the change log are in the session scratchpad. They are working files and are not part of the repository.
- The checks that matter are repeatable from the repository:
  - `flutter test`: the RTL, plural, overflow and screen tests.
  - `dart run tool/validate_content.dart`
  - `dart run tool/release_gate.dart`
  - A verbatim re-check of the 101 religious texts against Tanzil and hadith-api, using the method in `QURAN_VERIFICATION_REPORT.md` and `HADITH_VERIFICATION_REPORT.md`.

---

## Appendix A — Corrections, uncertain readings and religious wording

Numbers (#) are the audit's string IDs. "Used in" gives the first place the string appears, with a count of other places.

### A.1 Spelling, grammar and morphology

| # | Used in | Before | After | Reason |
|---|---|---|---|---|
| 1280 | app_ar.arb `counterDecrease` (+1) | أنقص | أَنْقِصْ | morphology: The hamzat qat' in the original points to the form IV imperative of أَنْقَصَ. Form I would be اُنْقُصْ. |
| 1565 | app_ar.arb `bookmarksCount` | other{{count} عنصرًا محفوظًا} | other{{count} عُنْصُرًا مَحْفُوظًا} | grammar: Not changed. This string has no 'many' branch, so 'other' covers 11-99 (accusative tamyiz, correct) and also 100, 1000… (where عُنْصُرٍ مَحْفُوظٍ in genitive is needed). Suggest adding many{…عُنْصُرًا مَحْفُوظًا} and other{…عُنْصُرٍ مَحْفُوظٍ}. |
| 1105 | special_circumstances.json `r[11].points[0]` | وضوؤك | وُضُوءُكَ | spelling: همزة متوسطة بعد واو مدّ ساكنة تُكتب على السطر (وضوءُك)، لا على الواو. |

### A.2 Uncertain readings (chosen reading, with the alternative)

| # | Used in | Word or phrase | Chosen | Reason / alternative |
|---|---|---|---|---|
| 0 | adhkar.json `r[0].title` | سيد الاستغفار | سَيِّدُ الِاسْتِغْفَارِ | The name of a known dhikr taken from hadith wording, used here as a title. Diacritized as a title. Flagged so the reviewer can match it to the source. |
| 16 | checklist.json `items[0].note` | صلاحيته | صَلَاحِيَتِهِ | Dictionary form صَلَاحِيَة has a light ya. صَلَاحِيَّة with shadda is also widely used. |
| 13 | checklist.json `categories[3].title` | الإلكترونية | الْإِلِكْتِرُونِيَّةُ | Loanword. I used the common vocalization إِلِكْتِرُونِيّ; أَلِكْتْرُونِيّ is also seen. Same choice in 1670. |
| 35 | checklist.json `items[17].title` | مظلة | مِظَلَّةٌ | مِظَلَّة (instrument noun) chosen; مَظَلَّة is also attested. |
| 15 | checklist.json `items[0].title` | ساري المفعول | سَارِي الْمَفْعُولِ | Manqus noun as mudaf, so the ya is kept with an implied damma and gets no mark. |
| 938 | quran.json `r[0].reference` | آل عمران / البقرة … | آلُ عِمْرَانَ / الْبَقَرَةُ … | Surah names in references (938-958) get raf' as labels, with an implied مبتدأ such as هذه سورة. عمران is a diptote, so it takes fatha as mudaf ilayh. |
| 965 | religious_sources.json `sources[3].author` | السجستاني | السِّجِسْتَانِيُّ | Best-known reading. السِّجِسْتانيّ/السِّجْزِيّ variants exist. |
| 966 | religious_sources.json `sources[4].title` | الترمذي | التِّرْمِذِيِّ | Most common reading التِّرْمِذِيّ. Alternatives: التُّرْمُذِيّ and التَّرْمِذِيّ. Same in 967. |
| 970 | religious_sources.json `sources[6].title` | ماجه | مَاجَهْ | Standard: final ha is pronounced and takes sukun. The name is indeclinable. |
| 971 | religious_sources.json `sources[6].author` | محمد بن يزيد ابن ماجه | مُحَمَّدُ بْنُ يَزِيدَ ابْنُ مَاجَهْ | ابن ماجه describes محمد, not يزيد, so it follows محمد in raf' (ابْنُ). The alif is kept as in the original. |
| 969 | religious_sources.json `sources[5].author` | الرحمن | الرَّحْمَنِ | Written without the dagger alif (الرَّحْمَٰنِ), to match هَذَا/هَذِهِ/ذَلِكَ, which are also written without it across the batch. Add dagger alifs everywhere if the house style wants them. |
| 973 | religious_sources.json `sources[8].title` | مشروع تنزيل | مَشْرُوعِ تَنْزِيلٍ | Tanzil, the project name, is treated as a fully declinable masculine name, so it takes tanween. Treating it as an indeclinable title (تَنْزِيلْ) is also possible. Same in 974. |
| 976 | religious_sources.json `sources[9].author` | الكاساني | الْكَاسَانِيُّ | Common reading. Also known as الكاشاني. Letters kept as given. |
| 984 | religious_sources.json `sources[14].title` | ترجمة مسودة | تَرْجَمَةٌ مُسَوَّدَةٌ | Read as noun + descriptive noun (a draft translation). The idafa reading تَرْجَمَةُ مُسَوَّدَةٍ (translation of a draft) changes the meaning. |
| 1262 | app_ar.arb `themeSystem` | حسب الهاتف | حَسَبَ الْهَاتِفِ | حَسَبَ is adverbial (according to). حَسْبَ is also used. |
| 1316 | app_ar.arb `stepCount` | خطوات | خُطُوَاتٌ | Plural of خُطْوَة. I used خُطُوَات throughout the batch. خُطَوَات and خُطْوَات are also correct. |
| 1324 | app_ar.arb `ritualName` | {ritual} select values | الْعُمْرَةِ / الْحَجِّ / حَجِّ التَّمَتُّعِ … | These values are inserted into other strings. Most uses need jarr (في {ritual}، دليل {ritual}، جلسة {ritual}، خطوات {ritual}), so they got kasra. In 1444 (هل تبدأ {next}) the slot needs nasb, so that sentence will show a… |
| 1487 | app_ar.arb `saiPlace` | {place} select values | الصَّفَا / الْمَرْوَةِ | Every known use is after a preposition (إلى، عند، من), so المروة gets kasra. الصفا shows no case ending. |
| 1346 | app_ar.arb `guidedModeIntro` | إنترنت | إِنْتَرْنِتْ | Loanword. The indefinite form is left indeclinable with sukun (also 1361, 1581). With the article it is declined (الْإِنْتَرْنِتِ in 1362, 1608, 1653). |
| 1421 | app_ar.arb `duaKind` | النسك | النُّسُكِ | نُسُك chosen everywhere (1421, 1422, 1443, 1496). نُسْك is also correct. |
| 1483 | app_ar.arb `counterUndo` | تراجع | تَرَاجُعٌ | Undo button read as a masdar, like the other action labels (حَذْفٌ، تَعْدِيلٌ). The imperative تَرَاجَعْ is also possible. Same in 1542. |
| 1284 | app_ar.arb `clearSearch` (+1) | مسح | مَسْحٌ | Button read as a masdar. The original has no alif for the imperative امسح. |
| 1508 | app_ar.arb `progressStatusActive` | قيد التقدم | قَيْدَ التَّقَدُّمِ | قَيْدَ is used adverbially (in progress). |
| 1517 | app_ar.arb `progressNoValidity` | وحتى بلوغ | وَحَتَّى بُلُوغُ | حتى means 'even' (ابتدائية) here, so بلوغ is the مبتدأ and takes damma. If حتى were read as a preposition it would be بُلُوغِ, but the sentence needs a subject. |
| 1570 | app_ar.arb `bookmarksUnavailable` | few{{count} عناصر محفوظة غير متاحة | few{{count} عَنَاصِرَ مَحْفُوظَةٍ غَيْرُ مُتَاحَةٍ | Number + genitive plural (diptote, so fatha), and غَيْرُ is the predicate. |
| 1589 | app_ar.arb `verifyStatusBody` | بـ«مسودة — لم يُتحقق منها» | بِـ«مُسَوَّدَةٌ — لَمْ يُتَحَقَّقْ مِنْهَا» | Quoted label kept as cited (حكاية) in its nominative form. Grammatically it could also be بِـ«مُسَوَّدَةٍ…». |
| 1599 | app_ar.arb `privacyNoAdsTitle` | لا إعلانات | لَا إِعْلَانَاتِ | The noun of لا النافية للجنس is a sound feminine plural, so it is mabni on kasra. Fatha (لَا إِعْلَانَاتَ) is also allowed. |
| 1604 | app_ar.arb `privacyStoredBody` | لكن النسخ | لَكِنَّ النَّسْخَ | Read as heavy لَكِنَّ, so its noun is accusative. The light reading لَكِنِ النَّسْخُ is also valid. |
| 1532 | app_ar.arb `progressReadOnly` | لكن لا تُحفظ | لَكِنْ لَا تُحْفَظُ | Followed by a verb, so it is light لَكِنْ. |
| 1654 | app_ar.arb `compassPoint` | شمال شرق … | شَمَالُ شَرْقٍ / جَنُوبُ غَرْبٍ … | Compound directions read as idafa in the nominative, like the single directions (شَمَالٌ). If they are inserted after a preposition, the case will be wrong. |
| 1629 | app_ar.arb `placesMeters` | م / كم | م / كم | Abbreviations for metres and kilometres left without diacritics (also in 1630 and 1644). |
| 1669 | app_ar.arb `contactWhatsApp` | واتساب | وَاتْسَابْ | Brand name. Vocalized as it is pronounced, with no case ending. |
| 1632 | app_ar.arb `mapAreaName` | عرفات / مزدلفة | عَرَفَاتٌ / مُزْدَلِفَةُ | Standalone map labels in the nominative. عرفات takes tanween as a sound feminine plural (as in Quran 2:198). مزدلفة is a diptote (no tanween). |
| 1486 | app_ar.arb `counterTawafDirection` | عكس اتجاه | عَكْسَ اتِّجَاهِ | The note in parentheses is read as accusative (حال/ظرف-like). The nominative (أي: عَكْسُ) is also defensible. |
| 9 | adhkar.json `r[4].context` | اختلاف رواة | اخْتِلَافُ رُوَاةٍ | مبتدأ مؤخر, with فيه as the fronted predicate. رُوَاة is the plural of رَاوٍ. |
| 110 | duas.json `categories[1].note` | غير التلبية | غَيْرُ التَّلْبِيَةِ | Exception after a complete negated sentence: chose غَيْرُ as badal (preferred); غَيْرَ (accusative of exception) is also correct. Same in 140. |
| 114 | duas.json `categories[4].note` | لا دعاء مخصوص | لَا دُعَاءَ مَخْصُوصَ | Adjective of the noun of لا النافية للجنس: chose مَخْصُوصَ (indeclinable, agreeing with the noun); مَخْصُوصًا is equally valid. Same in 116 and 126. |
| 125 | duas.json `r[1].title` | اليماني | الْيَمَانِيِّ | Chose الْيَمَانِيِّ with shadda (common usage); the lighter form الْيَمَانِي without shadda is also attested. Same in 126 and 816. |
| 814 | places.json `r[1].sections[0].paragraphs[0]` | للطائفين والقائمين (البقرة 125) | (wording unchanged) | Reference check, nothing changed: al-Baqara 125 reads للطائفين والعاكفين; للطائفين والقائمين is al-Hajj 26. Either the reference or the wording may need review by the content owner. |
| 819 | places.json `r[1].sections[1].paragraphs[0]` | قريش | قُرَيْشٌ | Treated as a triptote (the tribe, masculine); قُرَيْشُ as a diptote (the qabila, feminine) is also used. Same in 888. |
| 821 | places.json `r[2].summary` | حراء | حِرَاءٍ | Treated as a masculine triptote (most common); حِرَاءَ as a diptote is also attested. Same in 822, 827, 828. |
| 837 | places.json `r[6].names` | المعلاة | الْمَعْلَاةِ | Chose the common reading al-Ma'lah (الْمَعْلَاة). Same in 838 and 884. |
| 852 | places.json `r[8].sections[0].bullets[0]` | الحمص | الْحِمَّصِ | Both الْحِمَّص and الْحِمِّص are correct; chose الْحِمَّص. |
| 869 | places.json `r[12].sections[0].bullets[0]` | داخل حدود | دَاخِلَ حُدُودِ | Read as an adverb of place (predicate); دَاخِلُ (active participle as predicate) is also possible. The same adverb reading is used for داخلَ/خارجَ in 878 and 880. |
| 870 | places.json `r[12].sections[0].bullets[1]` | عُرنة | عُرَنَةَ | Standard reading ʿUranah, treated as a diptote; kept the original damma. Same in 878. |
| 878 | places.json `r[14].sections[0].paragraphs[0]` | مقدمة | مُقَدِّمَةُ | Chose مُقَدِّمَة (the usual form for the front part); مُقَدَّمَة is also used. |
| 886 | places.json `r[17].names` | الحديبية | الْحُدَيْبِيَةُ | Chose the light ya (al-Shafi'i's preference); الْحُدَيْبِيَّة with shadda is also common. Same in 887. |
| 902 | places.json `r[19].sections[1].paragraphs[0]` | أفسح | أَفْسِحْ | Kept the original letters (form IV أَفْسِحْ). The form I imperative افْسَحْ is more common in classical usage; I did not change it. |
| 904 | places.json `r[20].names` | قباء | قُبَاءٍ | Treated as a triptote as instructed; قُبَاءَ as a diptote is also attested. Same in 905, 930, 931. |
| 924 | places.json `r[25].summary` | منطقة | مِنْطَقَةُ | Chose the dictionary form مِنْطَقَة; the modern مَنْطِقَة is also widely used. |
| 932 | places.json `r[28].names` | أبيار علي | أَبْيَارُ عَلِيٍّ | Common name of the place (أبيار = colloquial plural of بئر); vocalized as commonly pronounced. Same in 933. |
| 933 | places.json `r[28].summary` | ومنه يُحرم | وَمِنْهُ يُحْرِمُ | Read as active with an implied subject (the people of Medina and those passing by). The impersonal passive يُحْرَمُ is also possible. |
| 200 | hadith.json `r[1].reference` | ترقيم محمد فؤاد عبد الباقي | تَرْقِيمُ مُحَمَّدِ فُؤَادٍ عَبْدِ الْبَاقِي | Followed the given model (مُحَمَّدُ فُؤَادٍ عَبْدُ الْبَاقِي) put in the genitive after ترقيم. If محمد فؤاد is read as one compound first name, the alternative is مُحَمَّد فُؤَاد عَبْدِ الْبَاقِي. Used the same form in 2… |
| 225 | hadith.json `r[13].reference` | أحمد شاكر | أَحْمَدَ شَاكِرٍ / أَحْمَدُ شَاكِرٍ | شاكر is the father's name. Treated it as genitive (implied ابن), the same way as فُؤَادٍ. Another accepted reading treats it as a badal that follows أحمد's case (أَحْمَدُ شَاكِرٌ in 249). Used the same form in 248, 249, … |
| 223 | hadith.json `r[12].reference` | محيي الدين عبد الحميد | مُحْيِي الدِّينِ عَبْدِ الْحَمِيدِ | Genitive after ترقيم. عبد الحميد is read as genitive, standing for (ابن) عبد الحميد or as a badal. Used the same form in every Abu Dawud reference. |
| 208 | hadith.json `r[4].explanation.text` | حجة الوداع | حَجَّةِ الْوَدَاعِ | Both حَجَّة and حِجَّة are correct. Chose the more common reading حَجَّة here and in 218, 220, 341. |
| 222 | hadith.json `r[12].narrator` (+1) | يعمر | يَعْمَرَ | The usual reading is يَعْمَر (diptote, so it takes fatha in the genitive). يَعْمُر is also reported. |
| 226 | hadith.json `r[14].narrator` | مضرس | مُضَرِّسٍ | عروة بن مُضَرِّس al-Ta'i, standard reading. A scholar should confirm it. |
| 249 | hadith.json `r[24].explanation.text` | زبير علي زئي | زُبَيْرُ عَلِي زَئِي | Modern Pakistani name (Zubair Ali Zai). It does not fit Arabic declension, so علي and زئي were left without case endings. The vowels are an approximation. |
| 260 | hadith.json `r[29].narrator` | أبو أسيد | أَبُو أُسَيْدٍ | Abu Usayd al-Sa'idi is usually read أُسَيْد (diminutive). أَسِيد is a rarer reading. |
| 334 | hadith.json `r[61].narrator` | قزعة | قَزَعَةُ | Qaza'a ibn Yahya, standard reading قَزَعَة. A scholar should confirm it. |
| 324 | hadith.json `r[56].explanation.text` | يسدلن | يَسْدِلْنَ | سَدَلَ has both يَسْدِلُ and يَسْدُلُ. Chose يَسْدِلْنَ; يَسْدُلْنَ is equally correct. |
| 1039 | rulings.json `r[51].positions[0].note` | فإن لم يرجع فيحرم منه | فَيُحْرِمَ | Read it as subjunctive after the causal fa that follows a negation. Jussive by conjunction with يرجعْ (فَيُحْرِمْ) is also possible. |
| 1025 | rulings.json `r[15].positions[0].note` (+2) | الثاني عشر / الثالث عشر | الثَّانِيَ عَشَرَ / الثَّالِثَ عَشَرَ | Compound ordinal, indeclinable with fatha on both parts in every position. A fatha on the ya of الثاني is the common form; الثَّانِي عَشَرَ with a quiescent ya is also accepted. Used the same form in 1026, 1027, 1028. |
| 277 | hadith.json `r[36].explanation.text` | ولا تنتقب المرأة ... ولا تلبس | وَلَا تَنْتَقِبِ ... وَلَا تَلْبَسِ | Read as a prohibition (jussive), as in the hadith wording. A plain negation (تَنْتَقِبُ / تَلْبَسُ) is also possible in a descriptive summary. |
| 36 | common_mistakes.json `r[0].mistake` | جدة | جُدَّةَ | Chose جُدَّة (common modern reading), diptote after مِنْ; alternative جِدَّة is also heard. |
| 54 | common_mistakes.json `r[6].mistake` | طوال | طَوَالَ | ظرف منصوب; طِوَال is also used. |
| 63 | common_mistakes.json `r[9].mistake` | شعرات | شَعَرَاتٍ | Plural of شَعَرَة (single hair); same in 65 and 513. |
| 72 | common_mistakes.json `r[12].mistake` | منشفة | مِنْشَفَةٍ | مِنْشَفَة (instrument pattern); مَنْشَفَة also heard. |
| 73 | common_mistakes.json `r[12].correct` | مظلة | مِظَلَّةٍ | مِظَلَّة (umbrella, instrument pattern); مَظَلَّة (shelter) also valid. Same in 537, 538. Imperative written اسْتَظِلَّ (اسْتَظْلِلْ also valid). |
| 85 | common_mistakes.json `r[16].correct` | عكس | عَكْسَ | منصوب (ظرف/مفعول مطلق) after أي. Same in 579, 633, 711. In 637/638 used عَكْسُ as predicate/label. |
| 87 | common_mistakes.json `r[17].mistake` | والتزاحم الخطير | وَالتَّزَاحُمُ الْخَطِيرُ | Read as joined to اعتقادُ (crowding is a mistake in its own right). Joining it to صعودِ (وَالتَّزَاحُمِ الْخَطِيرِ) is also possible. |
| 103 | common_mistakes.json `r[22].correct` | الحمص | الْحِمَّصِ | Chose حِمَّص; حِمِّص is also correct. Same in 698, 700. |
| 106 | common_mistakes.json `r[23].correct` | أنملة | أَنْمُلَةٍ | Chose أَنْمُلَة; أُنْمُلَة and أَنْمَلَة also attested. Same in 667, 668. |
| 169 | fidya_rulings.json `r[0].details[1].text` | «محظورات الإحرام» | «مَحْظُورَاتِ الْإِحْرَامِ» | Section title read as object of انْظُرْ (نصب بالكسرة). Keeping the title form (مَحْظُورَاتُ) is the alternative. Same choice in 195. |
| 195 | fidya_rulings.json `r[4].points[0]` | «محظورات الإحرام — الجماع» | «مَحْظُورَاتِ الْإِحْرَامِ — الْجِمَاعِ» | Majrur after فِي, sub-title in the same case. The title form with damma is possible. |
| 506 | ihram_prohibitions.json `r[0].points[0]` | الغسل | الْغُسْلِ | Chose الْغُسْل (full bath). الْغَسْل (washing) is also possible. |
| 520 | ihram_prohibitions.json `r[1].details[7].text` | فأكثر | فَأَكْثَرُ | Joined to ثَلَاثَةُ (diptote, marfu'). فَأَكْثَرَ (حال) is also common. |
| 559 | ihram_prohibitions.json `r[7].details[1].text` | الرجعة | الرَّجْعَةُ | الرِّجْعَة also correct. |
| 565 | ihram_prohibitions.json `r[7].details[7].text` | ميمونة | مَيْمُونَةَ | Proper name, diptote (feminine), no tanween. |
| 568 | ihram_prohibitions.json `r[8].title` | مقدماته | مُقَدِّمَاتُهُ | مُقَدِّمَات (preliminaries); مُقَدَّمَات also used. Same in 569. |
| 607 | illustrations.json `r[5].legend[4].text` | يلملم | يَلَمْلَمُ | Place name, diptote; أَلَمْلَم is a variant name. |
| 613 | illustrations.json `r[6].legend[3].text` | تعلم الخطوات | تَعَلُّمُ الْخُطُوَاتِ | Read as a masdar label, like the other legend items. The imperative تَعَلَّمِ الْخُطُوَاتِ is possible. |
| 694 | illustrations.json `r[30].description` | (ليلة العاشر) | (لَيْلَةَ الْعَاشِرِ) | ظرف زمان. Could be the label form لَيْلَةُ. Other day labels such as (الثَّامِنُ) and (التَّاسِعُ) are marfu' as نعت/بدل. |
| 579 | illustrations.json `r[0].description` | والكعبة عن يسار | وَالْكَعْبَةُ | Read as a حال clause (marfu'). Joining it to the اسم of أنّ (وَالْكَعْبَةَ) is possible. Same treatment in 633, 637, 711. |
| 382 | hajj_ifrad.json `guide.sections[8].title` (+2) | الثاني عشر | الثَّانِيَ عَشَرَ | مركّب مبني على فتح الجزأين؛ يجوز تسكين الياء (الثَّانِيْ عَشَرَ). اخترتُ الفتح، وطُبّق ذلك على 384، 456، 457، 458، 459، 460. |
| 423 | hajj_ifrad.json `guide.steps[6].location` (+4) | عرفات | عَرَفَاتٌ | عرفات عَلَم بصيغة جمع المؤنث يُنوَّن على الأشهر (مِنْ عَرَفَاتٍ)؛ ويجوز ترك التنوين. وطُبّق على 424، 426، 429. |
| 426 | hajj_ifrad.json `guide.steps[6].actions[1].text` (+2) | داخل | دَاخِلَ | جُعل ظرفًا خبرًا لأنّ؛ ويجوز دَاخِلٌ (اسم فاعل خبرًا لأنّ). |
| 455 | hajj_ifrad.json `guide.steps[13].orderNote` (+8) | والإنابة | وَالْإِنَابَةُ | عُطفت على «أوقات» (مرفوع)، والمعنى: الإنابة نفسها محلّ بحث؛ ويحتمل الجرّ عطفًا على «الرمي» (وَالْإِنَابَةِ). |
| 736 | men_guidance.json `r[0].points[0]` | اتّزر | اتَّزِرْ | أُبقي كما هو؛ الأفصح عند بعض اللغويين ائْتَزِرْ، و«اتّزر» مستعمل وارد في الحديث. |
| 738 | men_guidance.json `r[0].points[2]` | الخاتم | الْخَاتَمِ | يجوز الْخَاتِمِ بكسر التاء؛ اخترتُ الفتح. |
| 755 | men_guidance.json `r[3].summary` | المنشفة | الْمِنْشَفَةِ | اسم آلة على مِفْعَلة؛ يُسمع أيضًا الْمَنْشَفَةِ. |
| 769 | men_guidance.json `r[5].points[0]` | الشامبو | الشَّامْبُو | كلمة معرَّبة مبنية لا تظهر عليها الحركة؛ ضُبطت بالسكون على الميم والمدّ في آخرها. |
| 1053 | special_circumstances.json `r[0].points[0]` | الحيض | الْحَيْضُ | عنوان فرعي داخل علامتي التنصيص بعد الشرطة، فضُبط بالرفع على أنه عنوان مستقل؛ ويجوز الجرّ (الْحَيْضِ) إن عُدّ تابعًا لما قبله. |
| 1059 | special_circumstances.json `r[2].summary` | منسك | مَنْسَكٍ | يجوز مَنْسِك بكسر السين؛ اخترتُ الفتح وطُبّق على 1071، 1078، 1079، 1083، 1084. |
| 1073 | special_circumstances.json `r[5].title` | الكراسي | الْكَرَاسِيِّ | يجوز تشديد الياء وتخفيفها (الْكَرَاسِي)؛ اخترتُ التشديد. وطُبّق على 1075. |
| 1171 | umrah.json `guide.steps[5].instructions[2].text` | اليماني | الْيَمَانِيُّ | يجوز التشديد (الْيَمَانِيُّ) والتخفيف (الْيَمَانِي)؛ اخترتُ التشديد. |
| 1188 | umrah.json `guide.steps[7].instructions[1].text` | أنملة | أَنْمُلَةٍ | فيها لغات (أَنْمُلة، أُنْمُلة، أَنْمَلة...)؛ اخترتُ الأشهر أَنْمُلَة. وطُبّق على 1224. |
| 1202 | women_guidance.json `r[2].summary` | تسدل | تَسْدُلَ | سَدَلَ يَسْدُلُ ويَسْدِلُ؛ اخترتُ الضم. |
| 1225 | women_guidance.json `r[5].points[1]` | محرم | مَحْرَمٌ | بمعنى القريب المَحْرَم (السياق: يقصّ لها محرم أو امرأة)، لا المُحْرِم بالنسك. وكذلك 1252، 1253، 1255، 1256: الْمَحْرَم. |
| 1239 | women_guidance.json `r[7].points[0]` | نفست | نُفِسَتْ | في الولادة يقال نُفِسَتْ ونَفِسَتْ؛ اخترتُ المبني للمجهول كما في رواية الحديث المشهورة. |
| 1249 | women_guidance.json `r[9].details[0].text` | ترفض | تَرْفُضُ | رَفَضَ يَرْفُضُ ويَرْفِضُ؛ اخترتُ الضم. وطُبّق على 1251. |

### A.3 Strings with Qur’an, hadith or dua wording

| # | Used in | Text (start) | Treatment |
|---|---|---|---|
| 2 | adhkar.json `r[1].title` | بسم الله الذي لا يضر مع اسمه شيء | vowels copied from ara-abudawud_5088 |
| 46 | common_mistakes.json `r[3].correct` | لم يثبت دعاء خاص لكل شوط، فاذكر الله وادعه بما شئت، ويُروى بين الركنين… | **left without diacritics** |
| 88 | common_mistakes.json `r[17].correct` | عرفة كلها موقف، فادعُ في أي مكان داخل حدودها. | **left without diacritics** |
| 95 | common_mistakes.json `r[19].explanation` | قال النبي ﷺ «الصلاة أمامك»، والجمع واجب عند الحنفية وسنة عند غيرهم. | **left without diacritics** |
| 131 | duas.json `r[4].title` | خير الدعاء دعاء يوم عرفة | vowels copied from ara-tirmidhi_3585 |
| 132 | duas.json `r[4].context` | «خير الدعاء دعاء يوم عرفة» (الترمذي ٣٥٨٥)، وقال الترمذي: حسن غريب، وفي… | **left without diacritics** |
| 148 | duas.json `r[12].context` | الآية تأمر بالذكر، ولم يرد فيه لفظ محدد. وبعد الفجر استقبل النبي ﷺ الق… | **left without diacritics** |
| 151 | duas.json `r[14].title` | ربنا تقبل منا | vowels copied from quran-simple 2:127 |
| 153 | duas.json `r[15].title` | ربنا لا تؤاخذنا | vowels copied from quran-simple 2:286 |
| 155 | duas.json `r[16].title` | ربنا لا تزغ قلوبنا | vowels copied from quran-simple 3:8 |
| 157 | duas.json `r[17].title` | ربنا ظلمنا أنفسنا | vowels copied from quran-simple 7:23 |
| 159 | duas.json `r[18].title` | اللهم أعني على ذكرك | vowels copied from ara-abudawud_1522 |
| 161 | duas.json `r[19].title` | اللهم إنك عفو | vowels copied from ara-tirmidhi_3513 |
| 184 | fidya_rulings.json `r[2].points[0]` | من لم يجد صام ثلاثة أيام في الحج وسبعة إذا رجع. | **left without diacritics** |
| 186 | fidya_rulings.json `r[2].details[0].text` | المتمتع والقارن من غير حاضري المسجد الحرام. | **left without diacritics** |
| 190 | fidya_rulings.json `r[3].summary` | جزاء الصيد مثله من النعم أو قيمته طعامًا أو عدله صيامًا. | **left without diacritics** |
| 191 | fidya_rulings.json `r[3].points[0]` | يحكم بالمثل ذوا عدل. | **left without diacritics** |
| 199 | hadith.json `r[0].explanation.text` (+1) | إنما الأعمال بالنيات. | vowels copied from ara-bukhari_1 |
| 206 | hadith.json `r[3].explanation.text` | منهم من أهلّ بعمرة، ومنهم من أهلّ بحج وعمرة، ومنهم من أهلّ بالحج — الأ… | **left without diacritics** |
| 220 | hadith.json `r[10].explanation.text` (+1) | تمتع النبي ﷺ في حجة الوداع بالعمرة إلى الحج وأهدى. | **left without diacritics** |
| 224 | hadith.json `r[12].explanation.text` (+1) | «الحج عرفة». | vowels copied from ara-tirmidhi_889 |
| 228 | hadith.json `r[14].explanation.text` | من شهد صلاتنا هذه بمزدلفة وقد وقف بعرفة ليلًا أو نهارًا فقد تم حجه. | **left without diacritics** |
| 233 | hadith.json `r[16].explanation.text` | ما سئل يوم النحر عن شيء قُدّم ولا أُخّر إلا قال: «افعل ولا حرج». | **left without diacritics** |
| 242 | hadith.json `r[21].explanation.text` (+1) | أُمر الناس أن يكون آخر عهدهم بالبيت إلا أنه خُفّف عن الحائض. | vowels copied from ara-bukhari_1755 |
| 249 | hadith.json `r[24].explanation.text` | خير الدعاء دعاء يوم عرفة. قال الترمذي: حسن غريب، وذكر أن أحد رواته ليس… | **left without diacritics** |
| 251 | hadith.json `r[25].explanation.text` | المواقيت: ذو الحليفة والجحفة وقرن المنازل ويلملم، ومن كان دونهن فمن أه… | **left without diacritics** |
| 253 | hadith.json `r[26].explanation.text` | كانت عائشة تطيّب النبي ﷺ لإحرامه حين يحرم. | **left without diacritics** |
| 256 | hadith.json `r[27].explanation.text` | تجرّد النبي ﷺ لإهلاله واغتسل. | **left without diacritics** |
| 264 | hadith.json `r[30].explanation.text` | قبّل عمر الحجر الأسود وقال: لولا أني رأيت النبي ﷺ يقبّلك ما قبّلتك. | **left without diacritics** |
| 266 | hadith.json `r[31].explanation.text` | كان النبي ﷺ يخبّ ثلاثة أطواف من السبع أول ما يطوف حين يقدم مكة. | **left without diacritics** |
| 268 | hadith.json `r[32].explanation.text` | لم يكن النبي ﷺ يستلم من البيت إلا الركنين اليمانيين. | **left without diacritics** |
| 270 | hadith.json `r[33].explanation.text` | كان النبي ﷺ كلما أتى الركن أشار إليه وكبّر. | **left without diacritics** |
| 273 | hadith.json `r[34].explanation.text` | طاف النبي ﷺ مضطبعًا. | vowels copied from ara-abudawud_1883 |
| 275 | hadith.json `r[35].explanation.text` | ليس على النساء حلق، إنما على النساء التقصير. | **left without diacritics** |
| 277 | hadith.json `r[36].explanation.text` | ما لا يلبسه المحرم: القميص والسراويلات والعمائم والبرانس والخفاف، إلا … | **left without diacritics** |
| 280 | hadith.json `r[37].explanation.text` | كعب وقد آذته هوام رأسه: أذن له النبي ﷺ أن يحلق ويصوم ثلاثة أيام أو يطع… | **left without diacritics** |
| 282 | hadith.json `r[38].explanation.text` | رجل محرم مات بعرفة: لا يُحنَّط ولا يُخمَّر رأسه فإنه يُبعث يوم القيامة… | **left without diacritics** |
| 284 | hadith.json `r[39].explanation.text` | عائشة وهي حائض: افعلي ما يفعل الحاج غير ألا تطوفي بالبيت حتى تطهري. | **left without diacritics** |
| 286 | hadith.json `r[40].explanation.text` | استأذنت سودة النبي ﷺ ليلة جمع وكانت ثقيلة ثبطة فأذن لها. | vowels copied from ara-bukhari_1680 |
| 288 | hadith.json `r[41].explanation.text` | كان ابن عباس ممن قدّم النبي ﷺ ليلة المزدلفة في ضعفة أهله. | **left without diacritics** |
| 291 | hadith.json `r[42].explanation.text` | يوم النحر لمن قدّم أو أخّر جاهلًا: افعل ولا حرج. | **left without diacritics** |
| 296 | hadith.json `r[44].explanation.text` | أم سلمة وهي شاكية: قال لها النبي ﷺ: طوفي من وراء الناس وأنت راكبة. | **left without diacritics** |
| 298 | hadith.json `r[45].explanation.text` | ضباعة بنت الزبير وهي وجعة: قال لها النبي ﷺ: حجّي واشترطي. | **left without diacritics** |
| 300 | hadith.json `r[46].explanation.text` | لا تسافر المرأة إلا مع ذي محرم، وأُمر رجل كانت امرأته تريد الحج أن يخر… | **left without diacritics** |
| 302 | hadith.json `r[47].explanation.text` | أُحصر النبي ﷺ فحلق رأسه ونحر هديه حتى اعتمر عامًا قابلًا. | **left without diacritics** |
| 310 | hadith.json `r[50].explanation.text` | السهو في الصلاة: قال النبي ﷺ إنما أنا بشر أنسى، وسجد سجدتين. | **left without diacritics** |
| 313 | hadith.json `r[51].explanation.text` | في الطريق من عرفات إلى المزدلفة: قال النبي ﷺ: الصلاة أمامك. | **left without diacritics** |
| 318 | hadith.json `r[53].explanation.text` | رمى ابن مسعود جمرة العقبة بسبع حصيات يكبّر مع كل حصاة. | **left without diacritics** |
| 320 | hadith.json `r[54].explanation.text` | نفست أسماء بنت عميس بالشجرة فأُمرت أن تغتسل وتُهلّ. | **left without diacritics** |
| 322 | hadith.json `r[55].explanation.text` | الحائض والنفساء إذا أتتا على الوقت تغتسلان وتحرمان وتقضيان المناسك غير… | **left without diacritics** |
| 328 | hadith.json `r[58].explanation.text` | إن الله وضع عن أمتي الخطأ والنسيان وما استُكرهوا عليه. | vowels copied from ara-ibnmajah_2045 |
| 331 | hadith.json `r[59].explanation.text` (+1) | لا يَنكح المحرم ولا يُنكح ولا يخطب. | **left without diacritics** |
| 333 | hadith.json `r[60].explanation.text` | كان النبي ﷺ إذا استوى على بعيره خارجًا إلى سفر كبّر ثلاثًا وقرأ آيتي ا… | **left without diacritics** |
| 336 | hadith.json `r[61].explanation.text` | ودّع ابن عمر رجلًا كما كان النبي ﷺ يودّع: أستودع الله دينك… | **left without diacritics** |
| 344 | hadith.json `r[64].explanation.text` | أوصى النبي ﷺ معاذًا أن يقول دبر كل صلاة: اللهم أعني… | **left without diacritics** |
| 346 | hadith.json `r[65].explanation.text` | بسم الله الذي لا يضر مع اسمه شيء… ثلاث مرات صباحًا ومساءً. | **left without diacritics** |
| 349 | hadith.json `r[66].explanation.text` | ما كان النبي ﷺ يقوله إذا أصبح وإذا أمسى: اللهم بك أصبحنا… | **left without diacritics** |
| 351 | hadith.json `r[67].explanation.text` | دعوات لم يكن النبي ﷺ يدعهن حين يمسي وحين يصبح: سؤال العافية والحفظ. | **left without diacritics** |
| 353 | hadith.json `r[68].explanation.text` | كان النبي ﷺ إذا قفل من غزو أو حج أو عمرة يكبّر على كل شرف ثلاثًا ثم يق… | **left without diacritics** |
| 358 | hadith.json `r[70].explanation.text` | علّم النبي ﷺ عائشة دعاء ليلة القدر: اللهم إنك عفو… | **left without diacritics** |
| 461 | hajj_ifrad.json `guide.steps[16].instructions[0].text` (+2) | قبل مغادرة مكة طف طواف الوداع ليكون آخر عهدك بالبيت. | **left without diacritics** |
| 469 | hajj_qiran.json `guide.comparison.hady` | واجب كالتمتع، فمن لم يجد صام ثلاثة أيام في الحج وسبعة إذا رجع. | **left without diacritics** |
| 485 | hajj_tamattu.json `guide.comparison.hady` | واجب، فمن لم يجد صام ثلاثة أيام في الحج وسبعة إذا رجع. | **left without diacritics** |
| 532 | ihram_prohibitions.json `r[3].details[1].text` | السراويل لمن لم يجد إزارًا، والخفان لمن لم يجد نعلين. | **left without diacritics** |
| 541 | ihram_prohibitions.json `r[5].summary` | لا تنتقب المحرمة ولا تلبس القفازين. | **left without diacritics** |
| 552 | ihram_prohibitions.json `r[6].details[2].text` | الجزاء: مثله من النعم أو قيمته طعامًا أو عدله صيامًا. | **left without diacritics** |
| 764 | men_guidance.json `r[4].points[1]` | من لم يجد إزارًا لبس السراويل، ومن لم يجد نعلين لبس الخفين. | **left without diacritics** |
| 802 | places.json `r[0].sections[0].paragraphs[0]` | أخبر القرآن أن أول بيت وُضع للناس هو الذي بمكة مباركًا وهدى للعالمين (… | **left without diacritics** |
| 814 | places.json `r[1].sections[0].paragraphs[0]` | رفع إبراهيم وإسماعيل عليهما السلام قواعدها (البقرة 127)، وأمر الله بتط… | **left without diacritics** |
| 832 | places.json `r[4].sections[0].paragraphs[0]` | لما هاجر النبي ﷺ وأبو بكر من مكة مكثا في الغار ثلاث ليال، وذكر القرآن … | **left without diacritics** |
| 836 | places.json `r[5].sections[0].paragraphs[0]` | سجّل القرآن هذا الموقف حين قال النبي ﷺ لصاحبه: لا تحزن إن الله معنا (ا… | **left without diacritics** |
| 844 | places.json `r[7].sections[0].paragraphs[0]` | أمر الله بذكره في أيام معدودات (البقرة 203)، وصلى النبي ﷺ بمنى الصلوات… | **left without diacritics** |
| 851 | places.json `r[8].sections[0].paragraphs[0]` | رمى النبي ﷺ جمرة العقبة يوم النحر وقال: لتأخذوا مناسككم (مسلم 1297)، و… | **left without diacritics** |
| 868 | places.json `r[12].sections[0].paragraphs[0]` | قال النبي ﷺ: «الحج عرفة» (الترمذي 889، أبو داود 1949)، وذكر القرآن الإ… | **left without diacritics** |
| 901 | places.json `r[19].sections[0].paragraphs[0]` | قال النبي ﷺ: «ما بين بيتي ومنبري روضة من رياض الجنة» (البخاري 1196، مس… | **left without diacritics** |
| 918 | places.json `r[23].sections[0].paragraphs[0]` | قال النبي ﷺ عن أحد: «هذا جبل يحبنا ونحبه» (البخاري 4083)، وتحدث القرآن… | **left without diacritics** |
| 1016 | rulings.json `r[10].positions[0].note` | هدي التمتع واجب، فمن لم يجد صام ثلاثة أيام في الحج وسبعة إذا رجع (البق… | **left without diacritics** |
| 1036 | rulings.json `r[26].positions[0].note` | هدي القران واجب، فمن لم يجد صام ثلاثة أيام في الحج وسبعة إذا رجع (البق… | **left without diacritics** |
| 1059 | special_circumstances.json `r[2].summary` | الدين يسر، فأدِّ كل منسك بقدر استطاعتك. | **left without diacritics** |
| 1071 | special_circumstances.json `r[4].summary` | لا يكلف الله نفسًا إلا وسعها، فأدِّ كل منسك بحسب قدرتك. | **left without diacritics** |
| 1082 | special_circumstances.json `r[6].points[2]` | تقديم أعمال يوم النحر أو تأخيرها جهلًا: لا حرج. | **left without diacritics** |
| 1202 | women_guidance.json `r[2].summary` | لا تنتقب المحرمة ولا تلبس القفازين، ولها أن تسدل على وجهها من فوق رأسه… | **left without diacritics** |
| 1239 | women_guidance.json `r[7].points[0]` | نفست أسماء بنت عميس بالميقات فأُمرت أن تغتسل وتحرم. | **left without diacritics** |
| 1248 | women_guidance.json `r[9].points[0]` | وقعت عائشة في هذا فأمرها النبي ﷺ أن تُدخل الحج على العمرة. | **left without diacritics** |
