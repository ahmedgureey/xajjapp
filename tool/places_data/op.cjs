// usage: node op.cjs query.overpass out.json
const fs = require('fs');
const [q, out] = process.argv.slice(2);
(async () => {
  for (const url of ["https://overpass.private.coffee/api/interpreter", "https://maps.mail.ru/osm/tools/overpass/api/interpreter", 'https://overpass-api.de/api/interpreter', 'https://overpass.kumi.systems/api/interpreter']) {
    try {
      const r = await fetch(url, { method: 'POST', headers: { 'User-Agent': 'offline-guide-data-script', 'Content-Type': 'application/x-www-form-urlencoded' }, body: 'data=' + encodeURIComponent(fs.readFileSync(q, 'utf8')) });
      const t = await r.text();
      JSON.parse(t);
      fs.writeFileSync(out, t);
      console.log('ok', url, t.length);
      return;
    } catch (e) { console.log('fail', url, e.message.slice(0, 100)); }
  }
  process.exit(1);
})();
