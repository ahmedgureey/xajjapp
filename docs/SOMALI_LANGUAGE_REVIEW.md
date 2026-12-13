# Somali Language Review

Date: 2026-12-10
Scope: all Somali (`so`) text in the app: the UI strings in `lib/l10n/app_so.arb` and every Somali field in `assets/data/*.json`.
Status: draft edits, applied in the working copy and not committed. Every content edit carries `by: editor:ai-draft` in its review history. **This is not a scholar or native-speaker approval.**

## 0. Before starting

- `PROJECT_AUDIT.md`: **not found** in the repository (searched the repo root and `docs/`). The review went ahead without it.
- `docs/RELIGIOUS_CONTENT_AUDIT.md` and `docs/TRANSLATION_AUDIT.md` were read first. Two of their open items are handled here:
  - two spellings of sa'i (saci / sacyi);
  - Jamarat vs Jamaraadka (RCI-016).

## 1. Summary

| | Count |
|---|---|
| Somali strings reviewed | 2,328 (488 UI, 510 guides, 267 rulings, 304 guidance and mistakes, 368 duas/adhkar/hadith/Qur'an explanations, 391 places and illustrations) |
| Strings changed (review pass) | 590 |
| Extra spelling fixes (final standardization pass) | 41 |
| Content records whose review block was bumped (revision + 1, history entry) | 266 |
| Proposed edits rejected or rewritten by the lead editor | 4 rejected, 7 rewritten |
| Items flagged for review | 82 (27 for a scholar, 55 language) |

Edits by type (review pass):

| Type | Count |
|---|---|
| Terminology | 184 |
| Grammar | 175 |
| Clarity | 101 |
| Spelling | 82 |
| Style | 48 |

How the review was done:

1. Every string was exported with its English and Arabic text and its file path. The Somali was checked against both.
2. Six review passes were run, one per content area, all using the same brief and glossary. Each proposed edit records the exact old text, the new text, its type and a reason.
3. The lead editor read every edit that was more than a one-word swap against the English and Arabic. Four were rejected and seven rewritten (see section 6).
4. A script applied the edits. It refused any edit whose old text did not match exactly. For UI strings it also refused any change to ICU structure (selector keys, placeholders, braces). For content, it bumped the review block of the record it touched.
5. A final pass unified a few spellings everywhere (section 2.3).

What was **not** touched:

- Arabic and English text;
- keys, IDs, ICU selectors and placeholders;
- rulings, conditions, warnings and the "ask a scholar" notices (all kept; several were made clearer);
- Qur'an text and hadith Arabic text.

## 2. Corrections

### 2.1 Meaning faults fixed (Somali did not match the English/Arabic)

| Where | Problem | Fix |
|---|---|---|
| `rulings.json`, `ihram_prohibitions.json` | "Ula kac la'aan daruuro" could read "without intention or need" | "Si ula kac ah, daruuro la'aan" (deliberately, without need), as EN |
| `ihram_prohibitions.json` record 7 | "aqoon" (knowledge) used for the marriage contract | "caqdi" |
| several rulings | a dropped negation "aan" changed a "does not" into a "does" | negation restored |
| `women_guidance.json` (Hanafi, tawaf while menstruating) | Read as "the sin is obligatory" | "waa dembi, badanana waa waajib" (sinful, and a badanah is due) |
| `special_circumstances.json` (ihsar) | Reviewer draft inverted the condition clause | "cudur ma aha, haddii shardi la xiray mooyee" (illness only with a condition), as EN |
| `special_circumstances.json` (missed miqat) | "dam-ku wuu dhacaa" could read "the dam falls due" | "dam-ku waa ka dhacayaa" (the dam lapses) / "kama dhacayo" |
| `places.json` (Mina) | "kumanaan" (thousands) | "tobanaan kun" (tens of thousands), as EN |
| `places.json`, `common_mistakes.json` | "lawska" (peanut) for pebble size | "xabbad digir" (chickpea), as EN |
| `places.json` (Hira, Thawr) | caves "on top of" the mountain | "meel u dhow dusheeda" (near the top) |
| `places.json` (Masjid Aisha) | "outside" the Haram boundary missing | added |
| `places.json` (Quba) | "fardo" (horses) added to "riding" | "fuushan" (riding) |
| `illustrations.json` (women's hair) | Could read "women not shaving is wrong" | the incorrect act is now clearly shaving the head |
| `illustrations.json`, `hadith.json` | "Maalinta Nafaha" (day of souls) for Yawm an-Nahr | "Maalinta Nahrka", one name app-wide |
| `app_so.arb` `guidedResume` | "Dib u bilow" (restart) on a resume button | "Ka sii wad hagaha" (continue the guide) |
| `app_so.arb` `mapOfflineWarning` | "isku-buuq" (chaos) for Hajj crowd management | "habaynta dadweynaha" |
| `hajj_qiran.json` comparison row | the verb "fast" missing (present in EN/AR) | "ha soomo" added (flagged) |
| `common_mistakes.json` hadith | "horteeda" (ahead of it) | "hortaada" (ahead of you) (flagged) |
| `women_guidance.json` mahram note | "nin" (any man) | "ninkeeda" (her husband), as EN (flagged) |

### 2.2 Grammar and style patterns fixed across many strings

- "waa … yahay" → "wuu … yahay" / restructured.
- Singular verbs with two subjects ("Nabiga iyo Abuu Bakar … ku dhuuntay") → plural.
- "wuxuu ku yaal" → "wuxuu ku yaallaa" (11 places).
- Literal, AI-sounding phrases rewritten, for example the repeated "Ha lagu barakaysan taabashada…" (5×) → "Dhagxaanta iyo derbiyada ha u taaban baraka-raadin, waxna ha ku qorin."
- "casharka taariikhda" boilerplate (11 paragraphs) → "casharrada taariikhdeeda darteed".
- The "ask a scholar" warning (13 copies) said "culimo khaas ah" (special scholars). It now reads "culimo Xajka aqoon u leh weydii". The warning is kept in every copy.
- "Correct way" lines with no verb were turned into plain instructions, so the mistake/correct contrast reads clearly.

### 2.3 Spelling fixes

- caddeyn → caddayn
- caruur → carruur
- banaan → bannaan
- qaulka → qawlka
- Dawaarooyinka → Daawooyinka
- waydii → weydii
- kahor → ka hor
- Qur’aan (curly apostrophe) → Qur'aan
- Makkah → Makka (Somali only)

### 2.4 Other

- `duaCategory` (Somali ARB) had the ICU `other{…}` branch twice. The duplicate was removed; the text is unchanged. The same duplicate is still in the English and Arabic ARB files, which are outside this task's scope (reported in section 6).
- Search: added `sacyi` to the sa'i synonym group and `samsam` to the zamzam group in `lib/features/search/search_terms.dart`, so Somali searches still work after the term changes. Doubled vowels are already folded by `SearchText.normalize`, so Dawaaf = Dawaf, Miiqaat = Miqat and Minaa = Mina.

## 3. Before / after examples

| Where | Before | After |
|---|---|---|
| `app_so.arb` guidedResume | Dib u bilow hagaha | Ka sii wad hagaha |
| `special_circumstances.json` warning | Xaaladdan waxay ku xiran tahay faahfaahinta qofka; culimo khaas ah oo Xajka yaqaan waydii. | Arrintani waxay ku xiran tahay faahfaahinta xaaladdaada; culimo Xajka aqoon u leh weydii. |
| `women_guidance.json` | …dawaafka xayd la sameeyay waa ansax laakiin dembi iyo badana ayaa ku waajib ah. | …dawaafka iyadoo xayd qabta la sameeyay waa ansax, laakiin waa dembi, badanana waa waajib. |
| `special_circumstances.json` ihsar | …cadow (cudur shardi la’aan maaha)… | …cadow (cudur ma aha, haddii shardi la xiray mooyee)… |
| `illustrations.json` | Maalinta Nafaha (10ka): Jamaraadka Cuqba oo kaliya ayaa la tuuraa… | Maalinta Nahrka (10ka): Jamrada Caqaba oo keliya ayaa la tuuraa… |
| `places.json` Mina | Maanta Mina waxay leedahay kumanaan teendho… | Maanta Minaa waxay leedahay tobanaan kun oo teendho… |
| `places.json` | Dhagxaantu waa yaryar, qiyaasta lawska. | Dhagxaantu waa yaryar, qiyaasta xabbad digir. |
| `places.json` | Ha lagu barakaysan taabashada dhagxaanta ama derbiyada, hana lagu qorin wax. | Dhagxaanta iyo derbiyada ha u taaban baraka-raadin, waxna ha ku qorin. |
| `common_mistakes.json` | Saci … Carafo oo dhan waa meel joogitaan | Sacyi … Carafaad oo dhan waa meel lagu istaago |

The full audit trail (all 590 edits with before, after, type and reason) is in the working notes. It can be added to `docs/` on request.

## 4. Terminology glossary (applied)

| Concept | Somali form used | Note |
|---|---|---|
| Hajj | Xaj / Xajka | |
| Umrah | Cumro / Cumrada | |
| Ihram | Ixraam / ixraamsan | "ihraam" removed |
| Miqat | Miiqaat / Miiqaatyada | |
| Tawaf | Dawaaf / Dawaafka | |
| Tawaf al-Ifadah | Dawaafka Ifaadada | |
| Sa'i | Sacyi / Sacyiga | Chosen over "Saci": closer to Arabic sa'y, and does not clash with "saci" (cattle). It was the majority spelling in newer text. Search accepts both. |
| Talbiyah | Talbiyo / Talbiyada | |
| Dua | Duco / Ducooyinka | |
| Adhkar / dhikr | Adkaar / Adkaarta; dikri | |
| Pillar | Rukun / Rukunnada | "tiir" not used for the ritual sense |
| Obligation | Waajib / Waajibaadka | |
| Sunnah | Sunno / Sunnooyinka | |
| Day/standing of Arafah | Carafo | the day and the standing |
| Arafat (place) | Carafaad | the place; corrected in many lines |
| Muzdalifah | Muzdalifa | |
| Mina | Minaa | all 15 "Mina" fixed |
| Jamarat | Jamaraadka; Jamrada Caqaba | "Cuqba" (a personal name) → "Caqaba" |
| Yawm an-Nahr | Maalinta Nahrka | replaces "Nafaha" / "Gowracidda" variants |
| Zamzam | Samsam | search accepts both |
| Safa / Marwah | Safa / Marwa | |
| Ka'bah | Kacbada | |
| Hady | Hadyi | |
| Fidyah | Fidyo | |
| Halq / taqsir | xiirasho / gaabin | |
| Qur'an | Qur'aanka | straight apostrophe |
| Scholars | culimada | |
| School of law | madhab; Xanafiyada, Maalikiyada, Shaaficiyada, Xanbaliyada | short labels: Xanafi, Maaliki, Shaafici, Xanbali |
| Pilgrims | xujaajta | a proposed "xujeeyda" was rejected |
| Makkah | Makka | |

## 5. Modified files

- `lib/l10n/app_so.arb` (29 strings, plus 1 duplicate ICU branch removed); generated `app_localizations*.dart` regenerated
- `lib/features/search/search_terms.dart` (2 synonyms)
- Content files, with the number of strings changed in each:

  | File | Strings changed |
  |---|---|
  | `assets/data/places.json` | 88 |
  | `assets/data/special_circumstances.json` | 48 |
  | `assets/data/ihram_prohibitions.json` | 43 |
  | `assets/data/common_mistakes.json` | 43 |
  | `assets/data/rulings.json` | 40 |
  | `assets/data/hajj_tamattu.json` | 39 |
  | `assets/data/hajj_ifrad.json` | 36 |
  | `assets/data/illustrations.json` | 36 |
  | `assets/data/hajj_qiran.json` | 35 |
  | `assets/data/women_guidance.json` | 29 |
  | `assets/data/men_guidance.json` | 26 |
  | `assets/data/hadith.json` | 24 (explanations only) |
  | `assets/data/quran.json` | 20 (Somali explanations only; verse text untouched) |
  | `assets/data/fidya_rulings.json` | 17 |
  | `assets/data/umrah.json` | 15 |
  | `assets/data/duas.json` | 13 |
  | `assets/data/adhkar.json` | 3 |
  | `assets/data/checklist.json` | 3 |
  | `assets/data/religious_sources.json` | 3 |

- The final spelling pass touched the same files: `common_mistakes`, `hajj_ifrad`, `hajj_qiran`, `hajj_tamattu`, `special_circumstances` and `women_guidance`.
- Tests: see section 8.

## 6. Unresolved issues

- **Draft markers shown to users**: guide order notes contain "dib-u-eegis ayaa sugaysa" (awaiting review) in visible text (hajj guides, 6 places). They were kept, not hidden; a product decision is needed.
- **Reviewer note in content**: `men_guidance.json` record 7 shows an internal note (Maliki position missing) to users.
- **Duplicate `other{…}` in `duaCategory`** in `app_en.arb` and `app_ar.arb` (not changed: English and Arabic are out of scope).
- **English source problems seen** (not changed):
  - the illustration legend "women do not shave the head (incorrect)" is ambiguous;
  - two hunting lines say "fidya" where the record uses jazaa'.
- **Language choices for a native speaker to confirm:**
  - UI labels: `navSettings`; `settingsAccessibility`; `a11yHighContrast` ("Isbarbardhig" means comparison); `mapMyLocation` ("Xarumee"); `duaCopy` ("Koobi"); `emptyTitle`; `contentPendingTitle` / `illustrationPending` (the word "review" was dropped);
  - "fasax" used for "spoils the Hajj" (it also means permission). Consider "wuu fasidaa" / "wuu baadilmaa";
  - "galoofis" vs "gacmo-gashi" (gloves); "saddex timo" vs "saddex tin";
  - "badana", "saac" and "itlaf" may need a short gloss for lay readers (not added, to avoid new content);
  - niyadso vs u niyayso; the wheelchair word; farewell tawaf (sagootin / macsalaamayn);
  - places: "barxad" (courtyard) for porticoes; spelling of al-Hatim; "god" for the trench (Khandaq); "Tukade"; "rarka" for a riding mount;
  - "Caqaba" vs "Cuqba"; ticket spelling (tigidh / tikidh).
- Shared UI terms "shardi" (condition) in `progressStepsIntro` / `progressNeedConditional` may be misread as a ruling category.

## 7. Content needing scholar approval

1. **Talbiyah meaning** (`duas.json` record 0): "Waa ii jooga" (literally "here for me") → "Waan kuu joogaa" → (owner, 2026-12-13) "Waan ajiibay baaqaaga". Confirm the preferred Somali formula.
2. **Bismillah dua meaning** (`duas.json`): "nothing in the earth or the sky harms…". Rewritten so it is not misread as "nothing harms the earth and the sky".
3. **At-Tirmidhi 927** is cited for two different topics: stoning on someone's behalf (`special_circumstances.json` record 14) and women lowering the voice in talbiyah (`women_guidance.json` record 3). One citation is likely wrong.
4. Hadith wording "hortaada" (`common_mistakes.json` record 19).
5. "nin" → "ninkeeda" in the mahram condition (`women_guidance.json` record 10).
6. Hanafi / Maliki "dam lapses" wording (`special_circumstances.json` record 10).
7. "(dam)" shorthand in the Arafah stay ruling. A full sentence may be better for elderly readers (`common_mistakes.json` record 18).
8. Hunting record: fidya vs jazaa' (`ihram_prohibitions.json` record 6, two lines; the English says the same).
9. `fidya_rulings.json` record 1 and `ihram_prohibitions.json` record 8 were edited to match the English. Confirm.
10. "ha soomo" added in the Qiran/Ifrad hady comparison rows; "tabarruc" for voluntary hady.
11. `umrah.json` step 1: kept as a description ("does not pass"). Not strengthened to "must not", to avoid changing the force of the ruling.
12. Hadith explanations:
    - "lightened for" rendered as "exempted" (`hadith.json` record 21);
    - "only because" missing (record 30);
    - cut-down khuff wording (record 36).
13. Adhkar/duas:
    - "soo bixidda" for an-nushur;
    - plural "ceebahayga" for singular 'awrati;
    - "cabsi Alle" and "kan ka dambeeya" (al-khalifah);
    - "igu celiso" for habastani.
14. "Al-hajju Arafah" rendering, Carafaad vs Carafo (`places.json` record 12).
15. Wording on women visiting al-Baqi' (`places.json` record 22).
16. "Maalinta Nahrka" as the app-wide name for Yawm an-Nahr.
17. All 266 bumped content records keep their earlier approval status, and the new revision is only an AI draft (`editor:ai-draft`). They need the normal scholar sign-off before release.

## 8. Verification results

All checks below were run on 2026-12-10 after the edits were applied.

| Check | Result |
|---|---|
| Apply script guards (old text must match exactly; ICU shape unchanged) | 590 applied, 0 problems |
| `flutter gen-l10n` | OK |
| `dart analyze` | No issues found |
| `dart run tool/validate_content.dart` (dev channel) | 0 errors, 125 warnings (review-status warnings; automated checks are not scholarly verification) |
| `dart run tool/release_gate.dart --write-register` | Register records refreshed to the new revisions; the issues list is unchanged (compared byte for byte). The gate still blocks release on G01/G04/G06 (unapproved content, open CRITICAL/HIGH issues), the same as before the review. |
| `flutter test` (full suite) | **All 614 tests passed**, plus 1 new search test (615) |
| Overflow (`test/l10n/screens_overflow_test.dart`) | All screens fit in so/en/ar, light/dark, 320×568, text scale up to 2.0× |
| Language switch / fallback tests | Pass |
| Somali search after term changes | New test: "Sacyiga", "Saciga" and "sai" all find the Sa'i step; "Samsam" returns the same results as "zamzam". |
| Leftover-variant scan of all Somali strings | No "Saci*", "Mina", "Zamzam", "Makkah", "waydii", "Qur’aan" or single-n "banaan" left. The only hits are ICU selector keys (e.g. `mina_jamarat`, `tawaf`), which must not change, and the narrator name "Cuqba" in `hadith.json`, which is a person's name. |

Tests updated because they asserted old Somali text (keys unchanged):
- `test/app_test.dart` and `test/navigation/navigation_test.dart`: tab label Kaydi → Kaydka
- `test/content/evidence_view_test.dart`: Qur’aan → Qur'aan
- `test/features/counter_screens_test.dart`: Saciga → Sacyiga; "dhammaatay" → "dhammaysay"
- `test/features/guided_mode_test.dart`: resume button text
- `test/features/hajj_guides_test.dart`: Ifrad hady row
- `test/features/illustrations_test.dart`: "Jaantuska dawaafka"
- `test/features/search_engine_test.dart`: new spelling test

Not verified:
- No native Somali speaker or scholar has reviewed these edits. That review is still required (section 7).
- No manual check on a physical phone; layout was checked only by the automated overflow tests.

Also changed: `docs/CONTENT_APPROVAL_REGISTER.json`, regenerated by the official tool so its revisions match the content.
