# Special Circumstances Report (Phase 10)

> **Status: DRAFT, NOT REVIEWED.** No topic has been approved by a qualified reviewer. All records are drafts and are hidden in production.

## 1. Scope

`assets/data/special_circumstances.json`: 17 topics, all 17 cases the brief asks for. Screen S24 `/guides/special`; detail S24b `/topic/:id`.

## 2. General guidance vs individual advice

Each topic carries `askScholar`:
- **`askScholar: true`** shows the "Ask a scholar" tag and the note *"This is general guidance. For your own case, ask a scholar qualified in Hajj."* It is used where the outcome depends on details of the person's case: a missed or forgotten rite, crossing the miqat, ihsar, missing Arafah, illness, emergencies.
- **`askScholar: false`** shows "General guidance". It is used where the guidance is the same for everyone: wheelchair use, doubt in the tawaf or sa'i count, early departure from Muzdalifah.

The app never tells a pilgrim which compensation they owe. Dam topics warn: *"Do not assign yourself a dam without asking a scholar."*

## 3. Topics

| ID | Topic (en) | Classification | Evidence | Ask scholar | Status |
|---|---|---|---|---|---|
| `sc_menstruation` | Menstruation during Hajj or Umrah | haram (all) | h:bukhari:1650, h:bukhari:1755 | yes | draft |
| `sc_postpartum` | Postpartum bleeding | haram (all) | h:abu_dawud:1743, h:abu_dawud:1744 | yes | draft |
| `sc_illness` | Illness and physical weakness | sunnah (shafii, hanbali) | q:64:16, h:bukhari:5089, h:bukhari:1619 | yes | draft |
| `sc_elderly` | Elderly pilgrims | mubah (hanafi, shafii, hanbali) | h:bukhari:1513, h:bukhari:1680, q:64:16 | yes | draft |
| `sc_disability` | Pilgrims with disabilities | — | q:2:286, q:64:16 | yes | draft |
| `sc_wheelchair` | Wheelchair users | mubah (all) | h:bukhari:1619 | no | draft |
| `sc_forgot_ritual` | Forgetting a ritual | — | h:ibn_majah:2045, h:bukhari:1736 | yes | draft |
| `sc_missed_ritual` | Missing a ritual | — | q:2:196 | yes | draft |
| `sc_doubt_tawaf` | Doubting the number of tawaf rounds | — | h:bukhari:401 | no | draft |
| `sc_doubt_sai` | Doubting the number of sa’i passages | — | h:bukhari:401, q:2:158 | no | draft |
| `sc_miqat_without_ihram` | Crossing the miqat without ihram | wajib (all) | h:bukhari:1526 | yes | draft |
| `sc_interrupted` | Interrupted tawaf or sa’i | — | h:bukhari:1650 | yes | draft |
| `sc_missed_arafah` | Missing Arafah | rukn (all) | h:abu_dawud:1949, h:tirmidhi:889 | yes | draft |
| `sc_early_muzdalifah` | Early departure from Muzdalifah | mubah (all) | h:bukhari:1680, h:bukhari:1678 | no | draft |
| `sc_stoning_proxy` | Unable to stone personally | — | q:64:16, h:tirmidhi:927 | yes | draft |
| `sc_ihsar` | Unable to complete Hajj or Umrah | wajib (all) | q:2:196, h:bukhari:1809, h:bukhari:5089 | yes | draft |
| `sc_emergency` | Emergency situations | — | q:2:196, q:64:16, q:2:286 | yes | draft |

## 4. Evidence notes

- **Doubt in counting** (`sc_doubt_tawaf`, `sc_doubt_sai`) cites Bukhari 401 (forgetfulness in prayer). It is used **by analogy**, as stated in the topic. It is not a text about tawaf.
- **Stoning by proxy** (`sc_stoning_proxy`) cites al-Tirmidhi 927, graded daif in the dataset. The topic says so and relies on the principles of capacity (Q 64:16) and deputising.
- **Missing Arafah** cites Abu Dawud 1949 and al-Tirmidhi 889. These were already in the dataset; their Arabic text is still missing (pre-existing C09 in prod).
- **The condition in ihram** (Bukhari 5089) is shown as effective for Shafi'is and Hanbalis only.

## 5. Open items for reviewers

1. Confirm the muwalat (continuity) positions in `sc_interrupted`.
2. Confirm the definition of ihsar per school in `sc_ihsar`.
3. Confirm the Hanafi and Maliki positions on proxy Hajj for the living (`sc_elderly`).
4. Decide whether any topic marked general should become "ask a scholar", or the reverse.
