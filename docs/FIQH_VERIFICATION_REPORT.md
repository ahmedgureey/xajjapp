# Fiqh Verification Report (Phase 10)

> **No content in Phase 10 has been verified or approved by a qualified scholar.** This report records what was drafted, how it was checked automatically, and what a reviewer must check. "Checked" below always means an automated or editorial check, never scholarly approval.

## 1. What Phase 10 adds

| File | Records | Status |
|---|---|---|
| `men_guidance.json` | 11 | all draft |
| `women_guidance.json` | 12 | all draft |
| `ihram_prohibitions.json` | 9 | all draft |
| `special_circumstances.json` | 17 | all draft |
| `fidya_rulings.json` | 5 | all draft |
| `common_mistakes.json` | 24 (11 updated, 13 new) | all draft |
| `hadith.json` / `quran.json` | new evidence imported | draft / pending review |

## 2. Rules followed

- No Quranic or hadith wording was typed by hand. Quran comes via Tanzil quran-uthmani. Hadith Arabic comes via hadith-api (editions ara-bukhari, ara-abudawud, ara-tirmidhi, ara-ibnmajah, @1). Number and topic were matched against the dataset text.
- Muslim hadith are references only (numbering mismatch). `h:muslim:1409` is new and carries no Arabic text.
- Gradings for non-Sahihayn narrations come from the dataset, with the grader names. Weak (daif) and disputed narrations are flagged in the topic that uses them.
- Each ruling position names its schools and cites that school's standard work. Page references are still missing.
- A recognised scholarly opinion is never listed as a mistake. For example, `mis_umrah_few_hairs` is worded as "assuming every school accepts it", because Shafi'is do accept three hairs.
- Nothing is marked approved, and no reviewer is named.

## 3. Fidya, dam and hady

`fidya_rulings.json` keeps the kinds of compensation apart. Each topic warns that they are not interchangeable.

| ID | Topic (en) | Classification | Evidence | Ask scholar | Status |
|---|---|---|---|---|---|
| `fid_fidya` | Fidya — الفدية | wajib (all) | q:2:196, h:bukhari:1814 | yes | draft |
| `fid_dam` | Dam — الدم | wajib (maliki, shafii, hanbali); wajib (hanafi) | q:2:196 | yes | draft |
| `fid_hady` | Hady — الهدي | wajib (all) | q:2:196, q:22:28, h:muslim:1218 | no | draft |
| `fid_hunting` | Compensation for hunting (jaza’) | wajib (all) | q:5:95 | yes | draft |
| `fid_intimacy` | Compensation for intercourse | wajib (all) | q:2:197 | yes | draft |

## 4. Common mistakes

All 10 categories are covered. Each mistake has:
- the incorrect practice
- the correct practice
- an explanation
- the rites it applies to
- the audience
- evidence
- an illustration (where one exists)
- review status

| ID | Category | Rites | Audience | Evidence | Illustration | Status |
|---|---|---|---|---|---|---|
| `mis_umrah_plane_miqat` | miqat | umrah, tamattu, qiran, ifrad | all | h:bukhari:1526 | ill_miqat_map | draft |
| `mis_umrah_clothes_only` | ihram | umrah, tamattu, qiran, ifrad | all | h:bukhari:1 | ill_ihram_men | draft |
| `mis_umrah_women_clothing` | ihram | umrah, tamattu, qiran, ifrad | women | h:bukhari:1838 | ill_ihram_women | draft |
| `mis_umrah_round_duas` | tawaf | umrah, tamattu, qiran, ifrad | all | h:abu_dawud:1892 | ill_tawaf_top_view | draft |
| `mis_umrah_tawaf_count` | tawaf | umrah, tamattu, qiran, ifrad | all | h:bukhari:401 | ill_cm_tawaf_count | draft |
| `mis_umrah_crowd_stone` | tawaf | umrah, tamattu, qiran, ifrad | all | h:bukhari:1613 | ill_black_stone_yemeni | draft |
| `mis_umrah_idtiba_always` | ihram | umrah, tamattu, qiran, ifrad | men | h:abu_dawud:1883 | ill_idtiba_ramal | draft |
| `mis_umrah_sai_count` | sai | umrah, tamattu, qiran, ifrad | all | q:2:158, h:muslim:1218 | ill_cm_sai_count | draft |
| `mis_umrah_women_run` | sai | umrah, tamattu, qiran, ifrad | women | — (needs evidence) | ill_green_markers | draft |
| `mis_umrah_few_hairs` | hair | umrah, tamattu, qiran, ifrad | men | q:48:27 | ill_hair_men | draft |
| `mis_umrah_leave_before_hair` | hair | umrah, tamattu, qiran, ifrad | all | q:48:27, h:bukhari:1727 | ill_hair_men, ill_hair_women | draft |
| `mis_miqat_pass_without_ihram` | miqat | umrah, tamattu, qiran, ifrad | all | h:bukhari:1526 | ill_miqat_map | draft |
| `mis_ihram_men_head` | ihram | umrah, tamattu, qiran, ifrad | men | h:bukhari:1265, h:bukhari:1838 | — | draft |
| `mis_talbiyah_once` | talbiyah | umrah, tamattu, qiran, ifrad | all | h:abu_dawud:1814 | ill_talbiyah | draft |
| `mis_talbiyah_women_loud` | talbiyah | umrah, tamattu, qiran, ifrad | women | h:tirmidhi:927 | ill_talbiyah | draft |
| `mis_tawaf_inside_hijr` | tawaf | umrah, tamattu, qiran, ifrad | all | q:22:29 | ill_cm_tawaf_route | draft |
| `mis_tawaf_direction` | tawaf | umrah, tamattu, qiran, ifrad | all | h:muslim:1218 | ill_cm_tawaf_direction | draft |
| `mis_arafah_mount` | arafah | tamattu, qiran, ifrad | all | h:muslim:1218 | ill_arafah | draft |
| `mis_arafah_leave_early` | arafah | tamattu, qiran, ifrad | all | h:muslim:1218 | ill_arafah | draft |
| `mis_muzdalifah_pray_on_way` | muzdalifah | tamattu, qiran, ifrad | all | h:bukhari:1669 | ill_muzdalifah | draft |
| `mis_mina_skip_nights` | mina | tamattu, qiran, ifrad | all | h:bukhari:1634 | ill_mina | draft |
| `mis_jamarat_all_at_once` | jamarat | tamattu, qiran, ifrad | all | h:muslim:1218, h:bukhari:1750 | ill_cm_jamarat | draft |
| `mis_jamarat_large_stones` | jamarat | tamattu, qiran, ifrad | all | h:muslim:1218 | ill_pebbles | draft |
| `mis_hair_women_shave` | hair | umrah, tamattu, qiran, ifrad | women | h:abu_dawud:1985 | ill_cm_hair_women | draft |

`mis_umrah_women_run` has no evidence yet. The rule on women not hastening rests on a consensus report that is not in the dataset. The validator reports this as a warning, and it would become an error if the record were approved.

## 5. Evidence used in Phase 10

| ID | Kind | Arabic imported | Grading (dataset) | Status |
|---|---|---|---|---|
| `h:abu_dawud:1743` | hadith | yes | sahih — Al-Albani: Sahih; Muhammad Muhyi Al-Din Abdul Hamid: Sahih; Shuaib Al Arnaut: Sahih; Zubair Ali Zai: Sahih Muslim (1209) | draft |
| `h:abu_dawud:1744` | hadith | yes | sahih — Al-Albani: Sahih; Muhammad Muhyi Al-Din Abdul Hamid: Sahih; Shuaib Al Arnaut: Sahih Lighairihi; Zubair Ali Zai: Daif (disputed) | draft |
| `h:abu_dawud:1814` | hadith | yes | sahih — al-Albani (Shu’ayb al-Arna’ut: hasan sahih) | draft |
| `h:abu_dawud:1833` | hadith | yes | daif — Al-Albani: Daif; Muhammad Muhyi Al-Din Abdul Hamid: Daif; Zubair Ali Zai: Daif | draft |
| `h:abu_dawud:1883` | hadith | yes | hasan — al-Albani: hasan; Shu’ayb al-Arna’ut: hasan sahih; Zubair Ali Za’i: da’if (disputed) | draft |
| `h:abu_dawud:1892` | hadith | no (reference only) | — | draft |
| `h:abu_dawud:1949` | hadith | no (reference only) | — | draft |
| `h:abu_dawud:1985` | hadith | yes | sahih — al-Albani (Shu’ayb al-Arna’ut: hasan) | draft |
| `h:bukhari:1` | hadith | no (reference only) | sahih | draft |
| `h:bukhari:1265` | hadith | yes | sahih | draft |
| `h:bukhari:1513` | hadith | yes | sahih | draft |
| `h:bukhari:1526` | hadith | yes | sahih | draft |
| `h:bukhari:1536` | hadith | yes | sahih | draft |
| `h:bukhari:1539` | hadith | yes | sahih | draft |
| `h:bukhari:1542` | hadith | no (reference only) | sahih | draft |
| `h:bukhari:1549` | hadith | yes | sahih | draft |
| `h:bukhari:1603` | hadith | yes | sahih | draft |
| `h:bukhari:1613` | hadith | yes | sahih | draft |
| `h:bukhari:1619` | hadith | yes | sahih | draft |
| `h:bukhari:1634` | hadith | yes | sahih | draft |
| `h:bukhari:1650` | hadith | yes | sahih | draft |
| `h:bukhari:1669` | hadith | yes | sahih | draft |
| `h:bukhari:1678` | hadith | yes | sahih | draft |
| `h:bukhari:1680` | hadith | yes | sahih | draft |
| `h:bukhari:1727` | hadith | no (reference only) | sahih | draft |
| `h:bukhari:1736` | hadith | yes | sahih | draft |
| `h:bukhari:1750` | hadith | yes | sahih | draft |
| `h:bukhari:1755` | hadith | no (reference only) | sahih | draft |
| `h:bukhari:1809` | hadith | yes | sahih | draft |
| `h:bukhari:1814` | hadith | yes | sahih | draft |
| `h:bukhari:1821` | hadith | yes | sahih | draft |
| `h:bukhari:1838` | hadith | yes | sahih | draft |
| `h:bukhari:1862` | hadith | yes | sahih | draft |
| `h:bukhari:401` | hadith | yes | sahih | draft |
| `h:bukhari:5089` | hadith | yes | sahih | draft |
| `h:ibn_majah:2045` | hadith | yes | sahih — Al-Albani: Sahih; Muhammad Fouad Abd al-Baqi: Sahih; Shuaib Al Arnaut: Sahih; Zubair Ali Zai: Sahih | draft |
| `h:muslim:1211` | hadith | no (reference only) | sahih | draft |
| `h:muslim:1218` | hadith | no (reference only) | sahih | draft |
| `h:muslim:1409` | hadith | no (reference only) | sahih | draft |
| `h:tirmidhi:830` | hadith | yes | hasan — al-Tirmidhi: hasan gharib; Ahmad Shakir and al-Albani: sahih | draft |
| `h:tirmidhi:889` | hadith | no (reference only) | — | draft |
| `h:tirmidhi:927` | hadith | yes | daif — Ahmad Muhammad Shakir: Daif; Al-Albani: Daif; Zubair Ali Zai: Daif | draft |
| `q:22:28` | Quran (Tanzil) | yes | — | pending_review |
| `q:22:29` | Quran (Tanzil) | yes | — | pending_review |
| `q:2:158` | Quran (Tanzil) | yes | — | pending_review |
| `q:2:196` | Quran (Tanzil) | yes | — | pending_review |
| `q:2:197` | Quran (Tanzil) | yes | — | pending_review |
| `q:2:286` | Quran (Tanzil) | yes | — | pending_review |
| `q:48:27` | Quran (Tanzil) | yes | — | pending_review |
| `q:5:95` | Quran (Tanzil) | yes | — | pending_review |
| `q:5:96` | Quran (Tanzil) | yes | — | pending_review |
| `q:64:16` | Quran (Tanzil) | yes | — | pending_review |

## 6. Automated checks run

| Check | Result |
|---|---|
| `dart format .` | 0 files changed |
| `flutter analyze` | No issues found |
| `flutter test` | 313 tests, all passed |
| `dart run tool/validate_content.dart` (dev) | 0 errors, 109 warnings |
| `dart run tool/validate_content.dart --channel=prod` | Errors as expected: C08 unapproved content (blocks release) and C09 hadith rules. Of the C09 errors, only `h:muslim:1409` is new (reference only); the rest are pre-existing. |

The validator now also checks guidance topics and mistakes:
- references to steps, evidence, illustrations, mistakes and sources
- category, audience and rite values
- text in all three languages
- missing evidence
- positions without a cited work

## 7. Reviewer checklist

1. Check every position against the cited work and add page and volume references.
2. Check every evidence link: is the text relevant, and is the grading acceptable for the claim?
3. Replace `h:muslim:1409` with a checked Abd al-Baqi reference, or keep it reference-only.
4. Confirm the per-school splits flagged in the three topic reports.
5. Language review of the Somali and Arabic text.
6. Approval follows decision D-06: two sharia reviewers per record and one language reviewer per translation. Only then does a record appear in production.

---

## Phase 17 audit (2026-12-09)

> Still **nothing is verified or approved**. Phase 17 checked the rulings for internal consistency and for disputes shown as consensus. It did not check any position against its school's book; that is RCI-002 (HIGH).

### P17.1 Rulings by school

58 rulings, 7 categories (shart, rukn, wajib, sunnah, mubah, makruh, haram), 4 schools. Every ruling lists each school in exactly one position.

| Rite step | Hanafi | Maliki | Shafi'i | Hanbali | Shown as |
|---|---|---|---|---|---|
| Ihram (all four guides) | shart | rukn | rukn | rukn | difference |
| Talbiyah (Umrah) | shart (with the intention) | wajib | sunnah | sunnah | difference |
| Miqat | wajib | wajib | wajib | wajib | agreement |
| Tawaf of Umrah | rukn (four rounds; rest wajib) | rukn | rukn | rukn | agreement on category; Hanafi detail in `rul_umrah_tawaf` only (RCI-012) |
| Sa'i | wajib | rukn | rukn | rukn | difference |
| Hair (Umrah and 10th) | wajib | wajib | rukn | wajib | difference |
| Tawaf of Arrival (Qiran, Ifrad) | sunnah | wajib | sunnah | sunnah | difference |
| Going to Mina on the 8th | sunnah | sunnah | sunnah | sunnah | agreement |
| Arafah | rukn | rukn | rukn | rukn | agreement (four separate notes) |
| Muzdalifah | wajib (after dawn) | wajib (brief stop) | wajib (part of the second half of the night) | wajib (until after midnight) | same category, different content — shown per school |
| Jamrat al-Aqabah | wajib | wajib | wajib | wajib | agreement |
| Hady (Tamattu', Qiran) | wajib | wajib | wajib | wajib | agreement |
| Sacrifice (Ifrad) | sunnah | sunnah | sunnah | sunnah | agreement |
| Tawaf al-Ifadah | rukn | rukn | rukn | rukn | agreement |
| Mina and stoning on the days of Tashreeq | wajib (nights sunnah) | wajib | wajib | wajib | Hanafi note on the nights |
| Farewell tawaf | wajib | sunnah | wajib | wajib | difference |
| Remaining in ihram (Qiran, Ifrad) | haram to leave it | haram | haram | haram | agreement |

### P17.2 Checks done

| Check | Result |
|---|---|
| Same step has the same categories in Tamattu', Qiran and Ifrad | Yes, for every shared step |
| Notes differ only where the rite differs | Yes: the Hanafi note on two sa'is appears in Qiran only, which is correct for that school |
| A disputed ruling presented as unanimous | None found by category. RCI-012: one ruling leaves out a Hanafi detail shown elsewhere |
| Every ruling cites evidence | Yes (58/58) |
| Every position cites its school's work | Yes, but no volume or page (RCI-002) |
| Guidance positions | 44 of 54 guidance records carry per-school positions; the other 10 have no positions list (reviewer to confirm none is needed). Not checked against the books. |
| Records that should send the user to a scholar | 3 proposed (RCI-011): `sc_early_muzdalifah`, `sc_wheelchair`, `fid_hady` |
| Mistakes without evidence | 1: `mis_umrah_women_run` (RCI-010) |
| A recognised opinion listed as a mistake | None found |

### P17.3 The three Hajj types

| | Tamattu' (19 steps) | Qiran (17) | Ifrad (17) |
|---|---|---|---|
| Ihram | Umrah first, then a new ihram for Hajj on the 8th | one ihram for Hajj and Umrah | Hajj only |
| Before Arafah | Umrah tawaf, sa'i, hair, leave ihram, stay in Makkah | Tawaf of Arrival, optional early sa'i, stay in ihram | same as Qiran |
| Animal | hady wajib | hady wajib | sacrifice sunnah |
| Sa'i of Hajj | after Ifadah | early or after Ifadah (once) | early or after Ifadah (once) |

Each guide has its own sequence; there are no duplicate step IDs (validator C02) and no step contradicts another. Guided Mode reads the same step lists without filtering, so it shows the same sequence.

### P17.4 Reviewer actions

RCI-002 (check every position against its book), RCI-010, RCI-011, RCI-012. See `docs/RELIGIOUS_ISSUES_REGISTER.md` and section 7 of `docs/SCHOLAR_REVIEW_PACKAGE.md`.
