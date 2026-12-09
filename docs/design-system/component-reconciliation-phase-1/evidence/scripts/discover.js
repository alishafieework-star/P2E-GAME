// Phase-1 discovery engine (read-only). Combines several independent signals per Figma Main Component:
//  S1 name/synonym tokens vs class + helper names (AST)
//  S2 Figma sample texts vs l10n/app_en.arb values -> ARB key -> code sites using that key
//  S3 Figma sample texts vs string literals in Dart sources (fixtures / inline copy)
//  S4 elementId / componentId literals vs name tokens
//  S5 Figma node ids (main file) present in code
//  S6 previous audit candidates (component-fidelity-audit/data/component-mapping.json) — re-checked, never trusted
// Usage: node discover.js <repoRoot> <ast.json> <out.json>
const fs = require('fs');
const path = require('path');
const [root, astPath, outPath] = process.argv.slice(2);
const figma = require('../figma-detail.js');
const ast = JSON.parse(fs.readFileSync(astPath, 'utf8'));
const prev = require(path.join(root, 'docs/design-system/component-fidelity-audit/data/component-mapping.json'));
const arb = JSON.parse(fs.readFileSync(path.join(root, 'l10n/app_en.arb'), 'utf8'));

const GENERIC = new Set(['card', 'row', 'item', 'base', 'container', 'system', 'view', 'tile', 'list', 'the', 'and', 'of', 'a', 'button']);
const SYN = {
  toggle: ['switch'], switch: ['toggle'], header: ['heading', 'intro', 'title'], tile: ['card'], card: ['tile', 'panel'],
  message: ['bubble', 'chat'], notification: ['banner', 'notice', 'alert'], toast: ['snack'], chip: ['pill', 'filter'],
  badge: ['pill', 'tag', 'chip'], timer: ['countdown'], progress: ['track', 'meter'], divider: ['hairline', 'separator', 'rule'],
  wizard: ['steps', 'stepper', 'step'], marker: ['pin'], callout: ['bubble', 'tooltip', 'label'], reel: ['short', 'clip'],
  story: ['stories'], streak: ['checkin', 'check'], quest: ['mission'], thumbnail: ['thumb', 'media', 'art', 'cover'],
  requirement: ['requirements', 'condition', 'eligibility'], report: ['receipt'], studio: ['publisher', 'developer'],
  comment: ['review'], rating: ['ratings', 'stars', 'score'], sponsored: ['ad', 'ads', 'promoted'], campaign: ['campaigns'],
  leaderboard: ['rank', 'ranking'], shop: ['store', 'pack', 'prize'], inventory: ['owned', 'collection', 'items'],
  payment: ['pay', 'gateway'], transaction: ['history', 'purchase'], receipt: ['invoice'], menu: ['account'],
  stat: ['stats', 'metric', 'counter'], achievement: ['achievements', 'trophy'], linked: ['link', 'connected', 'connect'],
  choice: ['option', 'select', 'selection'], verify: ['verification', 'identity', 'kyc', 'status'],
  address: ['addresses', 'location'], camera: ['capture', 'scan'], device: ['session', 'devices'],
  wallet: ['balance'], pager: ['page', 'indicator', 'dots'], dots: ['indicator'], signed: ['continue', 'account', 'switcher'],
  composer: ['input', 'compose'], otp: ['code', 'pin'], password: ['secret'], radio: ['choice', 'mark'],
  navigator: ['navigation', 'nav', 'tab'], navigation: ['nav'], tabs: ['tab', 'segmented'], segmented: ['segment', 'tabs'],
  theme: ['appearance'], perk: ['benefit', 'follower'], level: ['progress', 'tier'], news: ['update', 'post'],
  chart: ['top', 'ranking'], bookmark: ['saved', 'wishlist'], hero: ['featured', 'spotlight'], helpful: ['feedback'],
  faq: ['question', 'answer'], ticket: ['tickets', 'request'], department: ['category', 'topic'], help: ['support'],
};

function toks(s) {
  return s.replace(/\(.*?\)/g, ' ').replace(/([a-z])([A-Z])/g, '$1 $2').replace(/([A-Z]+)([A-Z][a-z])/g, '$1 $2')
    .toLowerCase().split(/[^a-z0-9]+/).filter(Boolean);
}
const norm = (s) => s.toLowerCase().replace(/[’']/g, "'").replace(/\s+/g, ' ').trim();

// ---- code corpus ----
const files = ast.files.filter((f) => !f.generated);
const src = {};
for (const f of files) src[f.file] = fs.readFileSync(path.join(root, f.file), 'utf8');
const classIndex = []; // {name, file, layer, line, endLine, isWidget, isState, private}
for (const f of files) for (const c of f.classes) if (!c.isEnum) classIndex.push({ ...c, file: f.file, layer: f.layer, private: c.name.startsWith('_'), toks: toks(c.name.replace(/^_/, '')) });
const helperIndex = [];
for (const f of files) for (const h of f.helpers) helperIndex.push({ ...h, file: f.file, layer: f.layer, toks: toks(h.name.replace(/^_/, '').replace(/^(build|_build)/, '')) });
const usage = {}; // class name -> count of constructions outside own file
for (const f of files) for (const c of f.calls) usage[c.callee] = (usage[c.callee] || 0) + 1;

// ARB value -> keys
const arbEntries = Object.entries(arb).filter(([k, v]) => !k.startsWith('@') && typeof v === 'string');
function arbKeysFor(text) {
  const t = norm(text);
  if (t.length < 4 || /^[\d\s.,+·×%:-]+$/.test(t)) return [];
  return arbEntries.filter(([, v]) => { const n = norm(v); return n === t || (t.length >= 8 && (n.startsWith(t) || n.includes(t))); }).map(([k]) => k).slice(0, 8);
}
function codeSitesForKey(k) {
  const re = new RegExp(`\\.${k}\\b`);
  const out = [];
  for (const [file, s] of Object.entries(src)) {
    if (file.includes('/l10n/')) continue;
    if (!re.test(s)) continue;
    const lines = s.split('\n');
    lines.forEach((l, i) => { if (re.test(l)) out.push(`${file}:${i + 1}`); });
  }
  return out.slice(0, 6);
}
function literalSites(text) {
  const t = text.trim();
  if (t.length < 6 || /^[\d\s.,+·×%:-]+$/.test(t)) return [];
  const out = [];
  for (const [file, s] of Object.entries(src)) {
    const i = s.indexOf(t);
    if (i >= 0) out.push(`${file}:${s.slice(0, i).split('\n').length}`);
  }
  return out.slice(0, 6);
}
const codeNodeIds = new Map();
for (const f of files) for (const r of f.nodeRefs) {
  for (const m of r.value.matchAll(/(\d{1,6})[:\-](\d{1,7})/g)) {
    const id = `${m[1]}:${m[2]}`;
    if (!codeNodeIds.has(id)) codeNodeIds.set(id, []);
    codeNodeIds.get(id).push(`${f.file}:${r.line}`);
  }
}
// also scan non-dart docs/contracts for node ids
const elementIdIndex = [];
for (const f of files) for (const e of f.elementIds) elementIdIndex.push({ ...e, file: f.file, toks: toks(e.value) });

function scoreToks(compToks, candToks) {
  let s = 0; const hit = [];
  for (const t of compToks) {
    const alts = [t, ...(SYN[t] || [])];
    if (candToks.some((c) => alts.includes(c))) { s += GENERIC.has(t) ? 0.5 : (candToks.includes(t) ? 2 : 1.2); hit.push(t); }
  }
  return { s, hit };
}

let fid = 0;
const out = [];
for (const comp of figma) {
  fid++;
  const prevRow = prev.find((p) => p.setId === comp.id) || prev[fid - 1];
  const figId = prevRow && prevRow.setId === comp.id ? prevRow.figmaComponentId : `FIG-${String(fid).padStart(3, '0')}`;
  const ct = toks(comp.name).filter((t) => !['legacy', 'standalone', 'component'].includes(t));
  const distinctive = ct.filter((t) => !GENERIC.has(t));
  const need = Math.max(1, Math.min(2, distinctive.length));
  const cls = classIndex.map((c) => ({ c, ...scoreToks(ct, c.toks) }))
    .filter((x) => x.hit.filter((h) => !GENERIC.has(h)).length >= need && x.s >= 2)
    .sort((a, b) => b.s - a.s).slice(0, 14)
    .map((x) => ({ name: x.c.name, file: x.c.file, line: x.c.line, layer: x.c.layer, widget: x.c.isWidget, state: x.c.isState, score: +x.s.toFixed(1), uses: usage[x.c.name] || 0 }));
  const hel = helperIndex.map((h) => ({ h, ...scoreToks(ct, h.toks) }))
    .filter((x) => x.hit.filter((h) => !GENERIC.has(h)).length >= need && x.s >= 2)
    .sort((a, b) => b.s - a.s).slice(0, 8)
    .map((x) => ({ name: `${x.h.class ? x.h.class + '.' : ''}${x.h.name}`, file: x.h.file, line: x.h.line, lines: x.h.lines, score: +x.s.toFixed(1) }));
  const texts = comp.texts.filter((t) => t.length >= 4 && !/^(Title Note|Subtitle Note|Subtitle Status|Value 1 Note|Detail Note|Text Label|\(Required\)|\(Optional\)|Label \d|Value)$/.test(t));
  const arbHits = []; const litHits = [];
  for (const t of texts) {
    for (const k of arbKeysFor(t)) arbHits.push({ text: t, key: k, value: arb[k].slice(0, 60), sites: codeSitesForKey(k) });
    const l = literalSites(t); if (l.length) litHits.push({ text: t, sites: l });
  }
  const eids = elementIdIndex.map((e) => ({ e, ...scoreToks(ct, e.toks) }))
    .filter((x) => x.hit.filter((h) => !GENERIC.has(h)).length >= need && x.s >= 2)
    .slice(0, 10).map((x) => ({ value: x.e.value.slice(0, 80), key: x.e.key, file: x.e.file, line: x.e.line, callee: x.e.callee }));
  const nodeHits = [];
  for (const id of [comp.id, ...comp.v.map((v) => v.split('=')[0])]) if (codeNodeIds.has(id)) nodeHits.push({ id, sites: codeNodeIds.get(id).slice(0, 4) });
  out.push({
    figId, page: comp.page.replace(/^- /, ''), setId: comp.id, name: comp.name, variants: comp.v.length,
    axes: comp.v[0].includes('(standalone)') ? '-' : [...new Set(comp.v.flatMap((v) => v.split('=').slice(1).join('=').split(',').map((p) => p.split('=')[0])))].join('|'),
    nested: comp.nested, size: `${comp.w}x${comp.h}`,
    prev: prevRow ? { status: prevRow.primaryStatus, evidence: prevRow.evidence, candidates: prevRow.flutterCandidates } : null,
    signals: { classes: cls, helpers: hel, arb: arbHits.slice(0, 12), literals: litHits.slice(0, 8), elementIds: eids, nodeIds: nodeHits },
  });
}
fs.writeFileSync(outPath, JSON.stringify(out, null, 1));
const summary = out.map((o) => `${o.figId}\t${o.name}\tC${o.signals.classes.length} H${o.signals.helpers.length} A${o.signals.arb.length} L${o.signals.literals.length} E${o.signals.elementIds.length} N${o.signals.nodeIds.length}`);
console.log(summary.join('\n'));
