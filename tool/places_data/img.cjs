const fs = require('fs');
const UA = { 'User-Agent': 'offline-guide-data-script/1.0 (development research)' };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const wd = require('./wd.json');
const files = {};
for (const [k, v] of Object.entries(wd)) if (v.image) files[k] = v.image;
Object.assign(files, {
  masjid_al_haram: "Masjid al-Haram 2022.jpg",
  jabal_al_rahmah: "Mount Arafat(Jabal ar-Raḥmah).jpg",
  muzdalifah: "Mabit in Muzdalifah.JPG",
  masjid_aisha: 'Masjid Aisha (1).jpg',
  masjid_al_jinn: 'Mosque of the Jinn, Mecca, Saudi Arabia (1).jpg',
  hudaybiyyah: 'Masjid al-Hudaibiyah 06.jpg',
  mashar_haram: 'المشعر الحرام.jpg',
});
fs.mkdirSync('img', { recursive: true });
const strip = (s) => (s || '').replace(/<[^>]+>/g, '').replace(/\s+/g, ' ').trim();
(async () => {
  const meta = fs.existsSync('imgmeta.json') ? require('./imgmeta.json') : {};
  for (const [k, f] of Object.entries(files)) {
    if (meta[k]?.ok) continue;
    const url = `https://commons.wikimedia.org/w/api.php?format=json&action=query&prop=imageinfo&iiprop=url|extmetadata|size|mime&iiurlwidth=900&titles=${encodeURIComponent('File:' + f)}`;
    let j;
    try { j = JSON.parse(await (await fetch(url, { headers: UA })).text()); } catch { console.log(k, 'RATE'); await sleep(20000); continue; }
    const p = Object.values(j.query.pages)[0];
    const ii = p.imageinfo?.[0];
    if (!ii) { console.log(k, 'missing', f); continue; }
    const m = ii.extmetadata || {};
    const rec = {
      file: f, page: ii.descriptionurl, original: ii.url, thumb: ii.thumburl,
      license: strip(m.LicenseShortName?.value), licenseUrl: m.LicenseUrl?.value || null,
      artist: strip(m.Artist?.value), credit: strip(m.Credit?.value).slice(0, 200),
      attributionRequired: m.AttributionRequired?.value, date: strip(m.DateTimeOriginal?.value).slice(0, 40),
      description: strip(m.ImageDescription?.value).slice(0, 300),
    };
    await sleep(3000);
    const img = await fetch(ii.thumburl, { headers: UA });
    if (!img.ok) { console.log(k, 'dl fail', img.status); await sleep(20000); continue; }
    const buf = Buffer.from(await img.arrayBuffer());
    const ext = ii.thumburl.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    fs.writeFileSync(`img/${k}.${ext}`, buf);
    rec.ok = true; rec.bytes = buf.length; rec.localFile = `${k}.${ext}`;
    meta[k] = rec;
    fs.writeFileSync('imgmeta.json', JSON.stringify(meta, null, 1));
    console.log(k, '|', rec.license, '|', rec.artist.slice(0, 50), '|', buf.length);
    await sleep(4000);
  }
})();
