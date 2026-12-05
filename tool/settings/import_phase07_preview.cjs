const fs = require('node:fs'), path = require('node:path'), crypto = require('node:crypto');
const root = path.resolve(__dirname, '../..');
const folder = 'design/figma/2026-12-02_settings-preview-instances';
const evidence = 'docs/reports/setting/evidence/phase-07/source/preview-original-exports.json';
const source = JSON.parse(fs.readFileSync(path.join(root, evidence), 'utf8'));
const ids = { '23168:227368': 'mapPreviewPin', '23168:227370': 'mapPreviewEdit' };
fs.mkdirSync(path.join(root, folder, 'artwork'), { recursive: true });
const artworks = source.exports.map(item => {
  const id = ids[item.id];
  if (!id) throw new Error('Unexpected preview artwork');
  const bytes = Buffer.from(item.svg), header = item.svg.match(/<svg\b[^>]*>/)[0], file = id.toLowerCase() + '.svg';
  fs.writeFileSync(path.join(root, folder, 'artwork', file), bytes);
  return { id, file, nodeId: item.id, width: Number(header.match(/width="([\d.]+)"/)[1]), height: Number(header.match(/height="([\d.]+)"/)[1]), sha256: crypto.createHash('sha256').update(bytes).digest('hex'), mirrorInRtl: false };
});
fs.writeFileSync(path.join(root, folder, 'artwork.json'), JSON.stringify({ fileKey: source.fileKey, evidence, artworks }, null, 2) + '\n');
console.log('Retained2 exact preview exports; no map base image.');
