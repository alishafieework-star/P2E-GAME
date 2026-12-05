const fs = require('node:fs'), path = require('node:path'), crypto = require('node:crypto');
const root = path.resolve(__dirname, '../..');
const folder = 'design/figma/2026-12-02_settings-marker-raster';
const evidence = 'docs/reports/setting/evidence/phase-07/source/marker-png-exports.json';
const source = JSON.parse(fs.readFileSync(path.join(root, evidence), 'utf8'));
const originals = [
  'design/figma/2026-12-02_settings-map-instances/artwork.json',
  'design/figma/2026-12-02_settings-preview-instances/artwork.json',
].flatMap(p => JSON.parse(fs.readFileSync(path.join(root, p), 'utf8')).artworks);
const assets = ['mapPin', 'mapPreviewPin'].map(artwork => {
  const svg = originals.find(a => a.id === artwork);
  const variants = [1, 3].map(scale => {
    const exported = source.exports.find(x => x.id === svg.nodeId && x.scale === scale);
    if (!exported || !/^[A-Za-z0-9+/]+={0,2}$/.test(exported.base64)) throw new Error('Missing source raster');
    const bytes = Buffer.from(exported.base64, 'base64');
    if (bytes.length !== exported.byteLength || bytes.subarray(0, 8).toString('hex') !== '89504e470d0a1a0a') throw new Error('Invalid source PNG');
    const width = bytes.readUInt32BE(16), height = bytes.readUInt32BE(20);
    if (width !== svg.width * scale || height !== svg.height * scale || bytes[25] !== 6) throw new Error('Unexpected PNG geometry/alpha');
    const file = (scale === 1 ? '' : scale.toFixed(1) + 'x/') + artwork.toLowerCase() + '.png';
    const target = path.join(root, folder, 'artwork', file);
    fs.mkdirSync(path.dirname(target), { recursive: true }); fs.writeFileSync(target, bytes);
    return { scale, file, width, height, sha256: crypto.createHash('sha256').update(bytes).digest('hex') };
  });
  return { artwork, sourceNode: svg.nodeId, svgSha256: svg.sha256, logicalWidth: svg.width, logicalHeight: svg.height, variants };
});
fs.writeFileSync(path.join(root, folder, 'rendering.json'), JSON.stringify({ decision: 'D-283', fileKey: source.fileKey, evidence, assets }, null, 2) + '\n');
console.log('Retained4 unmodified source PNG exports, two markers at1x/3x; SVG originals remain canonical.');
