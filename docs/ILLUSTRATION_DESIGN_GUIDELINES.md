# Illustration Design Guidelines (Phase 09)

These rules apply to every educational illustration in `assets/images/`.
The visual reference is `docs/design/reference_ui_showcase.png`. Illustrations
have to fit that design. They must not redesign it.

## 1. Content rules

- **Original only.** Draw from simple shapes in `tool/generate_illustrations.dart`.
  Do not use stock images, third-party artwork, AI-model images or photographs of real people.
- **No invented geography or rituals.** Every illustration follows a step that
  already exists in the content files. If you are unsure of a fact, mark it in
  `docs/ILLUSTRATION_VERIFICATION_REPORT.md` instead of guessing.
- **No religious text in images.** No Quran, hadith, dua or talbiyah wording,
  and no calligraphy that could be read as such.
- **No explanatory text in images.** The only text allowed is the digits in
  numbered badges. All labels come from the Flutter UI through the record's `legend`,
  so they are translated and readable by screen readers.
- **Modest and faceless figures.** People have no facial features.
  - Men wear the two-piece ihram (izar and rida). The right shoulder is uncovered only where idtiba' is shown.
  - Women wear a loose dress and head covering, with face and hands open.
- **Scholarly differences are not mistakes.** Only practices that all four
  schools treat as wrong may appear in a red "incorrect" panel. For example,
  the minimum amount of hair to cut differs between schools, so it is not shown as a mistake.

## 2. Diagram conventions

| Element | Rule |
|---|---|
| Kaaba (top view) | Square with a corner at each compass point. East = Black Stone (gold dot), north = Iraqi, west = Shami, south = Yemeni. The Hijr is a curved bulge off the north-west wall. The door is on the north-east wall. Maqam Ibrahim is outside the north-east wall. |
| Tawaf | Always counter-clockwise, starting and ending at the Black Stone line. The route passes **outside** the Hijr. Seven rounds are numbered. |
| Sa'i | Seven **one-way** passages: 1 Safa→Marwah, 2 Marwah→Safa, … 7 ends at Marwah. Never drawn as round trips. Green markers are shown as a band on the route. |
| Jamarat | Order seen from the Mina side: small → middle → Aqabah. On the 10th only Jamrat al-Aqabah is stoned. |
| Miqat map | Schematic bearings from Makkah only; not to scale. |
| Timelines | Numbered badges from left to right in the order of the rituals. |

**Never mirror.** Diagrams show real directions. The frame
(`IllustrationContainer`) and the full-screen viewer force left-to-right, so
Arabic RTL layout does not flip them. The tests check this.

## 3. Correct vs incorrect

- Correct is always the **left** panel: green frame and a green tick shape.
- Incorrect is always the **right** panel: red frame and a red cross shape.
- Meaning never depends on colour alone. Each panel has a shape (tick or cross),
  and the legend repeats "Correct:" / "Incorrect:" in words with an icon.

## 4. Size, colour and theme

- Canvas: 320×180 viewBox (16:9). Keep important parts at least 8 units from the edges.
- Strokes from 1.2 to 2.4 units. Arrowheads are filled triangles, not SVG markers.
- Palette (light): ink `#202B27`, green `#24634F`, green fill `#E6EFEA`,
  gold `#C5A46D`, gold text `#8A6420`, sand `#EFEADF`, stone `#E5DDCC`,
  paper `#F7F5EF`, red `#B0302B`, red fill `#FBECEA`.
- **Dark mode:** do not make separate files. `DarkIllustrationColors`
  (`lib/shared/widgets/illustration_view.dart`) swaps the themed colours above
  when the app draws the SVG. These colours never change: Kaaba black `#111111`,
  white ihram `#FFFFFF`, gold `#C5A46D`, garment and water tones. Any new themed
  colour must be added to both the generator and the colour mapper.
- Files must stay under 24 KB, with no external references (`href`), so the app works offline.

## 5. Metadata (`assets/data/illustrations.json`)

Each record has the following fields:

- `id`
- `category`: diagram, umrah, hajj, men, women or common_mistake. It must match the asset folder.
- `asset`
- `order`
- `stepIds`, `primaryFor`
- `title`, `description` (alt text), `legend` (all in so/en/ar)
- `evidenceIds`, `mistakeIds`
- `source` (kind, createdBy, generator, license, rightsHolder)
- `review`: status, revision, approvals, history. Reviewer names and dates are entered here by the board.

The validator (`dart run tool/validate_content.dart`) checks each record:

- the category and folder match
- the file is svg, webp or png, and no remote URL is used
- step, evidence and mistake references exist
- `primaryFor` is a subset of `stepIds`
- the description exists in every language

## 6. Display

- The step screen shows the step's top illustration above "How to do it".
  If no illustration is visible, it keeps the existing placeholder.
- The step's other illustrations appear as captioned tiles under "Educational illustrations".
- Tapping any illustration opens a full-screen viewer with pinch and double-tap zoom (up to 5×) and the legend.
- Until a record is approved, the frame shows the Draft label and the viewer shows a draft note.
- Production shows only approved records.

## 7. Adding or changing an illustration

1. Edit `tool/generate_illustrations.dart`, then run it.
2. Add or update the record in `tool/build_illustration_metadata.dart`, then run it.
   The tool keeps existing `review` blocks and lists each record whose content
   changed (`CHANGED …`). For each one, raise `review.revision`, add a `history`
   entry and set the status back to `draft` in `illustrations.json`.
3. Run `dart format .`, `flutter analyze`, `flutter test` and the validator.
4. Send the illustration for review (see the verification report). Never set it to approved yourself.
