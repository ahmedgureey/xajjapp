const fs = require('fs');
const out = process.argv[2];
const areas = require('./areas.json');
const names = { makkah: ['Makkah', 'مكة المكرمة'], mina: ['Mina', 'منى'], muzdalifah: ['Muzdalifah', 'مزدلفة'], arafat: ['Arafat', 'عرفات'], madinah: ['Madinah', 'المدينة المنورة'] };
function dp(pts, eps) {
  if (pts.length < 3) return pts;
  const [a, b] = [pts[0], pts[pts.length - 1]];
  let idx = 0, max = 0;
  for (let i = 1; i < pts.length - 1; i++) {
    const p = pts[i];
    const dx = b[0] - a[0], dy = b[1] - a[1];
    const len = Math.hypot(dx, dy) || 1e-12;
    const d = Math.abs(dy * p[0] - dx * p[1] + b[0] * a[1] - b[1] * a[0]) / len;
    if (d > max) { max = d; idx = i; }
  }
  if (max <= eps) return [a, b];
  return dp(pts.slice(0, idx + 1), eps).slice(0, -1).concat(dp(pts.slice(idx), eps));
}
const r5 = (x) => Math.round(x * 1e5) / 1e5;
let total = 0;
fs.mkdirSync(out, { recursive: true });
for (const [k, bbox] of Object.entries(areas)) {
  const d = require(`./roads_${k}.json`);
  const feats = [];
  const seen = new Set();
  for (const e of d.elements) {
    if (!e.geometry || seen.has(e.id)) continue;
    seen.add(e.id);
    const t = e.tags || {};
    let kind;
    if (t.amenity === 'place_of_worship') kind = 'mosque';
    else if (t.landuse === 'cemetery' || t.amenity === 'grave_yard') kind = 'cemetery';
    else if (t.leisure === 'park') kind = 'park';
    else if (t.highway) {
      const h = t.highway.replace('_link', '');
      kind = ['motorway', 'trunk', 'primary'].includes(h) ? 'major'
        : ['secondary', 'tertiary'].includes(h) ? 'medium'
        : ['pedestrian', 'footway', 'steps'].includes(h) ? 'path' : 'minor';
    } else continue;
    let pts = e.geometry.map((g) => [g.lon, g.lat]);
    pts = dp(pts, 0.00002).map(([x, y]) => [r5(x), r5(y)]);
    const area = ['mosque', 'cemetery', 'park'].includes(kind);
    const closed = pts.length > 3 && pts[0][0] === pts[pts.length - 1][0] && pts[0][1] === pts[pts.length - 1][1];
    const p = { kind, osm: 'way/' + e.id };
    if (t.name) p.ar = t.name;
    if (t['name:en']) p.en = t['name:en'];
    feats.push({ type: 'Feature', properties: p, geometry: area && closed ? { type: 'Polygon', coordinates: [pts] } : { type: 'LineString', coordinates: pts } });
  }
  const fc = {
    type: 'FeatureCollection',
    area: k, name: { en: names[k][0], ar: names[k][1] },
    bbox: [bbox[1], bbox[0], bbox[3], bbox[2]],
    source: 'OpenStreetMap contributors, ODbL 1.0 (https://www.openstreetmap.org/copyright)',
    osmBase: d.osm3s.timestamp_osm_base,
    features: feats,
  };
  const s = JSON.stringify(fc);
  fs.writeFileSync(`${out}/${k}.geojson`, s);
  total += s.length;
  console.log(k, feats.length, (s.length / 1024).toFixed(0) + ' KB', d.osm3s.timestamp_osm_base);
}
console.log('total', (total / 1024 / 1024).toFixed(2), 'MB');
