# Travel Checklist Report (Phase 14)

S21 `/tools/checklist`, "Liiska Diyaargarowga Safarka".

## Content

`assets/data/checklist.json` (not part of the religious content manifest):
5 categories, 28 items, each in Somali, English and Arabic.

| Category | Items |
|---|---|
| Travel documents | passport, visa and permits, flight tickets, accommodation, identification, emergency contacts |
| Ihram and clothing | Ihram clothing for men, appropriate clothing for women, footwear, extra clothing, clothing bag |
| Health and personal care | medication, prescriptions, required vaccinations, hygiene, face masks, first aid, fragrance-free products for Ihram |
| Electronic devices | phone, charger, power bank, travel adapter |
| Worship and personal essentials | dua collection, offline guide, water bottle, small bag, cash and card, sun protection |

Each item has a `kind`:

- `practical`: a recommendation.
- `official`: depends on rules that change (passport validity, visa,
  vaccinations, masks). Tagged "Hubi shuruudaha rasmiga ah" and covered by
  a note at the top: verify current official requirements before travel;
  the list is not a set of permanent rules.
- `ihram`: related to Ihram (men's Ihram clothing, women's clothing,
  fragrance-free products). The item states no ruling; it points to the
  guide, and the screen links to the existing Ihram prohibitions (S24p).

A second note says the list is practical advice, not religious
obligations. No visa, vaccination or validity rule is written as fact.

## Features

| Requirement | Implementation |
|---|---|
| Mark / unmark | `CheckboxListTile` per item; done items also show "Diyaar" and strike-through (not colour alone) |
| Add / edit / delete custom items | "Ku dar shay" dialog (text + category); item menu Edit / Delete; delete asks first; empty text cannot be saved; text trimmed to 120 characters |
| Completed and remaining | Progress ring (shared `ProgressRing`), "n of N ready", "k items left" |
| Filter by category | Choice chips (All + 5) |
| Hide completed | Switch, remembered |
| Reset after confirmation | Unchecks everything; custom items are kept |
| Percentage | Computed from catalog + custom items on every build |
| Saved after every change | `ChecklistController` → `checklist.v1` (see LOCAL_STORAGE_REPORT.md) |

## Limits

- Wording of the practical items was written for this phase and has not
  been reviewed by a native editor in each language.
- The checklist is one list for the device, not per guide session.
