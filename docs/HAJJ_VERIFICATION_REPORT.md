# Hagaha Xajka iyo Cumrada — Hajj Verification Report

| | |
|---|---|
| Document | HAJJ_VERIFICATION_REPORT.md |
| Phase | 07 (with the 07b religious drafts) |
| Date | 2026-12-08 |

**No Hajj content has received scholarly approval.** No reviewer is registered. Every record listed here is `draft` or `pending_review`, has no approvals, and is hidden in production. Automated validation is not scholarly verification.

## 1. What was written and by whom

| Content | Written by | How |
|---|---|---|
| Practical steps, instructions, warnings (`hajj_*.json`) | The development assistant (an AI) | Draft text for board review (Phase 07) |
| Step rulings (`rulings.json`, 50 records) | The development assistant (an AI) | From general fiqh knowledge, per school (Phase 07b, owner's choice "Qabyo + ilo la hubiyay") |
| Comparison rows tawaf, sa'i, hady | The development assistant (an AI) | Summaries of the rulings above |
| Quran wording (11 verses) | **Not typed.** Copied by a script | From the Tanzil `quran-uthmani` text, retrieved via api.alquran.cloud on 2026-12-08. Only the leading rub' al-hizb mark (۞) was removed. |
| Dua wording (5 duas) | **Not typed.** Cut by word position from the imported text | 2:201 (from "رَبَّنَآ"), 2:125 (from "وَٱتَّخِذُوا۟" to "مُصَلًّۭى"), 2:158 (to "ٱللَّهِ"). Talbiyah from Bukhari 1549, from "لَبَّيْكَ اللَّهُمَّ" to the last "لَكَ". Arafah from Tirmidhi 3585, from "لاَ إِلَهَ" to "قَدِيرٌ". |
| Hadith wording (2 records) | **Not typed.** Copied by a script | Bukhari 1549 and Tirmidhi 3585 (isnad and matn) from the hadith-api dataset (fawazahmed0, via jsDelivr), retrieved 2026-12-08. Only the trailing sentence marks were removed. |
| Hadith (23 other records) | The development assistant (an AI), from memory | **References only**: collection, number, numbering edition, narrator, a one-line topic. No wording, no grading outside Bukhari and Muslim. Every reference says "to be verified". |
| Fiqh works (4) and Tanzil | Bibliographic entries | No volume or page recorded |

## 2. Religious sources

| Source | Use | State |
|---|---|---|
| `src_tanzil` | Wording of the 11 Quran records and the 3 Quran duas | Digital text. Not yet compared with a printed mushaf. Tanzil terms: copy verbatim, with attribution. |
| `src_badai` (Bada'i' al-Sana'i', al-Kasani) | Cited by every Hanafi position | Draft. Volume and page to be recorded. |
| `src_sharh_kabir` (al-Sharh al-Kabir, al-Dardir) | Cited by every Maliki position | Draft. Volume and page to be recorded. |
| `src_majmu` (al-Majmu', al-Nawawi) | Cited by every Shafi'i position | Draft. Volume and page to be recorded. |
| `src_mughni` (al-Mughni, Ibn Qudamah) | Cited by every Hanbali position | Draft. Volume and page to be recorded. |
| `src_hadith_api` | Wording of Bukhari 1549 and Tirmidhi 3585, and the Tirmidhi gradings | Digital text, to be compared with printed editions. **Its Sahih Muslim numbering is not Fu'ad Abd al-Baqi's**: its no. 1184 is another hadith. So Muslim 1184 (the talbiyah) is still a reference to verify. |
| Six hadith collections (Phase 06) | Hadith references | Editions still not chosen (S-2). |

## 3. Unapproved content (all of it)

| File | Records | Status |
|---|---|---|
| `hajj_tamattu.json`, `hajj_qiran.json`, `hajj_ifrad.json` | 3 guides, 53 steps, 21 comparison texts | draft |
| `rulings.json` | 50 step rulings (every step except the 3 preparation steps), new class `shart` | draft |
| `quran.json` | 11 new verses + q:3:97 | pending_review |
| `hadith.json` | 25 references | draft |
| `duas.json` | 5 duas, all with imported wording (3 Quran, 2 hadith) | draft |
| `religious_sources.json` | 5 new sources | draft |
| Translations of meaning (so, en) | none | not written: must come from licensed translations |
| Common mistakes | none | not written |

### 3.1 Rulings to check, step by step

| Step | Positions drafted |
|---|---|
| Ihram (all types; Tamattu' twice) | Maliki, Shafi'i, Hanbali: rukn. Hanafi: shart (condition). Miqat: wajib. Tamattu' Hajj ihram: most prefer the 8th; Hanafis prefer earlier. |
| Umrah tawaf (Tamattu') | All four: rukn |
| Sa'i (all) | Maliki, Shafi'i, Hanbali: rukn. Hanafi: wajib (made up by dam). Qiraan: Hanafis require two sa'i. Tamattu' Hajj sa'i: notes a narration from Ahmad that the Umrah sa'i may suffice. |
| Hair (Umrah and 10th) | Hanafi, Maliki, Hanbali: wajib. Shafi'i: rukn (relied-upon view). |
| Staying in Makkah (Tamattu') | All four: mubah |
| Mina on the 8th | All four: sunnah |
| Arafah | All four: rukn. Time and sunset: Hanafi and Hanbali, staying until sunset is wajib (Hanbali time from dawn of the 9th). Maliki: the night portion is the pillar. Shafi'i: joining day and night is sunnah. |
| Muzdalifah | All four: wajib, with a different required amount per school. Excuse for the weak. |
| Jamrat al-Aqabah | All four: wajib. Talbiyah stops when stoning begins. |
| Hady (Tamattu', Qiraan) | All four: wajib. If none: fast 3 + 7 (2:196). Hanafi: dam shukr. |
| Sacrifice (Ifraad) | All four: sunnah (voluntary). The Udhiyah is a separate disputed ruling. |
| Tawaf al-Ifadah | All four: rukn. Start: dawn of the 10th (Hanafi, Maliki) or the second half of the night (Shafi'i, Hanbali). |
| Tawaf of Arrival (Qiraan, Ifraad) | Hanafi, Shafi'i, Hanbali: sunnah. Maliki: wajib. |
| Remaining in ihram (Qiraan, Ifraad) | All four: the prohibitions of ihram are haram until leaving ihram |
| Days 11–13 | Maliki, Shafi'i, Hanbali: stoning and the nights in Mina are wajib. Hanafi: stoning is wajib, the nights are sunnah. Leaving on the 12th (2:203); the deadline is sunset (majority) or dawn of the 13th (Hanafi). |
| Farewell Tawaf | Hanafi, Shafi'i, Hanbali: wajib. Maliki: sunnah. Menstruating women excused. |

These are the commonly cited positions of the four schools, written from general knowledge. **Each must be checked against the cited work** (and, where the school has several views, against its relied-upon view) before approval. The baseline methodology (D-05) is still open. Showing all four schools is a provisional choice.

### 3.2 Hadith references to verify

Bukhari 1, 1542, 1549, 1562, 1691, 1727, 1751, 1755. Muslim 1177, 1181, 1184, 1211, 1218, 1227, 1290, 1301, 1306, 1315, 1328, 1907. Abu Dawud 1892, 1949, 1950. Tirmidhi 889, 3585.

For each one, confirm:
- the number in the chosen edition;
- the narrator;
- that the narration supports the step it is linked to.

Outside Bukhari and Muslim, also record the grading scholar and work. Then import the wording by tooling.

### 3.3 Duas

| Dua | Wording | Link to verify |
|---|---|---|
| Talbiyah | Bukhari 1549 (hadith-api) | Number and narrator match. Muslim 1184 still to check in the Abd al-Baqi edition. |
| Between the Yemeni Corner and the Black Stone | 2:201 (Tanzil) | Abu Dawud 1892. Said between the two corners in each round, not tied to a round number. |
| Going to the Station of Ibrahim | 2:125 excerpt (Tanzil) | Muslim 1218 |
| Approaching Safa | 2:158 excerpt (Tanzil) | Muslim 1218 |
| Best dua of the Day of Arafah | Tirmidhi 3585 (hadith-api) | **Grading disputed:** al-Tirmidhi says "hasan gharib" and notes a narrator who is not strong. Ahmad Shakir and al-Albani: hasan. Zubair Ali Za'i: da'if. The app shows the grading and this note. The board must decide whether to use it. |

No dua is assigned to a specific tawaf round. Prescribed duas are listed with their evidence. General supplication is not given set wording.

## 4. Unresolved items

| Topic | State in the app |
|---|---|
| Baseline methodology (D-05) | Open. The app shows all four schools side by side. |
| Order of the rites on the 10th | Order note, plus Muslim 1306 linked as evidence on the stoning step. Ruling detail still to review. |
| Delegating stoning for those unable | Note only |
| Translations of the meaning | None. The app shows "translation pending". |
| Common mistakes | Not written |

## 5. Blockers before any Hajj content can be published

1. Appoint and register reviewers: at least 2 sharia reviewers, 1 language reviewer each for Somali and English, and one for Arabic UI text. Confirm D-06.
2. Decide the methodology (D-05).
3. Confirm sources S-1 … S-5. Compare the Tanzil text with the chosen mushaf. Choose the hadith editions.
4. Check every ruling in §3.1 against the cited work, and record the volume and page.
5. Verify the hadith references in §3.2. Import the wording and the grading by tooling. Two have been imported (Bukhari 1549, Tirmidhi 3585) and still need comparing with printed editions.
6. Add licensed translations of the meaning (so, en).
7. Write and review the common mistakes.
8. Approve each record (quorum, current revision).
9. Educational illustrations (Phase 09).
