const fs=require('fs');
const base='../../../reports/setting/';
function csv(f){const t=fs.readFileSync(base+f,'utf8').trim().split(/\r?\n/);const h=JSON.parse('['+t[0]+']');return t.slice(1).map(l=>{const v=JSON.parse('['+l+']');const o={};h.forEach((k,i)=>o[k]=v[i]);return o;});}
const fcsv=csv('settings-frame-coverage-v2.csv'), flows=csv('settings-flow-coverage-v2.csv');
const loc={};const byId={};fcsv.forEach(r=>{loc[r.frame_name]=r;byId[r.node_id]=r.frame_name;});
const rows=fs.readFileSync('frames.tsv','utf8').trim().split('\n').map(l=>{const [section,fa,en,name,fh,eh]=l.split('\t');return {section,fa,en,name,fh:+fh,eh:+eh};});
function route(loc){
  if(!loc)return '';
  const m={'account.menu':'/account','profile':'/profile','account.identity-verification':'/account/identity-verification'};
  if(m[loc])return m[loc];
  if(loc.startsWith('account.password.'))return {'account.password.current':'/account/change-password (sheet)','account.password.current-keyboard':'/account/change-password (sheet, keyboard)','account.password.reset':'/account/password/reset (sheet)','account.password.email':'/account/password/verify','account.password.phone':'/account/password/verify','account.password.new':'/account/password/new','account.password.changed':'toast over /account/security'}[loc]||'';
  if(/^account\.delete-(reason|confirm|code)/.test(loc))return '/account/'+loc.split('.')[1].replace('.page','').replace('.app-bar','');
  if(loc.startsWith('account.deletion.result'))return '/account/deleted';
  if(loc==='account.deletion.intro')return '/account/delete-account (sheet)';
  if(loc.startsWith('account.identity.'))return '/account/identity-verification (internal step)';
  if(loc.startsWith('account.responsible-play'))return '/account/responsible-play'+(loc.includes('daily-limit')?' (daily-limit sheet)':'');
  if(loc.startsWith('account.take-a-break'))return '/account/take-a-break (sheet)';
  if(loc.startsWith('account.two-step.'))return '/account/two-step (sheet)';
  if(loc.startsWith('account.devices.'))return '/account/devices (sheet)';
  if(loc.startsWith('account.linked.'))return '/account/linked-accounts (sheet / browser)';
  if(loc.startsWith('account.invite.qr'))return '/account/invite (QR sheet)';
  if(loc.startsWith('legal.'))return 'legal reader (in-app)';
  if(loc.startsWith('game.'))return 'game daily-limit page (outside /account)';
  if(loc.startsWith('account.'))return '/account/'+loc.slice(8).split(' ')[0];
  return '';
}
let md='# Settings — FA/EN frame inventory\n\nSource: owner draft `bhvCKliwxvkI59IYMt0MpU`, section "Settings & Menu". FA = `21061:171287` (29 children), EN = `20433:222645` (29 children). Read-only extraction on 2026-12-15.\n\nEvery FA frame has exactly one EN twin with the same name (suffix ` · FA`). **89 FA frames ↔ 89 EN frames, 28 sections + 1 arrow group each.** Frame width is 402 everywhere; heights are 874 except Expand frames (taller in FA because Persian text wraps and rows grow).\n\n';
md+='Columns: FA id · EN id · frame name · FA×EN height · runtime locator and route of the already-built EN screen (from `docs/reports/setting/settings-frame-coverage-v2.csv` joined by frame name; the CSV node ids are from an older Figma copy, so only the names are trusted).\n\n';
let cur='';let n=0,exp=0;
for(const r of rows){
  if(r.section!==cur){cur=r.section;md+=`\n## ${cur}\n\n| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |\n|---|---|---|---|---|---|\n`;}
  const l=loc[r.name];const lc=l?l.runtime_locator:'';
  const h=r.fh===r.eh?`${r.fh}`:`${r.fh} / ${r.eh} (**+${r.fh-r.eh}**)`; if(r.fh!==r.eh)exp++;
  md+=`| \`${r.fa}\` | \`${r.en}\` | ${r.name} | ${h} | ${lc?'`'+lc.replace(/\|/g,'/')+'`':'—'} | ${route(lc)||'—'} |\n`;n++;
}
md+=`\n**Total:** ${n} frame pairs; ${exp} Expand frames are taller in FA (text wraps to more lines).\n`;
fs.writeFileSync('../01-frame-inventory.md',md);
// flows
let f='# Settings — routes and flow edges\n\n';
f+='## How the flow was extracted\n\nThe Figma "Flow Arrows · Settings & Menu" group (FA `21061:177061`, EN `20433:203224`) holds **69 plain VECTOR nodes in both languages and no connector objects**, so arrows carry no start/end node ids. The reliable flow source is the existing EN flow ledger (`docs/reports/setting/settings-flow-coverage-v2.csv`, 78 edges). Its node ids come from an older Figma copy; I resolved them to frame names through the frame ledger, which matches the current frames 1:1 by name. Edges whose endpoints are inner nodes (buttons, rows) inside a frame stay shown as raw ids.\n\n';
f+='FA and EN have an identical arrow count and section geometry (same x/y/size for every section), so **the FA flow is the same graph as EN**: no flow difference between the languages was found in the structure.\n\n## Edges (EN ledger, resolved by frame name)\n\n| # | Scope | From | To | Trigger |\n|---|---|---|---|---|\n';
let i=0;
for(const e of flows){i++;const a=byId[e.source_node_id]||('node '+e.source_node_id),b=byId[e.target_node_id]||('node '+e.target_node_id);
 f+=`| ${i} | ${e.scope} | ${a} | ${b} | ${e.trigger_contract.replace(/\|/g,'/').slice(0,110)} |\n`;}
f+='\n## Route table (runtime, current code)\n\nStatic routes in `lib/app/router/app_router.dart` and `lib/shared/navigation/app_locations.dart`:\n\n| Route | Screen / host | Figma sections |\n|---|---|---|\n';
const R=[
['/account','AccountMenuScreen (menu)','Main page'],
['/profile','AccountDestinationScreen(profile)','Profile'],
['/account/identity-verification','IdentityVerificationFlow (all internal steps, redirect to /home without gateway)','Identity verification (+ Back/selfie/details, Result, Date of birth)'],
['/account/<slug>','AccountDestinationScreen for each `AccountDestination` slug (edit, games, invite, settings, language, appearance, sound, data-storage, storage-usage, help, switch, signout, achievements, security, devices, two-step, privacy, addresses, address-manual, address-details, address-map, change-password, other-devices, linked-accounts, responsible-play, take-a-break, delete-account, delete-reason, delete-confirm, delete-code, support-chat)','Most Settings and Profile sections'],
['/account/password/reset, /verify, /new','AccountPasswordSheet / AccountPasswordPage','Settings › Password & security › Change password'],
['/account/delete-reason, /delete-confirm, /delete-code, /deleted','Account deletion flow','Settings › Delete account'],
['/notifications/settings','NotificationSettingsScreen','not in this Figma section'],
['/help …','Help center (separate feature)','"Help & Support" frame is a sheet from the menu'],
];
for(const r of R)f+=`| \`${r[0]}\` | ${r[1]} | ${r[2]} |\n`;
f+='\nSheets (`AccountDestination.sheet`): help, switch, signout, top-up, change-password, other-devices, take-a-break, delete-account.\n';
fs.writeFileSync('../02-routes-and-flows.md',f);
console.log(n,exp,i);
