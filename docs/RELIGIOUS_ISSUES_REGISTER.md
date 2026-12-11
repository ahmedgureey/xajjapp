# Religious Issues Register (Phase 17)

Date: 2026-12-09. Source of truth: the `issues` section of `docs/CONTENT_APPROVAL_REGISTER.json`; this page is generated from it. An issue is closed only by a recorded reviewer decision (`decision.reviewerId` and `decision.date`); the release gate (`dart run tool/release_gate.dart`) enforces this.

## Summary

| Severity | Open | Closed |
|---|---|---|
| CRITICAL | 1 | 0 |
| HIGH | 3 | 0 |
| MEDIUM | 10 | 0 |
| LOW | 2 | 0 |
| **Total** | **16** | **0** |

Release rule: any open CRITICAL or HIGH issue blocks release. **Release is blocked** (1 CRITICAL, 3 HIGH open).

Corrections applied to religious content in Phase 17: **none**. Every correction below is a proposal waiting for a reviewer decision, as the brief requires (record before applying).

## Severity scale

| Severity | Meaning |
|---|---|
| CRITICAL | Content could be wrong in a way that invalidates a rite, or nothing is approved at all. Blocks release. |
| HIGH | Unverified ruling, evidence or text that the user relies on. Blocks release. |
| MEDIUM | Gap or inconsistency that must be fixed or decided before approval. |
| LOW | Cosmetic or documentation point. |

## Issues

### RCI-001 — CRITICAL — review

- **Status:** open (not applied)
- **Items:** all content
- **Finding:** No qualified reviewer is recorded (religious_sources.json lists 0 reviewers) and no item has any approval. All religious content is draft or pending_review. The production channel hides it all.
- **Proposed correction:** Appoint the review board, record each reviewer in religious_sources.json, and review every record with the Scholar Review Package. Approvals must be entered by the reviewers, never by the editor or by Claude Code.
- **Reviewer decision:** none recorded

### RCI-002 — HIGH — fiqh

- **Status:** open (not applied)
- **Items:** `rul_tamattu_ihram_umrah`, `rul_tamattu_umrah_tawaf`, `rul_tamattu_umrah_sai`, `rul_tamattu_umrah_hair`, `rul_tamattu_makkah_stay`, `rul_tamattu_ihram_hajj`, `rul_tamattu_mina8`, `rul_tamattu_arafah` … (58 in total; full list in the register)
- **Finding:** All 58 rulings (and the school positions inside the guidance files) were AI-drafted from general fiqh knowledge. The cited works (al-Sharh al-Kabir, al-Majmu', al-Mughni, Bada'i' al-Sana'i') have no volume or page. No position has been checked against its school's text.
- **Proposed correction:** A qualified jurist of each school checks every position against the cited work, adds volume and page, corrects the category or note where needed, and records the decision. Until then the rulings stay draft.
- **Reviewer decision:** none recorded

### RCI-003 — HIGH — hadith

- **Status:** open (not applied)
- **Items:** `h:muslim:1907`, `h:muslim:1181`, `h:muslim:1211`, `h:muslim:1184`, `h:muslim:1177`, `h:muslim:1218`, `h:muslim:1227`, `h:muslim:1290` … (13 in total; full list in the register)
- **Finding:** The 13 Sahih Muslim records are reference-only. The imported hadith-api edition does not use Fuad Abd al-Baqi numbering, so the number, narrator and wording could not be confirmed by script.
- **Proposed correction:** Check each number against a printed Abd al-Baqi edition (or a source that uses it), confirm the narrator and the point it supports, then import the Arabic by script from that source. Do not type it by hand.
- **Reviewer decision:** none recorded

### RCI-004 — HIGH — hadith

- **Status:** open (not applied)
- **Items:** `h:abu_dawud:1833`, `h:tirmidhi:927`
- **Finding:** Two narrations graded da'if by every grader in the dataset are cited as evidence: Abu Dawud 1833 (women lowering a cloth over the face) in women_face_gloves and proh_women_niqab_gloves; al-Tirmidhi 927 (stoning for children) in women_talbiyah, mis_talbiyah_women_loud and sc_stoning_proxy. For 927 the relevant part is al-Tirmidhi's report of scholarly agreement, not the weak chain. The grade is recorded, but the screens may read as if the weak narration is the basis of the ruling.
- **Proposed correction:** Reviewer decides for each use: keep with the weakness stated beside it, replace with stronger evidence, or point to the scholarly agreement as the basis. No change applied by the editor.
- **Reviewer decision:** none recorded

### RCI-005 — MEDIUM — quran

- **Status:** open (not applied)
- **Items:** `q:3:97`
- **Finding:** The home verse (Al Imran 3:97, part) comes from the owner's text (src_owner_home_verse) in simplified script, not Uthmani. Its letters match an excerpt of the Tanzil text, but its spelling and marks differ from every other Quran record.
- **Proposed correction:** Reviewer checks it against a printed mushaf and decides whether to replace it with the Tanzil Uthmani excerpt (imported by script) so the app uses one script.
- **Reviewer decision:** none recorded

### RCI-006 — LOW — quran

- **Status:** open (not applied)
- **Items:** `q:2:158`, `q:2:203`
- **Finding:** These two excerpts leave out the leading rub' al-hizb mark (۞) that the Tanzil text carries. The verse wording is otherwise identical.
- **Proposed correction:** Proposed: no change. The mark is a section sign, not part of the verse wording. Reviewer to confirm.
- **Reviewer decision:** none recorded

### RCI-007 — MEDIUM — translation

- **Status:** open (not applied)
- **Items:** `q:3:97`, `q:2:125`, `q:2:158`, `q:2:196`, `q:2:197`, `q:2:198`, `q:2:199`, `q:2:201` … (92 in total; full list in the register)
- **Finding:** No Quran (21) or hadith (71) record has a Somali or English translation (92 C04 warnings). Screens show the editor's short explanation instead, which is not a translation.
- **Proposed correction:** Choose an approved Somali and English Quran translation and a hadith translation, import them by script with their licence and source, and give each language its own language review.
- **Reviewer decision:** none recorded

### RCI-008 — MEDIUM — hadith

- **Status:** open (not applied)
- **Items:** `h:abu_dawud:1949`, `h:abu_dawud:1950`, `h:abu_dawud:1892`, `h:tirmidhi:889`
- **Finding:** Four reference-only narrations outside Bukhari and Muslim have no grade or grader (C09). The imported dataset does give grades: Abu Dawud 1949 Sahih (al-Albani, Muhyi al-Din Abd al-Hamid, al-Arna'ut; Zubair Ali Za'i: isnad sahih); 1950 Sahih (al-Albani; al-Arna'ut: hasan sahih); 1892 Hasan (al-Albani, Abd al-Hamid; Za'i: isnad hasan); al-Tirmidhi 889 Sahih (Shakir, al-Albani; Za'i: isnad sahih).
- **Proposed correction:** Proposed: copy these grades by script from the dataset into grading/gradedBy with sourceId src_hadith_api, and import the Arabic text by script. Not applied: a hadith reviewer must confirm.
- **Reviewer decision:** none recorded

### RCI-009 — MEDIUM — hadith

- **Status:** open (not applied)
- **Items:** `h:tirmidhi:3585`, `h:abu_dawud:1883`, `h:abu_dawud:1744`, `h:tirmidhi:3513`, `h:tirmidhi:830`
- **Finding:** Disputed gradings. The record grade follows the majority of graders, and the dissent (Zubair Ali Za'i: da'if, and others) is recorded in gradedBy. The audit confirmed each record's grades against the dataset. tirmidhi:3585 supports dua_arafah and tirmidhi:3513 supports dua_afw.
- **Proposed correction:** Reviewer confirms the disputed grade is shown as disputed wherever the narration is used, and decides whether it is suitable as evidence.
- **Reviewer decision:** none recorded

### RCI-010 — MEDIUM — guidance

- **Status:** open (not applied)
- **Items:** `mis_umrah_women_run`
- **Finding:** The common mistake 'women running between the green markers' has no evidence (C13).
- **Proposed correction:** Reviewer supplies evidence or a cited scholarly statement (e.g. a report of scholarly agreement), imported by script; otherwise the item stays draft.
- **Reviewer decision:** none recorded

### RCI-011 — MEDIUM — guidance

- **Status:** open (not applied)
- **Items:** `sc_early_muzdalifah`, `sc_wheelchair`, `fid_hady`
- **Finding:** These records do not tell the user to seek individual scholarly advice (askScholar false), although the answer depends on the school and the person's situation (who may leave Muzdalifah early and when; tawaf and sa'i in a wheelchair; who owes a hady and the fasting substitute).
- **Proposed correction:** Proposed: set askScholar to true with a new review revision. Not applied; reviewer to decide.
- **Reviewer decision:** none recorded

### RCI-012 — MEDIUM — consistency

- **Status:** open (not applied)
- **Items:** `rul_tamattu_umrah_tawaf`, `rul_umrah_tawaf`
- **Finding:** The Umrah tawaf ruling shows the Hanafi detail (four rounds the pillar, purity obligatory rather than a condition); the Tamattu' Umrah tawaf ruling presents one unanimous position without it. Both say rukn, so there is no contradiction, but the detail differs between screens.
- **Proposed correction:** Proposed: give rul_tamattu_umrah_tawaf the same school positions as rul_umrah_tawaf after a jurist confirms them.
- **Reviewer decision:** none recorded

### RCI-013 — MEDIUM — illustration

- **Status:** open (not applied)
- **Items:** `ill_tawaf_top_view`, `ill_sai_passages`, `ill_jamarat_day10`, `ill_jamarat_tashreeq`, `ill_hajj_journey`, `ill_miqat_map`, `ill_umrah_preparation`, `ill_miqat_crossing` … (41 in total; full list in the register)
- **Finding:** All 63 illustrations (41 for the guides, 22 for the topic pages, added 2026-12-11) are original vectors drafted with AI help (createdBy editor:ai-draft), status draft, never reviewed. The audit checked that the tawaf drawings run counter-clockwise with the Kaaba on the left, and that the sa'i diagram numbers seven passages starting at Safa and ending at Marwah, as the text says. This is not expert verification.
- **Proposed correction:** A reviewer checks each drawing (direction, route, the Hijr, the green markers, the Jamarat order, men's and women's clothing) and records the decision.
- **Reviewer decision:** none recorded

### RCI-014 — MEDIUM — audio

- **Status:** open (not applied)
- **Items:** all content
- **Finding:** There are 0 audio recordings. audio_manifest.json plans 26 (duas and adhkar). Every dua screen has no recitation.
- **Proposed correction:** Record or license the recitations, have a qualified reciter check them, and add them with their own review. Until then the audio is documented as missing.
- **Reviewer decision:** none recorded

### RCI-015 — LOW — evidence

- **Status:** open (not applied)
- **Items:** `tamattu_prep`, `qiran_prep`, `ifrad_prep`
- **Finding:** The three Hajj preparation steps have no evidence. They contain practical advice (documents, health, learning the rites) rather than rulings.
- **Proposed correction:** Reviewer confirms no religious claim in these steps needs evidence, or adds it.
- **Reviewer decision:** none recorded

### RCI-016 — MEDIUM — translation

- **Status:** open (not applied)
- **Items:** `dua_talbiyah`, `dua_between_corners`, `dua_maqam`, `dua_safa`, `dua_arafah`, `dua_masjid_entry`, `dua_travel`, `dua_farewell_traveller` … (26 in total; full list in the register)
- **Finding:** The 52 Somali and English translations of the 21 duas and 5 adhkar are editor drafts (sourceId src_draft_translation), never language-reviewed. All 26 were read against the Arabic in Phase 17 and no meaning error was found, but a native Somali reviewer should check two points: dua_talbiyah renders labbayk as 'Waa ii jooga', which may not be idiomatic, and the Somali of adh_bismillah is hard to read.
- **Proposed correction:** A Somali and an English language reviewer each check every translation against the Arabic and record a language approval. Rewording waits for that review.
- **Reviewer decision:** none recorded

