const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const root = path.resolve(__dirname, '../..');
const source = 'docs/reports/setting/evidence/phase-06/source/assets';
const folder = 'design/figma/2026-12-02_settings-privacy-instances';
const slots = [
  ['privacyPhoto','40e7d.svg','I23168:228579;20686:198682'],
  ['privacyPoints','aa61d.svg','I23168:228581;20686:198682'],
  ['privacyActivity','a1eb2.svg','I23168:228583;20686:198682'],
  ['privacyOnline','00092.svg','I23168:228585;20686:198682'],
  ['privacyClan','6562f.svg','I23168:228587;20686:198682'],
  ['privacyLeaderboard','b7320.svg','I23168:228591;20686:198706'],
  ['privacyRealName','26acd.svg','I23168:228593;20686:198719'],
  ['privacyClanRank','7bd17.svg','I23168:228595;20686:198706'],
  ['privacyFriendRequests','4f0f9.svg','I23168:228599;20686:198682'],
  ['privacyChallenges','ec5c1.svg','I23168:228601;20686:198682'],
  ['privacyClanInvites','da8de.svg','I23168:228603;20686:198682'],
  ['privacyEverybody','57900.svg','I23168:228666;20686:198740'],
  ['privacyFriends','b8f9c.svg','I23168:228668;20686:198730'],
  ['privacyNobody','bba09.svg','I23168:228670;20686:198740'],
];
fs.mkdirSync(path.join(root, folder, 'artwork'), {recursive:true});
const artworks=slots.map(([id,file,nodeId])=>{
  const bytes=fs.readFileSync(path.join(root,source,file));
  const header=bytes.toString('utf8').match(/<svg\b[^>]*>/)?.[0];
  const width=Number(header?.match(/\bwidth="([\d.]+)"/)?.[1]);
  const height=Number(header?.match(/\bheight="([\d.]+)"/)?.[1]);
  if(width!==24||height!==24)throw new Error('Unexpected source root geometry: '+id);
  fs.writeFileSync(path.join(root,folder,'artwork',file),bytes);
  return {id,file,nodeId,sha256:crypto.createHash('sha256').update(bytes).digest('hex'),width,height,mirrorInRtl:false};
});
fs.writeFileSync(path.join(root,folder,'artwork.json'),JSON.stringify({fileKey:'fIJ70UuEUkL93YMFsNeket',evidence:'docs/reports/setting/evidence/phase-06/source',artworks},null,2)+'\n');
console.log(`Imported ${artworks.length} exact Privacy instance SVGs; original bytes preserved.`);
