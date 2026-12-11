# Hadith Verification Report (Phase 17)

Date: 2026-12-09 · Content version 0.2.0-dev

> **No hadith record is verified or approved.** The checks compare the stored records with an imported copy of the hadith-api dataset (fawazahmed0, `@1`, via jsDelivr) by script. They prove faithful copying and consistent metadata, not authenticity. Gradings are reported as the dataset gives them, with the grader's name. No grade was invented.

## 1. Method

| Item | Detail |
|---|---|
| Reference data | hadith-api editions `ara-bukhari`, `ara-muslim`, `ara-abudawud`, `ara-tirmidhi`, `ara-ibnmajah`, `ara-nasai`, fetched into the session scratchpad with the user's permission. Not bundled. |
| Text check | The stored Arabic must be a continuous part of the dataset text at the same number. Levels: exact excerpt / identical words except final punctuation / different. |
| Number check | The number must exist in the edition. For Sahih Muslim this proves nothing, because the dataset does not use Fuad Abd al-Baqi numbering. |
| Narrator check | A script looked for the narrator's name in the isnad; names it could not find were read by hand at the start of the chain. |
| Grading check | For narrations outside Bukhari and Muslim, the record's grade and graders were compared with the dataset's `grades` list. |

## 2. Collections

| Collection | Edition / numbering | Records | With Arabic | Reference only |
|---|---|---|---|---|
| Sahih al-Bukhari | Fath al-Bari | 34 | 27 | 7 |
| Sahih Muslim | Fuad Abd al-Baqi | 13 | 0 | 13 |
| Sunan Abi Dawud | Muhyi al-Din Abd al-Hamid | 18 | 15 | 3 |
| Jami' al-Tirmidhi | Ahmad Shakir | 5 | 4 | 1 |
| Sunan Ibn Majah | Abd al-Baqi | 1 | 1 | 0 |
| **Total** | | **71** | **47** | **24** |

## 3. Results

| Check | Result |
|---|---|
| Arabic text: exact continuous excerpt | 33 of 47 |
| Arabic text: identical word for word, differing only in final punctuation (the dataset ends with `.` or `"` and invisible direction marks) | 14 of 47 (Bukhari 1613, 1838, 1814, 1736, 1513, 1619, 5089, 1862, 1536, 1821, 401, 1669, 1750, 6306) |
| Arabic text: different wording | **0** |
| Narrator confirmed (non-Muslim records) | 58 of 58 (47 by script, 11 by reading the isnad: Abu Dawud 1814, 465, 1883, 5088, 5068; Bukhari 1597, 1603, 1609, 1536, 401; al-Tirmidhi 927) |
| Narrator confirmed (Muslim) | 0 of 13 — cannot be confirmed with this dataset (RCI-003) |
| Topic matches the explanation (reference-only, non-Muslim) | 11 of 11, by reading the dataset text |
| Grading present and matching the dataset (outside Bukhari and Muslim) | 20 of 24 |
| Grading missing (C09) | 4: Abu Dawud 1949, 1950, 1892; al-Tirmidhi 889 (RCI-008) |
| Weak narrations used as evidence | 2: Abu Dawud 1833, al-Tirmidhi 927 (RCI-004) |
| Disputed gradings, dissent recorded | 5: al-Tirmidhi 3585, 3513, 830; Abu Dawud 1883, 1744 (RCI-009) |
| Fabricated (mawdu') narrations | none found in the dataset grades |
| Somali / English translation | 0 of 71 (RCI-007). Every record has an editor's explanation in so/en/ar instead, status draft. |
| Status | 71 draft; 0 verified; 0 approved; 0 rejected |

## 4. Gradings outside Bukhari and Muslim

| ID | Record | Dataset graders |
|---|---|---|
| h:abu_dawud:1949 | **none** | Al-Albani: Sahih; Abd al-Hamid: Sahih; al-Arna'ut: Sahih; Za'i: Isnad sahih |
| h:tirmidhi:889 | **none** | Shakir: Sahih; Al-Albani: Sahih; Za'i: Isnad sahih |
| h:abu_dawud:1950 | **none** | Al-Albani: Sahih; Abd al-Hamid: Sahih; al-Arna'ut: Hasan sahih; Za'i: Isnad sahih |
| h:abu_dawud:1892 | **none** | Al-Albani: Hasan; Abd al-Hamid: Hasan; Za'i: Isnad hasan |
| h:tirmidhi:3585 | hasan (dissent recorded) | Shakir: Hasan; Al-Albani: Hasan; Za'i: Da'if |
| h:tirmidhi:830 | hasan (al-Tirmidhi: hasan gharib) | Shakir: Sahih; Al-Albani: Sahih; Ma'ruf: Hasan; Za'i: Isnad hasan |
| h:abu_dawud:1814 | sahih | Al-Albani, Abd al-Hamid: Sahih; al-Arna'ut: Hasan sahih; Za'i: Isnad sahih |
| h:abu_dawud:465 | sahih | all Sahih |
| h:abu_dawud:1883 | hasan (disputed) | Al-Albani, Abd al-Hamid: Hasan; al-Arna'ut: Hasan sahih; Za'i: Da'if |
| h:abu_dawud:1985 | sahih | Al-Albani, Abd al-Hamid: Sahih; al-Arna'ut: Hasan; Za'i: Isnad hasan |
| h:abu_dawud:1743 | sahih | all Sahih (Za'i: Sahih Muslim 1209) |
| h:abu_dawud:1744 | sahih (disputed) | Al-Albani, Abd al-Hamid: Sahih; al-Arna'ut: Sahih li-ghayrihi; Za'i: Da'if |
| h:abu_dawud:1833 | **da'if** | all Da'if |
| h:tirmidhi:927 | **da'if** | all Da'if (al-Tirmidhi: gharib) |
| h:ibn_majah:2045 | sahih | all Sahih |
| h:abu_dawud:2599 | sahih | all Sahih (al-Arna'ut: Hasan sahih) |
| h:abu_dawud:2600 | sahih | all Sahih |
| h:abu_dawud:466 | sahih | all Sahih |
| h:abu_dawud:1905 | sahih | all Sahih |
| h:abu_dawud:1522 | sahih | all Sahih |
| h:abu_dawud:5088 | sahih | all Sahih |
| h:abu_dawud:5068 | sahih | all Sahih |
| h:abu_dawud:5074 | sahih | all Sahih |
| h:tirmidhi:3513 | sahih (disputed) | Shakir, Al-Albani: Sahih; Ma'ruf: Hasan sahih; Za'i: Da'if |

## 5. Where the weak narrations are used (RCI-004)

| Narration | Used in | What it is cited for |
|---|---|---|
| Abu Dawud 1833 (da'if) | `women_face_gloves`, `proh_women_niqab_gloves` | Women letting a cloth down over the face in front of unrelated men while in ihram |
| al-Tirmidhi 927 (da'if) | `women_talbiyah`, `mis_talbiyah_women_loud`, `sc_stoning_proxy` | Stoning on behalf of children; al-Tirmidhi's report that scholars agree a woman says the talbiyah herself and does not raise her voice |

The grade is stored and shown with the evidence, but a reviewer must decide whether each use is acceptable (HIGH).

## 6. What the reviewer must do

1. Confirm the 13 Muslim numbers in an Abd al-Baqi edition, then import their Arabic by script (RCI-003).
2. Decide on the weak narrations (RCI-004) and the disputed grades (RCI-009).
3. Confirm the proposed grades for the four ungraded narrations (RCI-008).
4. Choose a hadith translation source for Somali and English (RCI-007).

## Update 2026-12-11: the 24 reference-only records now carry Arabic

At the owner's request every hadith used as evidence now shows its Arabic wording, and the
"translation not yet approved" note was removed from the evidence cards (no Somali or English
translation is shown; none exists).

| Item | Detail |
|---|---|
| Records imported | 24 (11 Bukhari / Abu Dawud / al-Tirmidhi, 13 Sahih Muslim). Now 71 of 71 have Arabic. |
| Source | hadith-api (fawazahmed0, `@1`): the per-number files used before, and the full `ara-muslim` edition. Imported by script, never typed. Invisible direction marks removed; nothing else changed. |
| Sahih Muslim numbering | The edition's `arabicnumber` field follows Fuad Abd al-Baqi (1907.01, 1907.02 …). The first sub-narration (.01) was used. Exception: 1409.01 is damaged in the dataset (words missing after «أن»), so 1409.03, same wording of the Prophet's ﷺ saying, was used. |
| Checks | Narrator found in the isnad and topic matches the record's explanation, by reading, for all 24. Re-check of all 71 against the source: 25 exact, 46 continuous excerpt, 0 different. |
| Status | Still draft. Each record got a new revision and history entry. RCI-003 is partly addressed (numbers mapped through `arabicnumber`) but stays open until a printed Abd al-Baqi edition is compared. |
