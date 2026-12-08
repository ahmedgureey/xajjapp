# Hagaha Xajka iyo Cumrada — Content Verification Guidelines

| | |
|---|---|
| Document | CONTENT_VERIFICATION_GUIDELINES.md |
| Phase | 06 |
| Audience | Review board, content editors, developers |

**Automated validation is not scholarly verification.** `tool/validate_content.dart` checks that the files are well-formed and consistent. It cannot tell whether a verse is quoted correctly, whether a hadith is authentic, or whether a ruling is right. Only qualified reviewers can verify content.

## 1. Rules that never change

1. Never fabricate a verse, hadith, reference or ruling.
2. Never type Quran or hadith wording by hand. Import it from the chosen edition (RELIGIOUS_SOURCES.md) with a script, and check it against the printed or official source.
3. Never use AI output as religious content. AI may help with tooling only, never with wording, translation, grading or rulings.
4. Never mark content approved without the real reviewers' signatures. Nobody, including developers, may approve on a reviewer's behalf.
5. If a source cannot be verified, the content stays unpublished (`draft` or `pending_review`).
6. A disputed ruling is never presented as agreed. All recognised positions are recorded with their schools, evidence and the works that document them.

## 2. Roles

| Role | Who | Does | Does not |
|---|---|---|---|
| Content editor | Project team member | Imports texts from approved sources, fills fields, raises the revision, records history, enters reviewers' decisions in the JSON | Approve content, choose evidence or rulings alone |
| Sharia reviewer (`sharia`) | Qualified scholar registered by the board | Checks the Arabic against the source, the reference, the grading, the ruling and the scholarly positions; approves or rejects | Edit the files |
| Language reviewer (`language`) | Fluent translator registered for specific languages | Checks that a translation conveys the meaning faithfully, in clear Somali or English | Approve the religious substance |

Reviewers are registered in `religious_sources.json` → `reviewers` with `id`, `name`, `roles`, `locales`, `qualifications` and `active`. No contact details are stored. A reviewer who leaves is set to `active: false`, never deleted, so the history stays readable. Their approvals stop counting, so the affected content must be reviewed again.

## 3. Quorum (decision D-06, pending confirmation)

- **Record** (evidence, step, ruling, dua, mistake, circumstance, explanation, source): 2 different active sharia reviewers approve the current revision.
- **Translation**: 1 active language reviewer approves it, for that language.
- A reviewer may not approve content they imported or edited.

## 4. Workflow

```
draft ──► pending_review ──► verified ──► approved
   ▲            │               │
   └────────────┴───────────────┴──► rejected
           (any edit: revision + 1, back to draft or pending_review)
```

1. **Import** (editor). Import the text from the edition named in the source registry. Fill every field. Set `status: draft`, `revision: 1`, and add a history entry.
2. **Self-check** (editor). Run `dart run tool/validate_content.dart` and fix every error.
3. **Submit** (editor). Set `status: pending_review`. Send the reviewers a review sheet: an export of the record with its Arabic text, reference, grading and translations. Reviewers never need to read JSON. (The export tool is not built yet. Until it is, the editor prepares the sheet by hand from the record.)
4. **Sharia review.** Each reviewer checks the items in §5 and signs or rejects with reasons.
5. **Record the decision** (editor). Add one approval per signature: `{reviewerId, role, revision, date}`. After the first sharia signature, the status may be `verified`. After the quorum, it is `approved`.
6. **Translations.** Each translation goes through the same steps with a language reviewer. Its approval includes `locales`.
7. **Validate.** Run the validator in both channels. Production must have no errors before a release.

**Any change after approval** (text, reference, grading, ruling, translation) means: raise `revision`, add a history entry, set the status back to `pending_review`. The old approvals stay in the file as a record but no longer count. Production hides the record until it is approved again.

## 5. Reviewer checklist

**Quran record**
- The Arabic text matches the chosen mushaf letter for letter, including diacritics.
- The surah and verse numbers are correct for the numbering scheme.
- If only part of a verse is quoted (`isExcerpt`), the part does not change the meaning.

**Hadith record**
- The text matches the chosen edition, and the number matches the stated numbering scheme.
- The narrator is correct.
- The grading is stated and attributed: for the Sunan collections, the grading scholar and their work are named.
- The narration is *sahih* or *hasan* if it is used as evidence.

**Ruling and scholarly difference**
- The classification (rukn, wajib, sunnah, mubah, makruh, haram) is right for each school listed.
- Every recognised position is present, and each cites the work that documents it.
- Positions of the categories rukn, wajib and haram cite evidence.
- The position is not presented as agreed when it is disputed.

**Translation**
- It conveys the meaning without additions. Explanatory words are clearly marked or moved to the explanation.
- Names and terms follow the Somali term list.
- It is a translation of the meaning, and it is labelled as such in the app.

## 6. What the app does with the review data

| Channel | Shows |
|---|---|
| `dev` | Everything except `rejected`, with the label "DRAFT — NOT REVIEWED" on anything not fully approved |
| `prod` | Only records with status `approved`, the quorum for the current revision, and no validation error. Translations need their own language approval. Otherwise the Somali translation is shown with a notice, or "translation not approved yet". |

Release builds use `prod` by default (`AppConfig.contentChannel`).
