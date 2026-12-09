# Sa'i Counter Report (Phase 13)

Status: implemented, draft. No new religious wording was written. The
diagram is the existing draft `ill_sai_passages`.

## Passage model

Sa'i is seven **one-way** passages. A round trip is two passages.

| Passage | From → To | Position after |
|---|---|---|
| 1 | Safa → Marwah | Marwah |
| 2 | Marwah → Safa | Safa |
| 3 | Safa → Marwah | Marwah |
| 4 | Marwah → Safa | Safa |
| 5 | Safa → Marwah | Marwah |
| 6 | Marwah → Safa | Safa |
| 7 | Safa → Marwah | Marwah (end) |

`SaiCourse.passage(n)` gives the direction (odd n: Safa → Marwah, even n:
Marwah → Safa). `SaiCourse.positionAfter(count)` gives the position (0 and
even counts: Safa; odd counts: Marwah). Both depend only on the count, so
the direction is right after any +, − or Undo.

## Screen (S20, `/tools/sai`)

- The same ring, controls, Reset confirmation, debounce, save and restore
  as the Tawaf counter (see TAWAF_COUNTER_REPORT.md).
- "Hadda waxaad joogtaa Safa/Marwa": the current position.
- "Socodka n: Safa → Marwa": the next passage (hidden at 7/7).
- `SaiTrack`: Safa on the left, Marwah on the right, the current end
  highlighted and an arrow towards the destination. It is always laid
  out LTR, so it is not mirrored in Arabic.
- Seven passage chips: number and arrow; done ones green, the current
  one outlined.
- Instruction: "Riix + markaad gaarto <destination>".
- Remaining: `passagesLeft` (plural, including Arabic forms).
- Done: "Toddobada socod waa la tiriyay. Waxaad ku dhammaatay Marwa."
- One-way rule and "Sa'i starts at Safa" are stated under the diagram.
- Unsure: link to the approved guidance topic `sc_doubt_sai`.

## Sessions

Keyed `sai:<stepId>`: `umrah_sai`, `tamattu_umrah_sai`,
`tamattu_sai_hajj`, `qiran_sai_early`, `qiran_sai_late`, and the `ifrad_`
equivalents. Switching the Tawaf | Sa'i tab keeps the ritual.

Guided, learning, Home and the explicit "mark step" work as for Tawaf.

## Not done / limits

- No device test, as for Tawaf.
- Whether a pilgrim of Qiraan or Ifraad does the Sa'i early or late is a
  choice the guide already explains. The counter keeps two separate
  sessions and does not decide.
