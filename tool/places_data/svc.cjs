const fs = require('fs');
const d = require('./svc.json');
const areas = require('./areas.json');
const r5 = (x) => Math.round(x * 1e5) / 1e5;
const out = [];
const seen = new Set();
for (const e of d.elements) {
  const t = e.tags || {};
  const c = e.center || e;
  if (c.lat == null) continue;
  const name = (t.name || '') + ' ' + (t['name:en'] || '');
  let type = null;
  if (/وضوء|ablution|wudu/i.test(name)) type = 'wudu';
  else if (/زمزم|zamzam/i.test(name) && (t.amenity === 'drinking_water' || t.amenity === 'water_point' || /filling|تعبئة/i.test(name) || (!t.tourism && !t.amenity && !t.highway && !t.building && !t.shop))) type = 'zamzam';
  else if (t.amenity === 'hospital' || t.healthcare === 'hospital') type = 'hospital';
  else if (['clinic', 'doctors'].includes(t.amenity) || ['centre', 'clinic', 'doctor'].includes(t.healthcare)) type = 'clinic';
  else if (t.amenity === 'pharmacy' || t.healthcare === 'pharmacy') type = 'pharmacy';
  else if (t.amenity === 'toilets') type = 'restroom';
  else if (t.highway === 'bus_stop' || t.amenity === 'bus_station') type = 'bus';
  else if (t.railway === 'station' || t.railway === 'halt' || t.public_transport === 'station') type = 'transport';
  else if (['police', 'fire_station'].includes(t.amenity) || t.emergency === 'ambulance_station') type = 'emergency';
  if (!type) continue;
  if (/zamzam|زمزم/i.test(name) && /hotel|فندق|tower|برج|restaurant|مطعم/i.test(name)) continue;
  const id = `${e.type}/${e.id}`;
  if (seen.has(id)) continue;
  seen.add(id);
  let area = null;
  for (const [k, b] of Object.entries(areas)) if (c.lat >= b[0] && c.lat <= b[2] && c.lon >= b[1] && c.lon <= b[3]) { area = k; break; }
  const rec = { id: `svc_${e.type[0]}${e.id}`, type, city: area === 'madinah' ? 'madinah' : 'makkah', area, lat: r5(c.lat), lng: r5(c.lon), osm: id };
  const nm = {};
  if (t.name) nm.ar = t.name;
  if (t['name:en']) nm.en = t['name:en'];
  if (Object.keys(nm).length) rec.name = nm;
  if (t.access) rec.access = t.access;
  if (t.female === 'yes' || t.male === 'yes') rec.gender = t.female === 'yes' ? 'women' : 'men';
  if (t.wheelchair) rec.wheelchair = t.wheelchair;
  out.push(rec);
}
const counts = {};
for (const r of out) counts[r.type] = (counts[r.type] || 0) + 1;
const doc = {
  schemaVersion: 1, file: 'services',
  note: 'Essential service points imported unchanged from OpenStreetMap. They are not field-verified: lastVerified is the OpenStreetMap data date. Opening hours and access are not claimed.',
  source: 'OpenStreetMap contributors, ODbL 1.0 (https://www.openstreetmap.org/copyright)',
  lastVerified: d.osm3s.timestamp_osm_base.slice(0, 10),
  verification: 'osm_import_unverified',
  records: out,
};
fs.writeFileSync(process.argv[2], JSON.stringify(doc, null, 1));
console.log(out.length, counts);
