// Retain read-only exports and bounded appearance facts; never mutates Figma.
const fs = require('node:fs'), path = require('node:path'), crypto = require('node:crypto');
const root = path.resolve(__dirname, '../..');
const folder = 'design/figma/2026-12-02_settings-map-instances';
const evidence = 'docs/reports/setting/evidence/phase-07/source/map-export-read-only.json';
const source = JSON.parse(fs.readFileSync(path.join(root, evidence), 'utf8'));
fs.mkdirSync(path.join(root, folder, 'artwork'), {recursive: true});
const artworks = source.exports.map(item => {
  const bytes = Buffer.from(item.svg), header = item.svg.match(/<svg\b[^>]*>/)[0];
  const width = Number(header.match(/\bwidth="([\d.]+)"/)[1]);
  const height = Number(header.match(/\bheight="([\d.]+)"/)[1]);
  const file = item.name.toLowerCase() + '.svg';
  fs.writeFileSync(path.join(root, folder, 'artwork', file), bytes);
  return {id: item.name, file, nodeId: item.id, width, height, sha256: crypto.createHash('sha256').update(bytes).digest('hex'), mirrorInRtl: item.name === 'mapBack'};
});
fs.writeFileSync(path.join(root, folder, 'artwork.json'), JSON.stringify({fileKey: 'fIJ70UuEUkL93YMFsNeket', evidence, artworks}, null, 2) + '\n');
const text = (sourceName, size, lineHeight, weight) => ({sourceName, size, lineHeight, weight, trackingPercent: -4});
fs.writeFileSync(path.join(root, folder, 'appearance.json'), JSON.stringify({fileKey: 'fIJ70UuEUkL93YMFsNeket', scope: 'Bounded EN/Dark map chrome227330, read-only; not LATEST', evidence,
  metrics: {mapBarExtent:56,mapSearchExtent:44,mapControlExtent:40,mapControlFrame:42,mapRoundRadius:20,mapInline:16,mapGap:10,mapSearchInline:14,mapFooterGap:14,mapFooterTop:10,mapFooterRadius:28,mapFooterBottom:34,mapCalloutWidth:280,mapCalloutGap:12,mapCalloutTile:36,mapStroke:1,mapPinOverhangInline:12,mapPinOverhangTop:8,mapPinLayoutHeight:59,mapPinLayoutWidth:40,mapCalloutTailGap:12,mapControlsBottom:43,mapControlsStackExtent:135},
  text: {mapTitle:text('English/Baseline/Title-Small',18,24,600),mapBody:text('English/Variant/Body-Medium',14,18,500),mapCalloutTitle:text('English/Baseline/Label-Small',14,18,600),mapDetail:text('English/Variant/Body-Small',12,14,500)},
  colors:{mapControl:{sourceName:'Zinc/900',argb:'ff18181b'},mapSearch:{sourceName:'Zinc/800',argb:'ff27272a'},mapStroke:{sourceName:'Zinc/700',argb:'ff3f3f47'}},
  shadows:{mapCallout:{argb:'ff000000',opacity:0.35,x:0,y:8,blur:24,spread:0}}
},null,2)+'\n');
console.log('Imported10 original map chrome exports; no source map base used.');
