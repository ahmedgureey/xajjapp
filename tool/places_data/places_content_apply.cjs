// Writes the draft summary + sections into assets/data/places.json and
// drops the old text fields (classification, history, significance,
// guidance, references, accessibility). Every record stays a draft.
// Run from the project root: node tool/places_data/places_content_apply.cjs
const fs = require('fs');

const FILE = 'assets/data/places.json';
const content = {
  ...require('./places_content_makkah.cjs'),
  ...require('./places_content_madinah.cjs'),
};
const DROP = ['classification', 'history', 'significance', 'guidance', 'references', 'accessibility', 'noSpecialWorship'];
const today = new Date().toISOString().slice(0, 10);

const data = JSON.parse(fs.readFileSync(FILE, 'utf8'));
const missing = [];
for (const rec of data.records) {
  const c = content[rec.id];
  if (!c) { missing.push(rec.id); continue; }
  for (const k of DROP) delete rec[k];
  rec.summary = c.summary;
  rec.sections = c.sections;
  const rev = rec.review;
  if (!rev.history.some((h) => h.change.startsWith('Rewritten as summary + sections'))) {
    rev.revision += 1;
    rev.status = 'draft';
    rev.approvals = [];
    rev.history.push({
      revision: rev.revision,
      date: today,
      by: 'editor:dev-setup',
      change: 'Rewritten as summary + sections (original wording; Quran and hadith as references only). Needs sharia review of every statement, verification of each hadith number in the chosen edition, and Somali/Arabic language review.',
    });
  }
}
if (missing.length) throw new Error('No content for: ' + missing.join(', '));
const extra = Object.keys(content).filter((id) => !data.records.some((r) => r.id === id));
if (extra.length) throw new Error('Content for unknown ids: ' + extra.join(', '));

// Every localized value must have so, en and ar.
for (const rec of data.records) {
  const all = [rec.summary, ...rec.sections.flatMap((s) => [s.title, ...s.paragraphs, ...s.bullets])];
  for (const t of all) {
    for (const l of ['so', 'en', 'ar']) if (!t[l]) throw new Error(`${rec.id}: missing ${l}`);
  }
}
data.note = 'Places to Visit. Coordinates come from OpenStreetMap (ODbL) and were cross-checked with Wikidata where an item exists. Photos are Wikimedia Commons files under the licence shown per place. Summary and sections are drafts for scholarly review; Quran and hadith appear as references only (no wording). Unapproved text is hidden in production builds.';
fs.writeFileSync(FILE, JSON.stringify(data, null, 2) + '\n');
console.log('updated', data.records.length, 'places');
