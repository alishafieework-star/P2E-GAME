const fs=require('fs'),path=require('path'),crypto=require('crypto');
const root=path.resolve(__dirname,'../..'),folder='design/figma/2026-12-02_settings-delivery-instances';
const evidence='docs/reports/setting/evidence/phase-07/source/delivery-original-exports.json';
const source=JSON.parse(fs.readFileSync(path.join(root,evidence),'utf8'));
fs.mkdirSync(path.join(root,folder,'artwork'),{recursive:true});
const artworks=source.exports.map(item=>{const bytes=Buffer.from(item.svg),header=item.svg.match(/<svg\b[^>]*>/)[0],file=item.name.toLowerCase()+'.svg';fs.writeFileSync(path.join(root,folder,'artwork',file),bytes);return{id:item.name,file,nodeId:item.id,width:Number(header.match(/width="([\d.]+)"/)[1]),height:Number(header.match(/height="([\d.]+)"/)[1]),sha256:crypto.createHash('sha256').update(bytes).digest('hex'),mirrorInRtl:false};});
fs.writeFileSync(path.join(root,folder,'artwork.json'),JSON.stringify({fileKey:source.fileKey,evidence,artworks},null,2)+'\n');
console.log('Retained4 original Delivery exports, no source map base.');
