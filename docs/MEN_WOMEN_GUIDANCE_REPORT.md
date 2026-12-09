# Men and Women Guidance Report (Phase 10)

> **Status: DRAFT, NOT REVIEWED.** No topic in this report has been approved by a qualified reviewer. Every record has `review.status = draft`, no approvals, and is hidden in the production channel. Automated checks are not scholarly verification.

## 1. Scope

| Area | File | Topics | Screen |
|---|---|---|---|
| Guidance for men | `assets/data/men_guidance.json` | 11 | S23m `/guides/men` |
| Guidance for women | `assets/data/women_guidance.json` | 12 | S23w `/guides/women` |

Both are reached from S05 (Guides hub), then S23 (Men and women). Each topic opens S24b `/topic/:id`.

## 2. How the content was produced

- **Drafting.** Practical points, details and per-school positions were drafted from general fiqh knowledge. Each position names its schools and cites the standard work of that school: `src_badai` (Hanafi), `src_sharh_kabir` (Maliki), `src_majmu` (Shafi'i), `src_mughni` (Hanbali). The page and volume references inside those works have **not** been checked.
- **No hand-typed religious wording.** Quranic text comes from the Tanzil quran-uthmani import (`q:*`). Hadith Arabic comes from the hadith-api import (fawazahmed0, jsDelivr), with the number and topic checked against the dataset. Muslim hadith stay references only, because the dataset's Muslim numbering is not Abd al-Baqi's.
- **Disputes shown, not settled.** Where the schools differ, each view is listed with its schools (for example women shaving: makruh for Hanafis, Shafi'is and Hanbalis, haram for Malikis; the Maliki view on idtiba' is left to the reviewer).
- **No added restrictions.** Women's topics do not add restrictions beyond what the cited schools state. Weak or disputed narrations (Abu Dawud 1833 on face covering, Abu Dawud 1744, al-Tirmidhi 927) are labelled as such in the topic details.

## 3. Men — topics

| ID | Topic (en) | Classification | Evidence | Ask scholar | Status |
|---|---|---|---|---|---|
| `men_ihram_clothing` | Ihram clothing for men | wajib (all); sunnah (all) | h:bukhari:1838, h:bukhari:1542 | no | draft |
| `men_entering_ihram` | Entering the state of ihram | rukn (maliki, shafii, hanbali); shart (hanafi); wajib (all) | h:bukhari:1, h:bukhari:1526 | no | draft |
| `men_preparation` | Recommended preparation | sunnah (all); sunnah (hanafi, shafii, hanbali); makruh (maliki) | h:tirmidhi:830, h:bukhari:1539 | no | draft |
| `men_head_covering` | Head covering | haram (all); haram (hanafi, maliki); mubah (shafii, hanbali) | h:bukhari:1265, h:bukhari:1838 | no | draft |
| `men_clothing_footwear` | Clothing and footwear | haram (all) | h:bukhari:1838, h:bukhari:1542 | no | draft |
| `men_perfume` | Perfume | haram (all) | h:bukhari:1838, h:bukhari:1536, h:bukhari:1265 | no | draft |
| `men_talbiyah` | The talbiyah | sunnah (shafii, hanbali); wajib (maliki); shart (hanafi) | h:abu_dawud:1814, h:bukhari:1549 | no | draft |
| `men_idtiba_ramal` | Idtiba’ and ramal | sunnah (all); sunnah (hanafi, shafii, hanbali) | h:bukhari:1603, h:abu_dawud:1883 | no | draft |
| `men_green_markers` | The green markers in sa’i | sunnah (all) | h:muslim:1218, q:2:158 | no | draft |
| `men_hair` | Shaving or shortening | wajib (hanafi, maliki, hanbali); rukn (shafii) | q:48:27, h:bukhari:1727 | no | draft |
| `men_mistakes` | Common mistakes specific to men | — | h:bukhari:1838 | no | draft |

## 4. Women — topics

| ID | Topic (en) | Classification | Evidence | Ask scholar | Status |
|---|---|---|---|---|---|
| `women_ihram_clothing` | Ihram clothing for women | mubah (all) | h:bukhari:1838 | no | draft |
| `women_entering_ihram` | Entering the state of ihram | sunnah (all) | h:abu_dawud:1743, h:abu_dawud:1744, h:bukhari:1526 | no | draft |
| `women_face_gloves` | Face covering and gloves | haram (all); haram (maliki, shafii, hanbali); mubah (hanafi); mubah (all) | h:bukhari:1838, h:abu_dawud:1833 | no | draft |
| `women_talbiyah` | The talbiyah for women | makruh (all) | h:tirmidhi:927, h:bukhari:1549 | no | draft |
| `women_tawaf_sai` | Tawaf and sa’i | shart (maliki, shafii, hanbali); wajib (hanafi); sunnah (all) | h:bukhari:1650, h:muslim:1218 | no | draft |
| `women_hair` | Shortening the hair | wajib (all); makruh (hanafi, shafii, hanbali); haram (maliki) | h:abu_dawud:1985 | no | draft |
| `women_menstruation` | Menstruation — الحيض | haram (maliki, shafii, hanbali); haram (hanafi); mubah (all) | h:bukhari:1650, h:bukhari:1755, h:abu_dawud:1744 | yes | draft |
| `women_postpartum` | Postpartum bleeding — النفاس | haram (all) | h:abu_dawud:1743, h:abu_dawud:1744 | yes | draft |
| `women_purification` | Purification | wajib (all) | h:bukhari:1650, h:abu_dawud:1744 | yes | draft |
| `women_delayed_rituals` | Delayed or incomplete rituals | mubah (maliki, shafii, hanbali); wajib (hanafi) | h:muslim:1211, h:bukhari:1650 | yes | draft |
| `women_mahram` | The mahram | shart (hanafi, hanbali); mubah (maliki, shafii) | h:bukhari:1862 | yes | draft |
| `women_mistakes` | Common mistakes specific to women | — | h:bukhari:1838 | no | draft |

Menstruation (الحيض) and postpartum bleeding (النفاس) are covered both here and in the Special circumstances section (`sc_menstruation`, `sc_postpartum`), which point back to these topics.

## 5. Screen behaviour

Each detail screen shows:
- the title and draft label
- a tag: "General guidance" or "Ask a scholar"
- the audience tag
- the illustration (Phase 09 asset, or the pending placeholder)
- practical guidance
- the classification per school
- the labelled details
- warnings
- the "ask a scholar" note where needed
- related common mistakes
- expandable evidence
- links to related guide steps
- a bookmark button marked "coming soon" (stable key `topic:<id>`)

Prod builds hide every topic until it is approved (`ContentSnapshot.isVisible`).

## 6. Open items for reviewers

1. Check every position against the cited work and add page references.
2. Confirm or correct the Maliki ruling on idtiba' (`men_idtiba_ramal`).
3. Confirm the women's face-covering and gloves positions (`women_face_gloves`, `proh_women_niqab_gloves`).
4. Confirm the wording of the mahram topic (`women_mahram`), where the schools differ on travelling with a trustworthy group.
5. Add language review for the Somali and Arabic text.
