const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const {execFileSync} = require('node:child_process');
const root = path.resolve(__dirname,'../..');
const folders = [
  'design/figma/2026-11-30_settings-account-instances',
  'design/figma/2026-12-01_settings-profile-instances',
  'design/figma/2026-12-01_settings-hub-instances',
  'design/figma/2026-12-01_settings-password-instances',
  'design/figma/2026-12-02_settings-security-instances',
  'design/figma/2026-12-02_settings-preferences-instances',
  'design/figma/2026-12-02_settings-privacy-instances',
  'design/figma/2026-12-02_settings-address-instances',
  'design/figma/2026-12-02_settings-legal-instances',
  'design/figma/2026-12-02_settings-linked-instances',
  'design/figma/2026-12-02_settings-map-instances',
  'design/figma/2026-12-02_settings-delivery-instances',
  'design/figma/2026-12-02_settings-preview-instances',
  'design/figma/2026-12-04_settings-storage-screens',
  'design/figma/2026-12-04_settings-deletion-instances',
  'design/figma/2026-12-05_settings-kyc-instances',
  'design/figma/2026-12-05_settings-kyc-capture',
  'design/figma/2026-12-05_settings-kyc-camera',
  'design/figma/2026-12-05_settings-kyc-forms',
  'design/figma/2026-12-05_settings-kyc-face',
  'design/figma/2026-12-05_settings-kyc-results',
  'design/figma/2026-12-05_settings-shop-gate',
  'design/figma/2026-12-05_settings-responsible-play',
];
const sources = folders.flatMap(folder => {
  const manifest = JSON.parse(fs.readFileSync(path.join(root, folder, 'artwork.json'), 'utf8'));
  return manifest.artworks.map(artwork => ({
    ...artwork,
    inputPath: artwork.retainedSource ?? path.join(folder, 'artwork', artwork.file),
  }));
});
const target = path.join(root,'lib/shared/tokens/generated/settings_account_artwork.g.dart');
if(new Set(sources.map(source => source.id)).size !== sources.length) {
  throw new Error('Duplicate Account artwork identity; generation stopped before output');
}
const check = process.argv.includes('--check');
// D-283/D-321: bounded original filtered artwork, never arbitrary screen images.
const rasterSources = [
  ['design/figma/2026-12-02_settings-marker-raster', 'D-283', ['mapPin', 'mapPreviewPin']],
  ['design/figma/2026-12-05_settings-kyc-raster', 'D-321', ['kycIntroCard']],
];
const rasterAssets = rasterSources.flatMap(([folder, decision, ids]) => {
  const manifest = JSON.parse(fs.readFileSync(path.join(root, folder, 'rendering.json'), 'utf8'));
  if (manifest.decision !== decision || manifest.assets.length !== ids.length || new Set(manifest.assets.map(a => a.artwork)).size !== ids.length || manifest.assets.some(a => !ids.includes(a.artwork))) throw new Error('Unexpected source raster scope');
  return manifest.assets.map(a => ({...a, folder}));
});
const allowedRasters = new Set(rasterSources.flatMap(r => r[2]));
const rasterIds = new Set();
const rows=[];
function emit(file, bytes) {
  if (check) {
    if(!fs.existsSync(file) || !fs.readFileSync(file).equals(Buffer.from(bytes))) throw new Error('Stale Account artwork output: '+path.relative(root,file));
  } else {fs.mkdirSync(path.dirname(file),{recursive:true});fs.writeFileSync(file,bytes);}
}
for(const a of sources) {
  if(!/^[a-z][A-Za-z]+$/.test(a.id)||!/^[a-z0-9]+\.svg$/.test(a.file))throw new Error('Invalid source identity');
  const bytes=fs.readFileSync(path.join(root,a.inputPath));
  const hash=crypto.createHash('sha256').update(bytes).digest('hex');
  if(hash.toLowerCase()!==a.sha256.toLowerCase())throw new Error('Original SVG bytes changed: '+a.id);
  const assetPath=`assets/icons/system/settings/${a.id}.svg`;
  emit(path.join(root,'packages/design_system',assetPath),bytes);
  const raster = rasterAssets.find(r => r.artwork === a.id);
  let rasterAssetPath;
  if (raster) {
    if (!allowedRasters.has(a.id) || rasterIds.has(a.id) || raster.sourceNode !== a.nodeId || raster.svgSha256 !== a.sha256 || raster.logicalWidth !== a.width || raster.logicalHeight !== a.height || raster.variants.length !== 2) throw new Error('Source raster identity mismatch');
    rasterIds.add(a.id);
    if (raster.variants.map(v => v.scale).join(',') !== '1,3') throw new Error('Invalid source pixel densities');
    rasterAssetPath = `assets/icons/system/settings/${a.id}.png`;
    for (const variant of raster.variants) {
      if (!/^(3\.0x\/)?[a-z]+\.png$/.test(variant.file)) throw new Error('Invalid source PNG path');
      const png = fs.readFileSync(path.join(root, raster.folder, 'artwork', variant.file));
      if (crypto.createHash('sha256').update(png).digest('hex') !== variant.sha256 || png.subarray(0, 8).toString('hex') !== '89504e470d0a1a0a' || png.readUInt32BE(16) !== Math.ceil(a.width * variant.scale) || png.readUInt32BE(20) !== Math.ceil(a.height * variant.scale) || png.readUInt32BE(16) !== variant.width || png.readUInt32BE(20) !== variant.height || png[25] !== 6) throw new Error('Source PNG hash/geometry/alpha mismatch');
      emit(path.join(root, 'packages/design_system', variant.scale === 1 ? rasterAssetPath : `assets/icons/system/settings/3.0x/${a.id}.png`), png);
    }
  }
  rows.push({...a,assetPath,rasterAssetPath});
}
if (rasterIds.size !== allowedRasters.size) throw new Error('Source artwork raster not matched');
let code='// GENERATED by tool/tokens/generate_settings_account_artwork.cjs. Do not edit.\n';
code+='// Fixed read-only source instances; original paint and SVG bytes retained.\n';
code+='// Source: read-only Settings instance manifests under design/figma (D-229/D-231)\n';
code+='// Snapshot: '+folders.map(f=>f.split('/').pop()).join(', ')+'\n';
code+='// Layer: product tokens (lib/shared, D-442)\n';
code+='enum SettingsAccountArtwork {\n'+rows.map(a=>`${a.id}(${JSON.stringify(a.assetPath)},${a.width},${a.height},${JSON.stringify(a.nodeId)},${JSON.stringify(a.sha256)},${a.mirrorInRtl}${a.rasterAssetPath ? ','+JSON.stringify(a.rasterAssetPath) : ''})`).join(',\n')+';\n';
code+='const SettingsAccountArtwork(this.assetPath,this.width,this.height,this.sourceNode,this.sha256,this.mirrorInRtl,[this.rasterAssetPath]);\n';
code+='final String assetPath,sourceNode,sha256;final double width,height;final bool mirrorInRtl;final String? rasterAssetPath;\n}\n';
const formatted=execFileSync(require('./lib/emit.cjs').dartExe(),['format','--output=show','--summary=none'],{input:code,encoding:'utf8',cwd:root}).replace(/\r\n/g,'\n');
emit(target,formatted);
console.log(`${check?'Verified':'Generated'} ${rows.length} original fixed Account artwork instances.`);
