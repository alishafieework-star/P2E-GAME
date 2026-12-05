const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto');
const root=path.resolve(__dirname,'../..');
const folder='design/figma/2026-12-02_settings-address-instances';
const source='docs/reports/setting/evidence/phase-07/source/assets';
const slots=[
  ['addressHome','be05b.svg','I23168:227323;20604:199'],
  ['addressWork','e153b.svg','I23168:227324;20604:199'],
  ['addressEdit','efa72.svg','I23168:227323;20604:220'],
  ['addressHomeChoice','ff7ea.svg','I23168:227399;19858:37007'],
  ['addressWorkChoice','537e1.svg','I23168:227400;19862:42704'],
  ['addressOtherChoice','b07af.svg','I23168:227401;19862:42704'],
  ['addressLocation','c31b4.svg','I23168:227402;18994:23708'],
  ['addressBuilding','34ae4.svg','I23168:227404;18994:23708'],
  ['addressPostal','61eda.svg','I23168:227406;18994:23708'],
  ['addressDefault','fe73a.svg','I23168:227407;20686:198706'],
  ['addressStepDone','fa223.svg','23168:177605'],
  ['addressStepActive','eebd6.svg','23168:177601'],
  ['addressSteps','addresssteps.svg','23168:227393'],
];
fs.mkdirSync(path.join(root,folder,'artwork'),{recursive:true});
const artworks=slots.map(([id,file,nodeId])=>{
 const bytes=fs.readFileSync(path.join(root,source,file));
 const header=bytes.toString('utf8').match(/<svg\b[^>]*>/)?.[0];
 const width=Number(header?.match(/\bwidth="([\d.]+)"/)?.[1]);
 const height=Number(header?.match(/\bheight="([\d.]+)"/)?.[1]);
 if(!width||!height)throw new Error('Missing SVG root geometry');
 fs.writeFileSync(path.join(root,folder,'artwork',file),bytes);
 return {id,file,nodeId,width,height,sha256:crypto.createHash('sha256').update(bytes).digest('hex'),mirrorInRtl:false};
});
fs.writeFileSync(path.join(root,folder,'artwork.json'),JSON.stringify({fileKey:'fIJ70UuEUkL93YMFsNeket',evidence:'docs/reports/setting/evidence/phase-07/source',artworks},null,2)+'\n');
console.log(`Imported ${artworks.length} exact Address SVGs.`);
