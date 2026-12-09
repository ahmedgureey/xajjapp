const fs = require('fs');
const UA = { 'User-Agent': 'offline-guide-data-script/1.0 (development research)' };
const ids = { masjid_al_haram: 'Q428858', kaaba: 'Q29466', jabal_al_nour: 'Q1033157', ghar_hira: 'Q850602', jabal_thawr: 'Q4116104', ghar_thawr: 'Q6025084', jannat_al_mualla: 'Q42004', mina: 'Q753276', arafat: 'Q16912386', jabal_al_rahmah: 'Q216894', muzdalifah: 'Q1788735', jamarat: 'Q1261987', masjid_aisha: 'Q138050147', masjid_al_khayf: 'Q12242727', masjid_namirah: 'Q12242853', masjid_nabawi: 'Q486080', rawdah: 'Q12187922', masjid_quba: 'Q276569', masjid_qiblatayn: 'Q2334553', jannat_al_baqi: 'Q154204', jabal_uhud: 'Q1436040', seven_mosques: 'Q12192912', masjid_ghamamah: 'Q12242769', dhul_hulayfah: 'Q6783320' };
(async () => {
  const r = await fetch(`https://www.wikidata.org/w/api.php?action=wbgetentities&ids=${Object.values(ids).join('|')}&props=labels|claims|sitelinks&languages=en|ar&format=json`, { headers: UA });
  const j = await r.json();
  const res = {};
  for (const [k, q] of Object.entries(ids)) {
    const e = j.entities[q];
    const p18 = e.claims?.P18?.[0]?.mainsnak?.datavalue?.value;
    const p625 = e.claims?.P625?.[0]?.mainsnak?.datavalue?.value;
    const p373 = e.claims?.P373?.[0]?.mainsnak?.datavalue?.value;
    res[k] = { q, en: e.labels?.en?.value, ar: e.labels?.ar?.value, image: p18, commonsCat: p373, lat: p625?.latitude, lng: p625?.longitude, enwiki: e.sitelinks?.enwiki?.title };
    console.log(k, q, '|', res[k].en, '|', res[k].ar, '|', p18 || '-', '|', p373 || '-', '|', p625 ? p625.latitude.toFixed(4) + ',' + p625.longitude.toFixed(4) : '-');
  }
  fs.writeFileSync('wd.json', JSON.stringify(res, null, 1));
})();
