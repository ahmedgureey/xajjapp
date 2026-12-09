# Illustration Verification Report (Phase 09)

Date: 2026-12-09 · Content version 0.2.0-dev

## Summary

| Item | Result |
|---|---|
| Illustrations produced | 41 (6 diagrams, 12 Umrah, 11 Hajj, 3 men, 2 women, 7 correct vs incorrect) |
| Approved | **0** |
| Status | All `draft`, revision 1, no reviewers, no approvals |
| Shown in production | **None.** The step screens keep the placeholder. |
| Shown in development | Yes, with the Draft label |
| Licence | Original vector artwork made for this project. No third-party, stock or AI-model images. |
| Automated checks | Passed (see below) |
| Scholarly / expert review | **Not done.** Needs the review board. |

These illustrations were produced with AI help. The checks below are
automated checks plus the editor's own visual self-check. **They are not
verification.** The status must not change from `draft` until a qualified
reviewer signs off each record.

## 1. Automated checks (done)

| Check | Tool | Result |
|---|---|---|
| Every asset exists, is bundled in pubspec and has no links | `test/content/illustration_content_test.dart` | Pass |
| No text in images except single digits | same | Pass |
| Each of the 61 steps has exactly one top illustration | same | Pass |
| Every asset file is used by a record | same | Pass |
| Title, description and legend exist in so/en/ar | same | Pass |
| Each correct vs incorrect image has one correct and one incorrect panel, with a tick and a cross | same | Pass |
| Sa'i diagram numbers passages 1–7 | same | Pass |
| Broken references and remote URLs are reported | validator + test | Pass |
| Dev validator: no illustration issues | `dart run tool/validate_content.dart` | 0 errors |
| Prod validator: 41 "unapproved in production" errors | `--channel=prod` | Expected |
| Step screen: top image, tiles, zoom viewer, legend | `test/features/illustrations_test.dart` | Pass |
| Arabic RTL page; drawing stays left-to-right | same | Pass |
| English and Arabic legends | same | Pass |
| Dark mode colour mapper | same + data test | Pass |
| Screen reader label and enlarge hint | same | Pass |
| Production channel shows no illustrations | same | Pass |
| No overflow on tawaf and sa'i steps (so/en/ar, light/dark, 320×568, text 2.0×) | `test/l10n/screens_overflow_test.dart` | Pass |
| `dart format .`, `flutter analyze`, `flutter test` | — | Clean · No issues · 295 tests pass |

## 2. Editor self-check (done; not verification)

All 41 drawings were viewed in a browser gallery at full size. These problems were found and fixed:

- The incorrect Hijr route crossed the Kaaba. It now runs inside the Hijr along the wall.
- The Hijr bulge was too large. It was reduced.
- The worshipper after tawaf was not behind the Maqam. They are now on the Kaaba→Maqam line.
- The scissors looked like the red cross mark. They were redrawn as scissors.
- A number badge covered an arrowhead. It was moved.
- The hand and sheep shapes were broken. They were redrawn.

## 3. Items the review board must check

Every record needs sign-off. These need particular attention:

| # | Record(s) | Question |
|---|---|---|
| 1 | ill_tawaf_top_view, ill_tawaf_start, ill_cm_tawaf_route | Are the Kaaba corners, Hijr, door and Maqam placed acceptably for a schematic? Is the start line at the Black Stone shown clearly? |
| 2 | ill_cm_tawaf_route | Is walking through the Hijr correctly shown as a mistake for all schools? |
| 3 | ill_sai_passages, ill_green_markers | Is the position of the green markers between Safa and Marwah acceptable for a schematic? |
| 4 | ill_miqat_map | Are the five miqat bearings acceptable as a schematic? (1 Dhul-Hulayfah N, 2 Juhfah NW, 3 Dhat Irq NE, 4 Qarn al-Manazil E, 5 Yalamlam S) |
| 5 | ill_jamarat_day10, ill_jamarat_tashreeq | Is the order small → middle → Aqabah correct as shown? On the 10th, is only Aqabah shown? |
| 6 | ill_cm_jamarat | Is "throwing all seven at once counts as one" agreed by all four schools, so that it can be shown as incorrect? |
| 7 | ill_cm_hair_women | Is "women do not shave the head" agreed by all four schools? (evidence: Abu Dawud 1985) |
| 8 | ill_ihram_women | Is the women's dress modest and accurate (face and hands open)? |
| 9 | ill_idtiba_ramal | Idtiba' and ramal are for men, and only in the tawaf that is followed by sa'i (ramal in the first three rounds). Does the drawing and legend say this correctly? |
| 10 | ill_ihram_tamattu / qiran / ifrad | Are the timelines correct: Tamattu' with a break in ihram and hady; Qiran continuous with hady; Ifrad continuous without obligatory hady? |
| 11 | ill_cm_ihram_men | Is "sewn clothing for men in ihram" correctly shown as incorrect? |
| 12 | All | Are the evidence links (`evidenceIds`) suitable for each illustration? |
| 13 | All | Are the Somali, English and Arabic descriptions and legends accurate? |

A design reviewer should also check contrast in dark mode on a real device,
and that the drawings fit the reference design.

## 4. How to approve a record

A reviewer:

1. Checks the drawing in the app (development build) and its legend in all three languages.
2. Adds an entry to `review.approvals` with their reviewer ID, role and date.
3. Sets `review.status` according to `docs/CONTENT_VERIFICATION_GUIDELINES.md`.

The editor and AI never do these steps.

## 5. Blockers before production

- Scholarly review of all 41 records (items 1–13 above).
- Geography check of the schematic diagrams by someone who knows the sites.
- Translation review of the descriptions and legends.
- Optional: replace the schematic drawings with professionally illustrated artwork, if the project wants it.
