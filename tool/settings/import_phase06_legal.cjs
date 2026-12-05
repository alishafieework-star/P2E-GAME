// Bounded read-only Figma facts, not a complete DS snapshot or LATEST update.
const fs = require('node:fs'), path = require('node:path'), crypto = require('node:crypto');
const root = path.resolve(__dirname, '../..');
const folder = 'design/figma/2026-12-02_settings-legal-instances';
const evidence = 'docs/reports/setting/evidence/phase-06/source';
fs.mkdirSync(path.join(root, folder, 'artwork'), {recursive:true});
const artworks = [
  ['legalCheck', '588ab.svg', '23168:226612', false],
  ['legalChevron', '914a6.svg', '23168:226636', true],
].map(([id,file,nodeId,mirrorInRtl]) => {
  const bytes = fs.readFileSync(path.join(root,evidence,'legal-assets',file));
  const header = bytes.toString('utf8').match(/<svg\b[^>]*>/)?.[0];
  const width = Number(header?.match(/\bwidth="([\d.]+)"/)?.[1]);
  const height = Number(header?.match(/\bheight="([\d.]+)"/)?.[1]);
  if (!width || !height) throw new Error('Missing source geometry');
  fs.writeFileSync(path.join(root,folder,'artwork',file),bytes);
  return {id,file,nodeId,width,height,sha256:crypto.createHash('sha256').update(bytes).digest('hex'),mirrorInRtl};
});
fs.writeFileSync(path.join(root,folder,'artwork.json'),JSON.stringify({fileKey:'fIJ70UuEUkL93YMFsNeket',evidence,artworks},null,2)+'\n');
const facts = {fileKey:'fIJ70UuEUkL93YMFsNeket', scope:'EN/Dark Legal source instances; copy file, not a complete DS snapshot', evidence:['226598-context.txt','226869-context.txt'].map(f=>`${evidence}/${f}`), text:{legalInactiveTab:{sourceName:'English/Variant/Body-Small',size:12,lineHeight:14,weight:500,trackingPercent:-4}},metrics:{legalFooterTop:20,legalFooterStroke:1,legalTabPaddingBlock:6,legalTabPadding:4,legalTabGap:2,legalTabRadius:14,legalTabItemRadius:10,legalTabMinimum:36,legalCardRadius:20,legalSummaryGap:10,legalPointGap:8,legalContentsGap:12,legalRowInline:16,legalRowBlock:14,legalRowGap:12,legalDivider:2,legalSectionGap:24,legalParagraphGap:8}};
fs.writeFileSync(path.join(root,folder,'appearance.json'),JSON.stringify(facts,null,2)+'\n');
console.log('Imported exact Legal artwork and source metrics.');
