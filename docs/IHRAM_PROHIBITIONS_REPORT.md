# Ihram Prohibitions Report (Phase 10)

> **Status: DRAFT, NOT REVIEWED.** No prohibition has been approved by a qualified reviewer. All records are drafts and are hidden in production.

## 1. Scope

`assets/data/ihram_prohibitions.json`: 9 prohibitions. Screen S24p `/guides/prohibitions`; detail S24b.

Every prohibition has all eight labelled parts the brief asks for. `test/content/guidance_content_test.dart` enforces this.

| Part (`kind`) | Shown as |
|---|---|
| `applies_to` | Who it applies to |
| `exceptions` | Exceptions |
| `consequence` | Consequence and compensation |
| `deliberate` | If done deliberately |
| `forgetful` | If done forgetfully |
| `ignorance` | If done out of ignorance |
| `necessity` | In case of necessity |
| `differences` | Scholarly differences |

Each also has a classification per school (`positions`), evidence, and a link to the ihram steps.

## 2. Prohibitions

| ID | Topic (en) | Classification | Evidence | Ask scholar | Status |
|---|---|---|---|---|---|
| `proh_hair` | Cutting hair | haram (all) | q:2:196, h:bukhari:1814 | no | draft |
| `proh_nails` | Cutting nails | haram (all) | q:2:196 | no | draft |
| `proh_perfume` | Applying perfume | haram (all) | h:bukhari:1838, h:bukhari:1536, h:bukhari:1265 | no | draft |
| `proh_men_clothing` | Restricted clothing for men | haram (all) | h:bukhari:1838, h:bukhari:1542, h:bukhari:1536 | no | draft |
| `proh_men_head` | Head covering for men | haram (all) | h:bukhari:1265, h:bukhari:1838 | no | draft |
| `proh_women_niqab_gloves` | Niqab and gloves for women | haram (all); haram (maliki, shafii, hanbali); mubah (hanafi) | h:bukhari:1838, h:abu_dawud:1833 | no | draft |
| `proh_hunting` | Hunting land animals | haram (all) | q:5:95, q:5:96, h:bukhari:1821 | no | draft |
| `proh_marriage` | Marriage contracts | haram (maliki, shafii, hanbali); mubah (hanafi) | h:muslim:1409 | no | draft |
| `proh_intimacy` | Sexual relations and related acts | haram (all) | q:2:197 | yes | draft |

## 3. Deliberate, forgetful, ignorance and necessity

The draft follows the usual split described in the cited works:
- **Acts of destruction** (hair, nails, hunting). For most scholars, including Shafi'is and Hanbalis, compensation is due even when the act was forgotten or done unknowingly.
- **Acts of enjoyment** (perfume, clothing, head covering, niqab and gloves). For Shafi'is and Hanbalis, nothing is due when forgotten or unknown, and the person must stop at once. For Hanafis and Malikis, the fidya is due even then.
- **Necessity.** The act is allowed without sin, and the fidya of choice is due (Q 2:196; Ka'b ibn Ujrah, Bukhari 1814).
- **Marriage.** No fidya. For the majority the contract is void. Hanafis hold it valid.
- **Intercourse.** The outcome depends on the timing relative to the first release, and on whether forgetting or ignorance excuses it, where the schools differ.

## 4. Open items for reviewers

1. Check each minimum amount (hair, nails, perfume, clothing) against the cited works.
2. Confirm the Maliki position on an umbrella (`proh_men_head`).
3. Confirm the raj'ah exception and the Hanbali narrations (`proh_marriage`).
4. Muslim 1409 is a reference only. A reviewer should check it against an Abd al-Baqi edition before approval.
