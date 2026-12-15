// Regenerates 05-frame-tracker.md from frames.tsv. Existing ticks are kept (matched by FA node id).
const fs=require('fs');
const out='../05-frame-tracker.md';
const phaseOf=s=>{
 if(/^(Main page|Switch Account|Profile|Help & Support|Sign Out|Profile › Edit Profile|Profile › Achievements|Profile › My Games|Profile › Invite Friends)$/.test(s))return 'P1';
 if(/^Settings$|Appearance|Language|Sound/.test(s))return 'P2';
 if(/Data & storage|Devices|Profile › Privacy|^Settings › Password & security( › Change password)?$|Two-step/.test(s))return 'P3';
 if(/Linked|Terms|Responsible/.test(s))return 'P4';
 if(/Addresses|Delete account/.test(s))return 'P5';
 if(/Identity verification|Date of birth/.test(s))return 'P6';
 return '??';};
const old=fs.existsSync(out)?fs.readFileSync(out,'utf8'):'';
const ticked=new Set([...old.matchAll(/\| (\d) \| `(\d+:\d+)`/g)].filter(m=>m[1]==='x').map(m=>m[2]));
const rows=fs.readFileSync('frames.tsv','utf8').trim().split('\n').map(l=>{const [section,fa,en,name,fh,eh]=l.split('\t');return {section,fa,en,name,ph:phaseOf(section)};});
const phases={};rows.forEach(r=>(phases[r.ph]=phases[r.ph]||[]).push(r));
let md=`# Settings Persian — frame tracker\n\nOne row per FA frame. A frame is **done** only when all six gates are ticked (see \`04-persian-plan.md\` §6). Tick by editing the box; \`node data/generate_tracker.cjs\` keeps ticks when it is rerun.\n\nGates: **C** copy in ARB (fa+en) · **L** RTL layout (directional, mirrored items, icons) · **V** visual match with the FA frame at 402×874 (side-by-side) · **M** motion checked · **T** tests (fa RTL + en LTR, 402 and 320@2×) · **R** reviewed (analyze + architecture checks pass, no parallel implementation).\n\n`;
for(const p of Object.keys(phases).sort()){
 md+=`## ${p}\n\n| Done | FA node | Frame | Section | C | L | V | M | T | R |\n|---|---|---|---|---|---|---|---|---|---|\n`;
 for(const r of phases[p])md+=`| ${ticked.has(r.fa)?'x':' '} | \`${r.fa}\` | ${r.name} | ${r.section} | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |\n`;
 md+='\n';}
fs.writeFileSync(out,md);
console.log(Object.entries(phases).map(([k,v])=>k+':'+v.length).join(' '));
