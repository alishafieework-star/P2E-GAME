// Original read-only source artwork plus bounded source-derived geometry.
const fs = require('node:fs'), path = require('node:path'), crypto = require('node:crypto');
const root = path.resolve(__dirname, '../..');
const folder = 'design/figma/2026-12-02_settings-map-projection-instances';
const bytes = fs.readFileSync(path.join(root, folder, 'artwork/mapme.svg'));
const header = bytes.toString('utf8').match(/<svg\b[^>]*>/)?.[0];
if (!header || !/\bwidth="48"/.test(header) || !/\bheight="48"/.test(header)) throw Error('Unexpected Me source bounds');
const evidence = 'docs/reports/setting/evidence/phase-07/source/map-projection-facts.json';
fs.writeFileSync(path.join(root, folder, 'source-comparison.json'), JSON.stringify({
  fileKey:'fIJ70UuEUkL93YMFsNeket', evidence,
  artworks:[{id:'mapMe',file:'mapme.svg',nodeId:'23168:227340',width:48,height:48,
    sha256:crypto.createHash('sha256').update(bytes).digest('hex'),mirrorInRtl:false}],
}, null, 2)+'\n');
const appearancePath = path.join(root, 'design/figma/2026-12-02_settings-map-instances/appearance.json');
const appearance = JSON.parse(fs.readFileSync(appearancePath,'utf8'));
appearance.metrics.mapPinGroundExtent = 5;
// Source body110..608 has center359; source Pin Disc center337+20=357.
appearance.metrics.mapPinDiscCenterOffset = 2;
fs.writeFileSync(appearancePath, JSON.stringify(appearance,null,2)+'\n');
fs.writeFileSync(path.join(root,evidence), JSON.stringify({
  date:'2026-12-02',fileKey:'fIJ70UuEUkL93YMFsNeket',access:'read-only',
  nodes:['23168:227330','23168:227340','23168:227341','23168:227368'],
  me:{sourceNode:'23168:227340',width:48,height:48,coordinate:'latest explicit OS fix only; never the wireframe sample position'},
  pick:{canvas:[402,874],topBarBottom:110,footerTop:608,discTop:337,discExtent:40,groundExtent:5,discCenterOffset:2},
  preview:{height:140,pinTop:15,pinLayoutHeight:59,groundCenterY:71.5},
  scope:'Bounded source geometry and original Me SVG only; no LATEST replacement, map-base artwork, provider or Figma mutation',
},null,2)+'\n');
console.log('Retained current child Me SVG for comparison; canonical existing Me reused. Added bounded Pin anchor geometry.');
