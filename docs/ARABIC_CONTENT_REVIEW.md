# Arabic Content Review

Date: 2026-12-10
Scope: all Arabic text in the app:
- UI strings in `lib/l10n/app_ar.arb`;
- every `ar` field in `assets/data/*.json`;
- the Arabic of Qur'an verses, duas and adhkar (`arabic.text`).

Status: draft edits, applied in the working copy and not committed. Content edits carry `by: editor:ai-draft` in their review history. **This is not a scholar or native-speaker approval. No approval is claimed.**

## 0. Before starting

- `PROJECT_AUDIT.md`: **not found** in the repository (repo root and `docs/`), as in the Somali review.
- `docs/RELIGIOUS_CONTENT_AUDIT.md` and `docs/SOMALI_LANGUAGE_REVIEW.md` were read first. The Arabic was checked against each Somali finding (section 7).

## 1. Executive summary

- **Qur'an:** all 21 verse records match the source.
  - 20 records come from Tanzil `quran-uthmani`. 18 match it character for character. The other 2 match too, except that they leave out the leading `۞` section mark (rub' al-hizb).
  - The Home verse (Al Imran 3:97, part) is owner text. It matches Tanzil `quran-simple` letter for letter and mark for mark.
  - Verse numbers and surah names are correct. Letters were also checked against an independent edition (quran.com Uthmani).
- **Duas and adhkar:** all 26 Arabic texts (21 duas and 5 adhkar) are exact, character-for-character excerpts of their cited source: hadith-api for the hadith-based ones, Tanzil for the Qur'anic ones. No text combines narrations.
- **Hadith records:** 71 records. They store **no hadith wording** (reference only), so there is no hadith text to verify. Their short Arabic explanations were reviewed as language. About 15 of them are actually the Prophet's words ﷺ, and they are listed for a scholar (section 9).
- **Language edits:** 2,314 Arabic UI and explanatory strings were reviewed. **194 were corrected.** 110 content records got a review-history entry. 76 items are flagged (25 for a scholar, 37 cross-language, 14 language).
- **Diacritics on religious text: none added, removed or moved.** The verbatim texts already carry full tashkeel from their sources. Changing a mark would break the verbatim match the licence and the brief require ("do not introduce unverified diacritics"). Five diacritics were added in explanatory text, only where a word was ambiguous (section 4).
- **RTL and typography:** no Arabic-specific rendering defect found:
  - both fonts include every character used;
  - religious text is always shown right to left with an Arabic locale;
  - the overflow tests pass at a 2.0× text scale.
- **Somali and English were not modified.** Their differences are listed in section 7.

## 2. Arabic content inventory

| Content | Where | Count | Source | Treatment |
|---|---|---|---|---|
| Qur'an verses | `quran.json` `arabic.text` | 21 | Tanzil quran-uthmani (20), owner text (1) | verified verbatim, not edited |
| Duas | `duas.json` `arabic.text` | 21 | hadith-api (12), Tanzil (9) | verified verbatim, not edited |
| Adhkar | `adhkar.json` `arabic.text` | 5 | hadith-api | verified verbatim, not edited |
| Talbiyah | `dua_talbiyah` | 1 | Bukhari 1549 (hadith-api) | verified verbatim, not edited |
| Hadith | `hadith.json` | 71 records, no wording | reference only | explanations reviewed |
| UI strings | `app_ar.arb` | 488 | | reviewed, 20 edited |
| Guides (Umrah, Tamattu', Qiran, Ifrad) | `umrah.json`, `hajj_*.json` | 510 | | reviewed, 47 edited |
| Rulings, fidya, ihram prohibitions | `rulings.json`, `fidya_rulings.json`, `ihram_prohibitions.json` | 267 | | reviewed, 56 edited |
| Men's/women's guidance, special cases, common mistakes | 4 files | 304 | | reviewed, 41 edited |
| Dua/adhkar notes, hadith explanations, references, sources, checklist | 7 files | 354 | | reviewed, 13 edited |
| Places, illustration descriptions | `places.json`, `illustrations.json` | 391 | | reviewed, 17 edited |

Notifications: the app has none (it is offline, with no push or local notifications). Settings, error and empty-state messages are part of the 488 UI strings.

## 3. Grammar, spelling and punctuation corrections

Edits by type:

| Type | Count |
|---|---|
| Clarity | 51 |
| Punctuation | 44 |
| Grammar | 43 |
| Style | 31 |
| Terminology | 19 |
| Diacritics | 5 |
| Spelling | 1 |

Main patterns:

- **العدد والمعدود (number and counted noun).** Strings put a fixed noun after a variable number, which is wrong for most numbers: «حُدِّدت {done} من {total} خطوة», «{count} رسمًا», «{count} موقعًا». They were rewritten as labels with no counted noun, for example «الخطوات المحدّدة: {done} من {total}».
- **Calques of English.** «تم + verbal noun» was replaced by a plain verb: «ستتم إزالة» → «ستُزال»; «تم تغييره أو غير معتمد» → «تغيّر أو لم يُعتمد». «إعادة تعيين» → «إعادة ضبط».
- **Case and agreement:**
  - «٨ ذو الحجة» → «٨ ذي الحجة» (18 copies across the guides);
  - «الرجال: … ولا يغطي رأسه ولا يلبس» → «ولا يغطّون رؤوسهم ولا يلبسون»;
  - «سنة وليس شرطًا» after a list of three acts → «سنن وليست شروطًا»;
  - «يوم الثامن» → «اليوم الثامن».
- **Missing words:**
  - the verbal noun «لبس»: «يجوز للمرأة لبس المخيط»;
  - «مُنعت من النقاب»;
  - the subject «هو» in «الركن هو الوقوف…»;
  - a missing «و».
- **Punctuation.** The Arabic comma «،» and semicolon «؛» now separate clauses and school positions. A colon now comes before quoted speech («قال النبي ﷺ: …»). Latin curly quotes “{query}” became «{query}».
- **Wording that suggested ihram is the clothes:** «البس الإحرام» → «البس ثياب الإحرام» (in 2 files). The same guide states that ihram is the intention.
- **Ambiguity:**
  - «الطواف ركن العمرة» read as "the only pillar" → «ركن من أركان العمرة»;
  - «المرأة تمشي ولا تسعى» could read "women do not do sa'i" → «ولا تُسرع»;
  - «تحقّق من أهل العلم» read as "verify the scholars" → «راجع أهل العلم».

## 4. Diacritic corrections

**Religious texts (Qur'an, duas, adhkar, talbiyah): no change.** Each one carries the full tashkeel of its verified source, including hamzat al-wasl as «ٱ» in the Uthmani verses, shaddah, tanween and the Qur'anic small marks. Adding, removing or "normalizing" marks would make them differ from the source.

The hadith-api texts use the source's own spelling conventions. They are kept as they are and listed for the board to decide:
- «لاَ» and «إِلاَّ» carry a fatha on lam-alif;
- «شَىْءٍ» uses alif maqsura in some duas and «شَيْءٍ» in others (`dua_safa_dhikr` and `dua_return` vs `dua_arafah`);
- «عَلَىَّ» in Sayyid al-Istighfar.

**Explanatory and UI text: 5 marks added**, each only where the word is otherwise read wrongly:

| Where | Before | After | Why |
|---|---|---|---|
| `app_ar.arb` riteName | القران | القِران | would read as القرآن |
| `app_ar.arb` bookmarkRemovedNote | أزيل | أُزيل | would read as "I remove" |
| `women_guidance.json` (×2) | تحرم المرأة | تُحرِم المرأة | would read "she becomes forbidden" |
| `women_guidance.json` (talbiyah) | تُسمع | تُسمِع | active "makes heard" |

No full tashkeel was added to labels or prose.

## 5. Qur'anic text verification

Method:
- Each verse was fetched again from api.alquran.cloud, edition `quran-uthmani` (Tanzil). `quran-simple` and `quran-simple-enhanced` were fetched as well.
- The app text was compared character by character.
- The surah and ayah numbers were checked.
- Base letters were compared with an independent edition (quran.com v4 `text_uthmani`), with diacritics and spelling variants removed.

| Record | Result |
|---|---|
| 2:125, 2:196, 2:197, 2:198, 2:199, 2:201, 2:127, 2:286, 3:8, 5:95, 5:96, 7:23, 22:28, 22:29, 43:13, 43:14, 48:27, 64:16 (18) | **Exact** match with Tanzil quran-uthmani; number and surah correct; letters match quran.com |
| 2:158, 2:203 | Exact, **except** the app leaves out the leading «۞» (rub' al-hizb section mark, U+06DE). That mark is a mushaf division sign, not a word of the verse. **Not changed.** For the board: Tanzil's terms ask for verbatim copies (see DEPENDENCY_LICENSE_AUDIT RB-04). |
| 3:97 (Home verse, part; owner text) | Matches Tanzil **quran-simple** letter for letter and mark for mark. The only difference is the stored order of shaddah and vowel inside three words; the two orders display the same and are canonically equivalent in Unicode. This is simple, not Uthmani, orthography. Shown unchanged as owner text. |
| 2:201 vs quran.com | Same letters. «ٱلْءَاخِرَةِ» (Tanzil) and «ٱلْـَٔاخِرَةِ» (quran.com) are two encodings of the same word. |

Dua excerpts taken from verses (`dua_between_corners`, `dua_maqam`, `dua_safa`, `dua_mashar`, `dua_tashreeq`, `dua_taqabbal`, `dua_la_tuakhidhna`, `dua_la_tuzigh`, `dua_zalamna`) are exact substrings of the fetched verse.

No grammar correction was applied to any Qur'anic text.

## 6. Hadith and dua verification

- **Duas and adhkar from hadith (17):** each `arabic.text` was compared with the Arabic hadith fetched again from hadith-api (fawazahmed0; editions `ara-bukhari`, `ara-abudawud`, `ara-tirmidhi`). The hadith numbers match. **All 17 are exact substrings** of the source hadith: no missing, added or changed letter or mark. These are:
  - Bukhari 1549, 1797, 5089 and 6306;
  - Abu Dawud 465 (×2), 466, 1522, 1905, 2599, 2600, 5068 (×2), 5074 and 5088;
  - Tirmidhi 3513 and 3585.

  Three of them (talbiyah, Arafah, masjid entry) had no `sourceId` but now match hadith-api exactly. Their metadata is left as it is.
- **Separate narrations:** `adh_morning` and `adh_evening` both come from Abu Dawud 5068, cut at different points of the same narration. Nothing is combined across narrations.
- **Prophetic vs general:** no usage note calls a general dua prophetic. One conflict: the category «أدعية عامة صحيحة» (general **authentic** duas) contains `dua_afw` («اللهم إنك عفو كريم…», Tirmidhi 3513), whose own note says its grading is disputed. Flagged.
- **Limits:**
  - hadith-api is a digital dataset; it has not been compared with a printed edition (RCI-003/004, RB-05);
  - Bukhari numbering follows the dataset;
  - gradings are the dataset's;
  - the 71 hadith records hold references only, so their wording is unverified by design.
- **Meaning fault fixed in a hadith explanation (lead editor):** `hadith.json` record 36 (Ibn Umar, what the muhrim wears) listed «الخفان المقطوعان لمن لم يجد نعلين» among the forbidden items. That is the opposite of the English, the Somali and the hadith. The clause now reads «…والخفاف، إلا من لم يجد نعلين فيلبس خفين مقطوعين». Flagged for a scholar, because the text paraphrases the hadith.

## 7. Multilingual consistency (Somali and English not modified)

**Arabic was the faulty language and has been fixed:**
- the Masjid Aisha / al-Tan'im line now says "**outside** the Haram boundary";
- the Cave of Hira is "near its top", not "at its top";
- the women's hair legend: the Arabic marked *not* shaving as the mistake;
- "ask **a scholar**" had been dropped in two lines (`common_mistakes` record 11, `women_guidance` record 1), and "enter ihram there" in one;
- the "or receipt" note and the sa'i/tawaf counter hints were missing (they are app hints, not rulings).

**English issues** (for the English review phase):
- the illustration legend "women do not shave the head (incorrect)" has the same inversion the Arabic had;
- English titles "Menstruation — الحيض" and "Postpartum bleeding — النفاس" contain Arabic;
- "entering Umrah" should probably be "Hajj or Umrah" (the Arabic says «النسك»);
- English and Somali leave out "obligatory" for the Tamattu'/Qiran hady (`fidya_rulings` record 2);
- English adds "(about 2 cm)" to «قدر أنملة».

**Real differences in meaning** (a scholar must decide which language is right):
- Hanafi Muzdalifah end time: the Arabic says «إلى الإسفار» (until the brightening); English and Somali say "until sunrise" (`rulings.json` records 8, 24, 40).
- Woman's talbiyah voice: the Arabic says «ويُكره لها رفع الصوت» (makruh); English and Somali say only "does not raise" (`hadith.json` record 57).
- «بما شئت» (with whatever you wish) vs English "in any language" (`common_mistakes` record 3).
- The Arabic leaves out «من قابل» (made up the next year) in `ihram_prohibitions` record 8, and «كليًّا» (entirely) in `rulings` record 53.

**Same in all three languages** (a source problem, not a translation problem):
- hunting lines say «الفدية» where the penalty is «جزاء الصيد»;
- At-Tirmidhi 927 is cited for two different topics;
- the mahram condition says "or the husband";
- the Hanafi/Maliki "dam lapses" wording;
- "tens of thousands" of tents in Mina (the commonly cited figure is higher; to be checked).

**Somali vs Arabic/English:**
- the pebble is «حبة الحمّص» (chickpea) in Arabic and English, "digir" in Somali;
- Quba «ماشيًا وراكبًا» is the hadith's own wording; English and Somali paraphrase it correctly.

## 8. Standardized Arabic terminology

| Term | Form used | Note |
|---|---|---|
| Hajj, Umrah | الحج، العمرة | |
| Ihram | الإحرام; «ثياب الإحرام» for the clothes | the clothes are not called «الإحرام» |
| Miqat | الميقات / المواقيت | |
| Tawaf, Sa'i | الطواف، السعي | |
| Talbiyah | التلبية | |
| Stoning | رمي الجمرات؛ جمرة العقبة | |
| Halq / taqsir | الحلق أو التقصير | «الحلق» alone was completed where both are meant |
| Pillars, obligations, sunnahs | الأركان، الواجبات، السنن | «ركن من أركان…» |
| Duas, adhkar | الأدعية، الأذكار | |
| Hady, fidyah, dam | الهدي، الفدية، الدم | |
| Day of Sacrifice | يوم النحر | «يوم العاشر» → «يوم النحر» |
| Arafah | عرفات for the place; عرفة for the day and standing (يوم عرفة، الوقوف بعرفة) | Hadith wording («الحج عرفة»، «عرفة كلها موقف») is untouched. Both forms are correct Arabic for the place; a native reviewer may prefer عرفة throughout, and the 17 place changes can be reverted together. |
| Qiran | القِران | marked, to separate it from القرآن |
| Month | ذي الحجة (genitive after a number) | |
| Schools | الحنفية، المالكية، الشافعية، الحنابلة؛ الجمهور | |
| Al-Baqi' | بقيع الغرقد kept | a proposed rename to «مقبرة البقيع» was rejected |

## 9. Before / after examples

| Where | Before | After |
|---|---|---|
| `hadith.json` record 36 | …والبرانس، والخفان المقطوعان لمن لم يجد نعلين، ولا ما مسّه زعفران… | …والبرانس والخفاف، إلا من لم يجد نعلين فيلبس خفين مقطوعين، ولا ما مسّه زعفران… |
| `places.json` (al-Tan'im) | أقرب موضع من حدود الحرم | أقرب موضع خارج حدود الحرم |
| `illustrations.json` (hair) | تقصّر المرأة شعرها (صحيح)، ولا تحلق المرأة رأسها (خطأ). | تقصّر المرأة شعرها (صحيح)، وحلق المرأة رأسها (خطأ). |
| `common_mistakes.json` | أحرم من الميقات، فإن جاوزته فارجع إليه، أو اسأل عن الدم. | أحرم من الميقات، فإن جاوزته فارجع إليه وأحرم منه، أو اسأل أهل العلم عن الدم. |
| `hajj_tamattu.json` | ثم تتحلل من الإحرام حتى الثامن من ذي الحجة. | فتتحلل من الإحرام وتبقى حلالًا حتى الثامن من ذي الحجة. |
| `rulings.json` | الطواف ركن العمرة لا تتم إلا به. | الطواف ركن من أركان العمرة لا تتم إلا به. |
| `umrah.json` | الرجال: إزار ورداء، ولا يغطي رأسه ولا يلبس المخيط. | الرجال: إزار ورداء، ولا يغطّون رؤوسهم ولا يلبسون المخيط. |
| `app_ar.arb` guidedProgress | حُدِّدت {done} من {total} خطوات كمكتملة | الخطوات المحدّدة كمكتملة: {done} من {total} |
| `app_ar.arb` bookmarksClearBody | ستتم إزالة {count} من المحفوظات. | ستُزال {count} من العناصر المحفوظة. |
| hajj guides (18×) | ٨ ذو الحجة | ٨ ذي الحجة |

## 10. RTL and typography findings

| Check | Result |
|---|---|
| Direction | Religious text uses `ArabicText` (`Directionality.rtl`, `locale: ar`) in every UI language: dua detail, evidence view, guided mode, places. The dua list sets `TextDirection.rtl`. UI direction follows the locale; the tests "directional icons mirror in Arabic" and "language switching" pass. |
| Glyph coverage | The `cmap` tables of both bundled fonts were read. **Amiri** (religious text) and **IBM Plex Sans Arabic** (UI) contain all 57 code points used in the Qur'an, dua and adhkar texts, including ٱ (U+0671), superscript alef (U+0670), the Qur'anic small marks U+06D6, U+06D7, U+06DA, U+06DF, U+06E2, U+06E5, U+06E6 and U+06ED, and maddah (U+0653). Plex contains every character in all UI and content strings, including ﷺ. |
| Line height and diacritics | Religious text uses Amiri at 24–30 pt with line height 1.9, which leaves room for stacked marks. UI text uses 1.2–1.55. No UI string carries full tashkeel, so no clipping risk was found. |
| Large text | `screens_overflow_test` passes for **ar**, light and dark themes, at 320×568 with text scale 2.0. |
| Mixed text | Placeholders and Latin (GPS, 100٪, 7/7) sit inside Arabic sentences without breaking them. Latin curly quotes in Arabic strings were replaced with «». |
| Search | Normalization folds hamza seats, ة/ه and ى/ي, and drops harakat and Qur'anic marks. The spelling and diacritic edits therefore do not affect offline search. The search tests pass. |
| Not checked | Real devices (Android/iOS font rendering) and screen-reader output in Arabic. Fonts were checked by their tables, not by eye on a device. |

No rendering change was needed, and none was made.

## 11. Modified files

- `lib/l10n/app_ar.arb`: 20 strings, plus the duplicate `other{أدعية}` branch removed from `duaCategory`. Generated localizations were regenerated.
- Content files, with the number of strings changed in each:

  | File | Strings changed |
  |---|---|
  | `assets/data/rulings.json` | 27 |
  | `assets/data/ihram_prohibitions.json` | 25 |
  | `assets/data/hajj_ifrad.json` | 13 |
  | `assets/data/common_mistakes.json` | 13 |
  | `assets/data/hajj_qiran.json` | 12 |
  | `assets/data/hajj_tamattu.json` | 12 |
  | `assets/data/places.json` | 12 |
  | `assets/data/umrah.json` | 10 |
  | `assets/data/women_guidance.json` | 10 |
  | `assets/data/men_guidance.json` | 9 |
  | `assets/data/special_circumstances.json` | 9 |
  | `assets/data/duas.json` | 7 (notes only) |
  | `assets/data/hadith.json` | 6 (explanations only) |
  | `assets/data/illustrations.json` | 5 |
  | `assets/data/fidya_rulings.json` | 4 |

- `docs/CONTENT_APPROVAL_REGISTER.json`: regenerated with `tool/release_gate.dart --write-register` so the register revisions match the content. The issues list was not edited.
- **Not modified:** any `arabic.text` (Qur'an, duas, adhkar), `home_hero.json`, all `so` and `en` text, keys, IDs and references.

Audio: all audio was removed from the app earlier in this session, at the user's request. No audio associations remain, so there is nothing to flag for Phase 12.

## 12. Unverified religious content

- **Hadith:** 71 records are references only. Their wording, numbering edition and grading are unverified. The duas and adhkar match hadith-api, but hadith-api itself has not been checked against a printed edition.
- **Qur'an:** Tanzil via a mirror API. Not yet compared with an official Tanzil download or a printed mushaf (RB-04). The Home verse is owner text in simple, not Uthmani, orthography.
- All fiqh text (rulings, school positions) is still an AI draft, with `status` draft or pending_review.

## 13. Content requiring scholar approval

1. `hadith.json` record 36: the khuff clause was rewritten to match the English and the hadith.
2. Hadith "explanations" that are the Prophet's words ﷺ rather than a description; they must be checked verbatim or marked as paraphrase. Records 0 and 1 («إنما الأعمال بالنيات»), 12 and 13 («الحج عرفة»), 14, 16, 24, 35, 38, 39, 42, 46, 47, 50 (abridged «إنما أنا بشر…»), 58 and 59.
3. Hanafi Muzdalifah end time: الإسفار vs sunrise (`rulings.json` records 8, 24, 40).
4. Woman's talbiyah voice: makruh in Arabic only (`hadith.json` record 57).
5. Hunting penalty: الفدية vs جزاء الصيد (`ihram_prohibitions.json` record 6, two lines; all languages).
6. Hanafi rule on intercourse in Umrah: "before completing it" vs "before four rounds" (`ihram_prohibitions.json` record 8).
7. «عند الجمهور قياسًا»: fasting ten days for an omitted obligation (`fidya_rulings.json` record 1).
8. At-Tirmidhi 927 cited for two topics (`special_circumstances.json` record 14, `women_guidance.json` record 3).
9. The Maliki position on when an Umrah pilgrim stops the talbiyah may need more detail (`umrah.json` step 3).
10. «انوِ قبل محاذاة الميقات» (`umrah.json` step 1).
11. Category «أدعية عامة صحيحة» vs the disputed grading of `dua_afw`.
12. «قدر أنملة» vs "(about 2 cm)"; «يُنكِح» vocalization; «نفست» vocalization (language).
13. The «۞» mark omitted from the 2:158 and 2:203 excerpts (licence and verbatim question).
14. Every edited record keeps its earlier status. Its new revision is an AI draft and needs the normal sign-off.

Language decisions for a native reviewer:
- عرفات vs عرفة for the place;
- مائة / مئة;
- «عدّات»;
- the two draft-label wordings;
- `bookmarksCount` needs an ICU `many` form (developer task);
- `duaCategory` also has a duplicate `other` in `app_en.arb` (English phase).

## 14. Testing results and limitations

All checks below were run on 2026-12-10, after the edits were applied.

| Check | Result |
|---|---|
| Apply script guards: `before` must match exactly; ICU selectors, placeholders and braces unchanged | 194 applied, 0 problems |
| Qur'an and dua texts compared again with the sources after applying | 18 Qur'an records exact; 2 exact except «۞»; 1 owner verse equal to quran-simple; **26 of 26 duas/adhkar exact**. Unchanged from before the edits. |
| `flutter gen-l10n` | OK |
| `dart analyze` | No issues found |
| `dart run tool/validate_content.dart` | 0 errors, 125 warnings (review-status warnings) |
| `dart run tool/release_gate.dart --write-register` | Register revisions refreshed; issues list unchanged. The release is still blocked by G01, G04 and G06 (unapproved content, open CRITICAL/HIGH issues), the same as before this review. |
| `flutter test` (full suite) | **All 615 tests passed**. No test needed changing: none asserts the edited Arabic strings. |
| Arabic overflow (`screens_overflow_test`) | All screens fit in Arabic, light and dark, at 320×568 and text scale 2.0 |
| RTL / language switching tests | Pass |
| Font coverage (cmap of the bundled TTFs) | No missing glyphs for religious or UI text |

Limitations:
- No native Arabic editor or scholar has reviewed these edits. Six AI review passes were checked by an AI lead editor, who rejected 2 edits and wrote 1 correction (`hadith.json` record 36).
- The Qur'an was checked against Tanzil through api.alquran.cloud, with quran.com as a second source for letters. The hadith was checked against hadith-api (jsDelivr / GitHub). Neither was checked against a printed edition.
- There was no manual check on a physical phone; typography was checked by font tables and the automated overflow tests only.
