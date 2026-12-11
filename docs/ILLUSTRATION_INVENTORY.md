# Illustration Inventory (Phase 09)

Status: **all 63 illustrations are drafts** (`review.status: draft`, no approvals).
They show in the development build with a "Draft" label. The production
channel hides them, so production users still see the placeholder frame.

- Metadata: `assets/data/illustrations.json` (63 records, schemaVersion 1). The 41 guide
  pictures are built by `dart run tool/build_illustration_metadata.dart`; rebuilding keeps each
  record's existing `review` block and keeps the 22 topic pictures (category `topics`) as they are.
- Assets: `assets/images/{diagrams,umrah,hajj,men,women,common_mistakes,topics}/*.svg`
- Generator: `tool/generate_illustrations.dart` (run `dart run tool/generate_illustrations.dart`)
- Format: SVG, 320×180 viewBox (16:9), each under 24 KB, no text except numbers in badges, no links
- Source: original vector artwork drawn from simple shapes for this project.
  No stock, third-party or AI-model images were used.

## Counts

| Category | Folder | Count |
|---|---|---|
| Diagrams | `diagrams/` | 6 |
| Umrah | `umrah/` | 12 |
| Hajj | `hajj/` | 11 |
| Men | `men/` | 3 |
| Women | `women/` | 2 |
| Correct vs incorrect | `common_mistakes/` | 7 |
| Topic pages | `topics/` | 22 |
| **Total** | | **63** |

Coverage: each of the 61 Umrah and Hajj steps has exactly one illustration at
the top (`primaryFor`). The step's other illustrations show below it as tiles.
The tests check this.

Topic pictures (added 2026-12-11, owner's request): every guidance topic page
(ihram prohibitions, fidya, men, women, special circumstances: 30 pages) links at
least one picture in `illustrationIds`, so no topic shows the empty placeholder.
They are pictograms (objects, "not allowed" crosses, correct / incorrect panels,
numbered badges) with no text. They are not tied to guide steps (`stepIds` empty).

## Requested items: covered, shared or missing

| Requested in brief | Covered by |
|---|---|
| Preparation | ill_umrah_preparation, ill_hajj_preparation |
| Miqat | ill_miqat_crossing, ill_miqat_map |
| Ihram (men / women) | ill_ihram_men, ill_ihram_women, ill_cm_ihram_men |
| Ihram per Hajj type | ill_ihram_tamattu, ill_ihram_qiran, ill_ihram_ifrad (timelines; hady shown for Tamattu' and Qiran, not for Ifrad) |
| Talbiyah | ill_talbiyah |
| Entering the Masjid / arrival in Makkah | ill_entering_masjid, ill_makkah_stay |
| Tawaf start, direction, route, count | ill_tawaf_start, ill_tawaf_direction, ill_tawaf_top_view, ill_cm_tawaf_direction, ill_cm_tawaf_route, ill_cm_tawaf_count |
| Black Stone and Yemeni Corner | ill_black_stone_yemeni |
| Idtiba' and ramal | ill_idtiba_ramal (men only) |
| Prayer after tawaf | ill_prayer_after_tawaf |
| Zamzam | ill_zamzam |
| Safa / Marwah, sa'i counting, green markers | ill_safa_marwah, ill_sai_passages, ill_green_markers, ill_cm_sai_count |
| Mina, Arafah, Muzdalifah | ill_mina, ill_arafah, ill_muzdalifah, ill_hajj_journey |
| Pebbles, Jamarat | ill_pebbles, ill_jamarat_day10, ill_jamarat_tashreeq, ill_cm_jamarat |
| Hady | ill_hady |
| Hair (men / women) | ill_hair_men, ill_hair_women, ill_cm_hair_women |
| Tawaf al-Ifadah | uses ill_tawaf_top_view (same ritual) |
| Tashreeq | ill_jamarat_tashreeq |
| Farewell tawaf | ill_farewell_tawaf |
| Umrah completion | ill_umrah_complete |

Not produced in this phase:

- Photographs or professionally illustrated artwork. Everything here is a schematic vector diagram.
- A separate Hajj "arrival in Makkah" scene. The Hajj steps reuse ill_entering_masjid and ill_makkah_stay.
- Separate Tawaf al-Ifadah artwork. Its route is the same as any tawaf, so the tawaf diagram is reused.
- Audio for talbiyah (out of scope for illustrations).

## Full list

### diagram (6)

| ID | Asset | Title (en) | Top of steps | Also on steps | Evidence | Mistakes |
|---|---|---|---|---|---|---|
| ill_tawaf_top_view | `diagrams/tawaf_top_view.svg` | Tawaf diagram | umrah_tawaf, tamattu_umrah_tawaf, qiran_qudum, ifrad_qudum, tamattu_ifadah, qiran_ifadah, ifrad_ifadah | tamattu_farewell, qiran_farewell, ifrad_farewell | q:22:29 | – |
| ill_sai_passages | `diagrams/sai_passages.svg` | The seven passages of sa'i | umrah_sai, tamattu_umrah_sai, qiran_sai_early, ifrad_sai_early, tamattu_sai_hajj, qiran_sai_late, ifrad_sai_late | – | q:2:158, h:muslim:1218 | mis_umrah_sai_count |
| ill_jamarat_day10 | `diagrams/jamarat_day10.svg` | Stoning on the 10th | tamattu_aqabah, qiran_aqabah, ifrad_aqabah | – | h:muslim:1218 | – |
| ill_jamarat_tashreeq | `diagrams/jamarat_tashreeq.svg` | Stoning on the days of Tashreeq | tamattu_mina11, qiran_mina11, ifrad_mina11, tamattu_day12, qiran_day12, ifrad_day12, tamattu_day13, qiran_day13, ifrad_day13 | – | q:2:203 | – |
| ill_hajj_journey | `diagrams/hajj_journey.svg` | The Hajj journey | – | tamattu_prep, qiran_prep, ifrad_prep, tamattu_arafah, qiran_arafah, ifrad_arafah | q:2:198 | – |
| ill_miqat_map | `diagrams/miqat_map.svg` | The five miqats | – | umrah_miqat, tamattu_ihram_umrah, qiran_ihram, ifrad_ihram | h:bukhari:1526 | – |

### umrah (12)

| ID | Asset | Title (en) | Top of steps | Also on steps | Evidence | Mistakes |
|---|---|---|---|---|---|---|
| ill_umrah_preparation | `umrah/preparation.svg` | Preparing for Umrah | umrah_prep | – | h:tirmidhi:830, h:bukhari:1539 | – |
| ill_miqat_crossing | `umrah/miqat_crossing.svg` | Reaching the miqat | umrah_miqat | tamattu_ihram_umrah, qiran_ihram, ifrad_ihram | h:bukhari:1526 | mis_umrah_plane_miqat |
| ill_talbiyah | `umrah/talbiyah.svg` | Talbiyah | umrah_talbiyah | – | h:bukhari:1549, h:abu_dawud:1814 | – |
| ill_entering_masjid | `umrah/entering_masjid.svg` | Entering the mosque | umrah_arrival | qiran_qudum, ifrad_qudum | h:abu_dawud:465 | – |
| ill_tawaf_start | `umrah/tawaf_start.svg` | Starting tawaf | – | umrah_tawaf, tamattu_umrah_tawaf, qiran_qudum, ifrad_qudum | h:bukhari:1597, h:bukhari:1613 | – |
| ill_tawaf_direction | `umrah/tawaf_direction.svg` | Direction of tawaf | – | umrah_tawaf, tamattu_umrah_tawaf, qiran_qudum, ifrad_qudum, tamattu_ifadah, qiran_ifadah, ifrad_ifadah | q:22:29 | – |
| ill_black_stone_yemeni | `umrah/black_stone_yemeni_corner.svg` | Black Stone and Yemeni Corner | – | umrah_tawaf, tamattu_umrah_tawaf, qiran_qudum, ifrad_qudum, tamattu_ifadah, qiran_ifadah, ifrad_ifadah | h:bukhari:1597, h:bukhari:1609, h:bukhari:1613 | mis_umrah_crowd_stone |
| ill_prayer_after_tawaf | `umrah/prayer_after_tawaf.svg` | Prayer after tawaf | – | umrah_tawaf, tamattu_umrah_tawaf, qiran_qudum, ifrad_qudum, tamattu_ifadah, qiran_ifadah, ifrad_ifadah | q:2:125 | – |
| ill_zamzam | `umrah/drinking_zamzam.svg` | Drinking Zamzam | – | umrah_tawaf, tamattu_umrah_tawaf, qiran_qudum, ifrad_qudum | h:muslim:1218 | – |
| ill_safa_marwah | `umrah/safa_marwah.svg` | Safa and Marwah | – | umrah_sai, tamattu_umrah_sai, qiran_sai_early, ifrad_sai_early, tamattu_sai_hajj, qiran_sai_late, ifrad_sai_late | q:2:158, h:muslim:1218 | – |
| ill_green_markers | `umrah/green_markers.svg` | The green markers | – | umrah_sai, tamattu_umrah_sai, qiran_sai_early, ifrad_sai_early, tamattu_sai_hajj, qiran_sai_late, ifrad_sai_late | h:muslim:1218 | mis_umrah_women_run |
| ill_umrah_complete | `umrah/umrah_complete.svg` | Umrah complete | – | umrah_hair | – | – |

### men (3)

| ID | Asset | Title (en) | Top of steps | Also on steps | Evidence | Mistakes |
|---|---|---|---|---|---|---|
| ill_ihram_men | `men/ihram_men.svg` | Ihram for men | umrah_ihram | tamattu_ihram_umrah, qiran_ihram, ifrad_ihram, tamattu_ihram_hajj | h:bukhari:1542 | – |
| ill_idtiba_ramal | `men/idtiba_ramal.svg` | Idtiba' and ramal | – | umrah_tawaf, tamattu_umrah_tawaf, qiran_qudum, ifrad_qudum | h:abu_dawud:1883, h:bukhari:1603 | mis_umrah_idtiba_always |
| ill_hair_men | `men/hair_men.svg` | Hair: men | umrah_hair, tamattu_umrah_hair, tamattu_hair10, qiran_hair10, ifrad_hair10 | – | q:48:27, h:bukhari:1727 | – |

### women (2)

| ID | Asset | Title (en) | Top of steps | Also on steps | Evidence | Mistakes |
|---|---|---|---|---|---|---|
| ill_ihram_women | `women/ihram_women.svg` | Ihram for women | – | umrah_ihram, tamattu_ihram_umrah, qiran_ihram, ifrad_ihram, tamattu_ihram_hajj | – | mis_umrah_women_clothing |
| ill_hair_women | `women/hair_women.svg` | Hair: women | – | umrah_hair, tamattu_umrah_hair, tamattu_hair10, qiran_hair10, ifrad_hair10 | h:abu_dawud:1985 | – |

### hajj (11)

| ID | Asset | Title (en) | Top of steps | Also on steps | Evidence | Mistakes |
|---|---|---|---|---|---|---|
| ill_hajj_preparation | `hajj/preparation.svg` | Preparing for Hajj | tamattu_prep, qiran_prep, ifrad_prep | – | – | – |
| ill_ihram_tamattu | `hajj/ihram_tamattu.svg` | Ihram in Tamattu' | tamattu_ihram_umrah, tamattu_ihram_hajj | – | q:2:196 | – |
| ill_ihram_qiran | `hajj/ihram_qiran.svg` | Ihram in Qiran | qiran_ihram, qiran_remain_ihram | – | q:2:196 | – |
| ill_ihram_ifrad | `hajj/ihram_ifrad.svg` | Ihram in Ifrad | ifrad_ihram, ifrad_remain_ihram | – | – | – |
| ill_makkah_stay | `hajj/makkah_stay.svg` | Staying in Makkah | tamattu_makkah_stay | – | – | – |
| ill_mina | `hajj/mina.svg` | Mina | tamattu_mina8, qiran_mina8, ifrad_mina8 | – | – | – |
| ill_arafah | `hajj/arafah.svg` | Arafah | tamattu_arafah, qiran_arafah, ifrad_arafah | – | q:2:198 | – |
| ill_muzdalifah | `hajj/muzdalifah.svg` | Muzdalifah | tamattu_muzdalifah, qiran_muzdalifah, ifrad_muzdalifah | – | q:2:198 | – |
| ill_pebbles | `hajj/pebbles.svg` | Pebbles | – | tamattu_muzdalifah, qiran_muzdalifah, ifrad_muzdalifah, tamattu_aqabah, qiran_aqabah, ifrad_aqabah, tamattu_mina11, qiran_mina11, ifrad_mina11, tamattu_day12, qiran_day12, ifrad_day12, tamattu_day13, qiran_day13, ifrad_day13 | – | – |
| ill_hady | `hajj/hady.svg` | Hady | tamattu_hady, qiran_hady, ifrad_sacrifice | – | q:2:196, q:22:28 | – |
| ill_farewell_tawaf | `hajj/farewell_tawaf.svg` | Farewell tawaf | tamattu_farewell, qiran_farewell, ifrad_farewell | – | – | – |

### common_mistake (7)

| ID | Asset | Title (en) | Top of steps | Also on steps | Evidence | Mistakes |
|---|---|---|---|---|---|---|
| ill_cm_ihram_men | `common_mistakes/ihram_men_clothing.svg` | Ihram clothing for men: correct and incorrect | – | umrah_ihram, tamattu_ihram_umrah, qiran_ihram, ifrad_ihram, tamattu_ihram_hajj | h:bukhari:1542 | – |
| ill_cm_tawaf_direction | `common_mistakes/tawaf_direction.svg` | Tawaf direction: correct and incorrect | – | umrah_tawaf, tamattu_umrah_tawaf, qiran_qudum, ifrad_qudum, tamattu_ifadah, qiran_ifadah, ifrad_ifadah | q:22:29 | – |
| ill_cm_tawaf_route | `common_mistakes/tawaf_route_hijr.svg` | The Hijr: correct and incorrect | – | umrah_tawaf, tamattu_umrah_tawaf, qiran_qudum, ifrad_qudum, tamattu_ifadah, qiran_ifadah, ifrad_ifadah | q:22:29 | – |
| ill_cm_tawaf_count | `common_mistakes/tawaf_count.svg` | Counting tawaf: correct and incorrect | – | umrah_tawaf, tamattu_umrah_tawaf, qiran_qudum, ifrad_qudum, tamattu_ifadah, qiran_ifadah, ifrad_ifadah | – | mis_umrah_tawaf_count |
| ill_cm_sai_count | `common_mistakes/sai_count.svg` | Counting sa'i: correct and incorrect | – | umrah_sai, tamattu_umrah_sai, qiran_sai_early, ifrad_sai_early, tamattu_sai_hajj, qiran_sai_late, ifrad_sai_late | q:2:158 | mis_umrah_sai_count |
| ill_cm_jamarat | `common_mistakes/jamarat_throws.svg` | Stoning: correct and incorrect | – | tamattu_aqabah, qiran_aqabah, ifrad_aqabah, tamattu_mina11, qiran_mina11, ifrad_mina11, tamattu_day12, qiran_day12, ifrad_day12, tamattu_day13, qiran_day13, ifrad_day13 | – | – |
| ill_cm_hair_women | `common_mistakes/hair_women.svg` | Hair for women: correct and incorrect | – | umrah_hair, tamattu_umrah_hair, tamattu_hair10, qiran_hair10, ifrad_hair10 | h:abu_dawud:1985 | – |
