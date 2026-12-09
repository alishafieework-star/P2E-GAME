// Phase 1.5 central builder. Reads Phase-1 data (read-only), evidence/analysis.json and the Figma evidence,
// and writes the single source of truth data/component-master-registry.json plus derived CSVs.
// Usage: node build-final.js
const fs = require('fs');
const path = require('path');
const M = path.resolve(__dirname, '../..');
const ROOT = path.resolve(M, '../../..');
const P1 = path.resolve(M, '../component-reconciliation-phase-1');
const D = path.join(M, 'data');
fs.mkdirSync(D, { recursive: true });

function parseCsv(t) {
  const rows = []; let row = []; let c = ''; let q = false;
  for (let i = 0; i < t.length; i++) {
    const ch = t[i];
    if (q) { if (ch === '"' && t[i + 1] === '"') { c += '"'; i++; } else if (ch === '"') q = false; else c += ch; }
    else if (ch === '"') q = true; else if (ch === ',') { row.push(c); c = ''; }
    else if (ch === '\n') { row.push(c); rows.push(row); row = []; c = ''; } else if (ch !== '\r') c += ch;
  }
  if (c.length || row.length) { row.push(c); rows.push(row); }
  const h = rows.shift();
  return rows.filter((r) => r.length > 1).map((r) => Object.fromEntries(h.map((k, i) => [k, r[i] ?? ''])));
}
const esc = (v) => { const s = v == null ? '' : Array.isArray(v) ? v.join(' ') : String(v); return /[",\n]/.test(s) ? '"' + s.replace(/"/g, '""') + '"' : s; };
const writeCsv = (name, rows, cols) => { cols = cols || Object.keys(rows[0] || {}); fs.writeFileSync(path.join(D, name), [cols.join(','), ...rows.map((r) => cols.map((c) => esc(r[c])).join(','))].join('\n') + '\n'); return rows.length; };

const reg1 = require(path.join(P1, 'data/component-registry.json')).components;
const imp1 = parseCsv(fs.readFileSync(path.join(P1, 'data/implementation-registry.csv'), 'utf8'));
const use1 = parseCsv(fs.readFileSync(path.join(P1, 'data/component-usage.csv'), 'utf8'));
const vd1 = parseCsv(fs.readFileSync(path.join(P1, 'data/visual-differences.csv'), 'utf8'));
const var1 = parseCsv(fs.readFileSync(path.join(P1, 'data/variant-coverage.csv'), 'utf8'));
const A = require(path.join(M, 'evidence/analysis.json'));
const anat = require(path.join(M, 'evidence/figma-anatomy.json')).components;
const secU = require(path.join(M, 'evidence/figma-section-usage.json'));
const scr = require(path.join(M, 'evidence/figma-screens-en-v02.json'));

// ---------- Figma section spread ----------
const sections = {}; // name -> {sec: count}
for (const g of ['Auth+Home', 'Mission', 'Games+Social', 'Shop+Settings+Help+Wallet+Notifications']) for (const [n, s] of Object.entries(secU[g] || {})) {
  for (const part of String(s).split(' ')) { const [k, v] = part.split(':'); if (!k) continue; (sections[n] = sections[n] || {})[k] = (sections[n][k] || 0) + Number(v || 0); }
}

// ---------- families ----------
const FAM = [
  ['FAM-01', 'Buttons', 'L1', '001 002 003 004 005 006'],
  ['FAM-02', 'Icon Buttons', 'L1', '007 008 009 032'],
  ['FAM-03', 'Badges', 'L1', '010 011 012'],
  ['FAM-04', 'Text Fields', 'L1', '013 014 015 016 018'],
  ['FAM-05', 'Radio, Choice and Theme selection', 'L1', '017 026 028 043 127 047 048'],
  ['FAM-06', 'Switch and Toggle rows', 'L1', '027 042'],
  ['FAM-07', 'Chips', 'L1', '025'],
  ['FAM-08', 'Media Thumbnail', 'L1', '019 062'],
  ['FAM-09', 'Toast and Notification', 'L1', '020 021'],
  ['FAM-10', 'Tabs and Segmented Control', 'L1', '022 023 024'],
  ['FAM-11', 'Price Tag (Points / Icon)', 'L2', '029 030'],
  ['FAM-12', 'Progress Bar', 'L1', '031'],
  ['FAM-13', 'Steps, Tour and Pager', 'L1', '033 034 040 151'],
  ['FAM-14', 'App Bar', 'L1', '035'],
  ['FAM-15', 'Navigator Bar', 'L1', '036 037'],
  ['FAM-16', 'Page and Section Headers', 'L1', '038 039 087'],
  ['FAM-17', 'List, Settings and Menu rows', 'L2', '041 044 052 122 132 126'],
  ['FAM-18', 'Details, Receipt and Bottom CTA', 'L2', '045 046 106'],
  ['FAM-19', 'Map and Address', 'Local', '053 049 050 051 129'],
  ['FAM-20', 'Home modules', 'Local', '054 055 056 057'],
  ['FAM-21', 'Mission Card and Quest', 'L2', '058 059 060 061 063 064 065 066 067 090'],
  ['FAM-22', 'Game cards', 'L2', '068 069 070 071 072 073 074 075 076 088 089'],
  ['FAM-23', 'Game rows', 'L2', '077 078 079 080 081 082 125'],
  ['FAM-24', 'Ratings and Reviews', 'Local', '083 084 085 086'],
  ['FAM-25', 'Campaign cards', 'Local', '091 092 093'],
  ['FAM-26', 'Social', 'Local', '094 095 096 097 098 099 100'],
  ['FAM-27', 'Leaderboard', 'L2', '101'],
  ['FAM-28', 'Shop cards and transactions', 'Local', '102 103 104 105 143'],
  ['FAM-29', 'Support and Chat', 'Local', '107 108 109 110 111 112 113 114 115 116 117 118 119 120 121'],
  ['FAM-30', 'Profile, Stats and Identity verification', 'Local', '123 124 128 130 131'],
  ['FAM-31', 'Wallet and Payment cards', 'Local', '133 134 135 136 137 138 139 140 141 142 144 145 146 147 148 149 150 152 153 154 155 156'],
  ['FAM-32', 'Signed-in Account', 'Local', '157'],
];
const famOf = {}; const famById = {};
for (const [id, name, lvl, figs] of FAM) { famById[id] = { id, name, defaultLevel: lvl, figIds: figs.split(' ').map((n) => 'FIG-' + n) }; for (const n of figs.split(' ')) famOf['FIG-' + n] = id; }
const missingFam = reg1.filter((c) => !famOf[c.figId]).map((c) => c.figId);
if (missingFam.length) throw new Error('family missing for ' + missingFam);

// ---------- Phase 1.5 re-validation (manual, evidence-cited) ----------
const REVAL = {
  'FIG-024': { status: 'EXISTS_DS_NONSTANDARD_IDENTITY', conf: 'MEDIUM', impl: 'IMP-033', why: 'AppSegmentedTabs (DS, componentId tabs.segmented, used in account_destinations.dart:1471) matches the Figma anatomy FH(T*3, FH(T,E), T). Its identity points to file 7BurKbCwclcabEGJ7cLcKz, not the master. Phase 1 NIY described the Social consumer screen, not the component.' },
  'FIG-067': { status: 'OUT_OF_SCOPE_BY_DECISION', conf: 'HIGH', why: 'D-223: Mission History opens the existing Shop History at /shop/history; no dedicated Mission History route. Row is intentionally not built.' },
  'FIG-018': { status: 'NOT_FOUND_AFTER_DEEP_SEARCH', conf: 'MEDIUM', why: 'Candidate rejected. The only composer-like class is _ReviewComposer (game_review_composer.dart): stars + editor + AppButton. Figma Chat Composer is Outline icon + Base Label Text Field + Fill send icon. Anatomy differs.' },
  'FIG-021': { status: 'EXISTS_PARTIALLY', conf: 'MEDIUM', impl: 'ShopPhysicalNotice', why: 'ShopPhysicalNotice has Figma anatomy icon + two texts + trailing action for one Type. Figma Type axis (Avatar, Split Buttons, Buttons Below, Actions Below) is not supported.' },
  'FIG-041': { status: 'EXISTS_NONSTANDARD', conf: 'MEDIUM', impl: 'SettingsRow ProfileSummaryRow', why: 'Figma List Item = leading Fill icon + title/subtitle + trailing Fill icon. SettingsRow and ProfileSummaryRow render that anatomy. Belongs to the Settings Row family; no separate class needed.' },
  'FIG-051': { status: 'NOT_FOUND_AFTER_DEEP_SEARCH', conf: 'MEDIUM', why: 'Candidate rejected. AddressMapFooter is a bottom footer with AppButton, not a pin callout (Outline icon + 2 texts). No callout over the map was found.' },
  'FIG-061': { status: 'EXISTS_EMBEDDED', conf: 'MEDIUM', impl: 'QuestPanel MissionSurfaceCard', why: 'QuestPanel (quest_card.dart) contains texts + QuestProgress + RewardBadge, matching Mission Item = texts + Progress Bar + 2× Price Tag / Points. Not a standalone class.' },
  'FIG-062': { status: 'EXISTS_NONSTANDARD', conf: 'MEDIUM', impl: 'GamesItemImage', why: 'Figma Thumbnail = F(IMG). GamesItemImage = ClipRRect+Image (same anatomy). Six Mission card implementations rebuild it inline (Image+ClipRRect).' },
  'FIG-064': { status: 'NOT_FOUND_AFTER_DEEP_SEARCH', conf: 'MEDIUM', why: 'Candidate rejected. No class or inline subtree renders Requirement Row ×4; the only "requirements" text is the Shop prize section (shop_prizes_screen.dart).' },
  'FIG-070': { status: 'EXISTS_AS_COMPOSITION', conf: 'MEDIUM', impl: 'StudioCard', why: 'StudioCard composes GamesItemImage list + AppButton + texts, matching Game Compact Card ×4 + Medium Fill Button. Compact cards are not the canonical GameCompactCard.' },
  'FIG-092': { status: 'NOT_FOUND_AFTER_DEEP_SEARCH', conf: 'MEDIUM', why: 'Candidate rejected. MissionCampaignBanner has image + text, no Price Tag / Points and no list layout; it maps to FIG-091.' },
  'FIG-120': { status: 'EXISTS_AS_LOCAL_COMPONENT', conf: 'MEDIUM', impl: 'ShopPhysicalMessageBubble', why: 'Bubble renders author/initials + text + time = FH(T), FV(FH(T*2), FH(T)). It is the same family as Chat Message / Long (FIG-121).' },
  'FIG-131': { status: 'EXISTS_PARTIALLY', conf: 'LOW', impl: '_DocumentGuide', why: '_DocumentGuide only positions a guide frame (Stack/PositionedDirectional). The Figma ID Card illustration (rectangles, ellipse, Fill icon) is not drawn.' },
  'FIG-134': { status: 'EXISTS_EMBEDDED', conf: 'LOW', impl: 'AccountWalletBody', why: 'AccountWalletBody renders the legacy wallet row content (balance texts, coin) inline. No standalone row.' },
  'FIG-143': { status: 'EXISTS_NONSTANDARD', conf: 'MEDIUM', impl: 'ShopTransactionCard', why: 'Wallet Transaction anatomy (Teal Coin, texts, Price Tag / Icon ×2, status rows) is rendered by ShopTransactionCard. Same family as Transaction Card (FIG-105).' },
  'FIG-153': { status: 'EXISTS_PARTIALLY', conf: 'LOW', impl: 'ShopCatalogHeaderFrame', why: 'ShopCatalogHeaderFrame renders title + subtitle; the nested Tier Badge (→ Large Badge Base) is absent.' },
};
const NF_REASON = (c) => {
  if (c.page === 'Wallet') return 'FEATURE_ABSENT_NO_SCOPE_DECISION';
  if (c.page === 'Social') return 'FEATURE_PLACEHOLDER (TabPlaceholder, app_router.dart:288)';
  if (c.page === 'Support') return 'FEATURE_NOT_IMPLEMENTED (D-232/D-235)';
  return 'COMPONENT_NOT_FOUND';
};
const absent = (s) => /NOT_FOUND|NOT_IMPLEMENTED|OUT_OF_SCOPE/.test(s);
const bucket = (s) => (/OUT_OF_SCOPE/.test(s) ? 'OOS' : /NOT_IMPLEMENTED/.test(s) ? 'NIY' : /NOT_FOUND/.test(s) ? 'NF' : /CANDIDATE/.test(s) ? 'CAND' : /PARTIAL/.test(s) ? 'PARTIAL' : /NONSTANDARD/.test(s) ? 'NONSTANDARD' : 'EXISTS');

// ---------- implementation enrichment ----------
const srcCache = {}; const src = (f) => (srcCache[f] = srcCache[f] || (fs.existsSync(path.join(ROOT, f)) ? fs.readFileSync(path.join(ROOT, f), 'utf8').split('\n') : []));
const keyOf = (r) => `${r.name.split('#')[0].split('.')[0]}@${r.file}`;
const visOf = (k) => A.visuals[k] || null;
const FILEKEY_MASTER = '7P9rKyX2Qketzjwwah4peT';
const impRows = imp1.map((r) => {
  const lines = src(r.file).slice(Number(r.line) - 1, Number(r.endLine) || Number(r.line));
  const txt = lines.join('\n');
  const fk = [...new Set([...txt.matchAll(/fileKey["']?\s*[:=]\s*["']([A-Za-z0-9]{10,})["']/g)].map((m) => m[1]))];
  const fkVar = /fileKey\s*:\s*[a-zA-Z_][\w.]*/.test(txt) && !fk.length;
  const cid = [...new Set([...txt.matchAll(/componentId:\s*'([^']+)'/g)].map((m) => m[1]))];
  const hasEI = /ElementIdentity\(/.test(txt);
  const v = visOf(keyOf(r));
  const k = keyOf(r);
  const edges = A.edges[k] ? Object.keys(A.edges[k]) : [];
  const kinds = r.roles.split(' ').map((x) => x.split(':')[1]);
  let identityStatus;
  if (hasEI && fk.includes(FILEKEY_MASTER)) identityStatus = 'STANDARD_MASTER';
  else if (hasEI && fk.length) identityStatus = 'STANDARD_LEGACY_FILEKEY';
  else if (hasEI && fkVar) identityStatus = 'STANDARD_DYNAMIC_FILEKEY';
  else if (hasEI) identityStatus = 'STANDARD_NO_FILEKEY';
  else if (/elementId/.test(r.identityMechanism)) identityStatus = 'PARTIAL_ELEMENTID_ONLY';
  else identityStatus = 'NONE';
  return {
    implId: r.implId, name: r.name, kind: r.kind, file: r.file, line: r.line, endLine: r.endLine, level: r.level, super: r.super,
    figIds: r.figIds, roles: r.roles, useCount: Number(r.useCount), productUses: Number(r.productUses), viewerUses: Number(r.viewerUses),
    identityMechanism: r.identityMechanism, identityStatus, fileKeys: fk.join(' '), componentIds: cid.join(' ') || r.componentIds,
    tokenRefs: v ? v.token : 0, rawVisuals: v ? v.raw : 0, otherVisuals: v ? v.other : 0, rawSamples: v ? v.rawSamples.join(' | ') : '',
    childClasses: edges.map((e) => e.split('@')[0]).join(' '), stillPresent: lines.length > 0, roleKinds: [...new Set(kinds)].join(' '),
  };
});
const impById = Object.fromEntries(impRows.map((r) => [r.implId, r]));
const levelCode = (l) => (l.startsWith('L1') ? 'L1' : l.startsWith('L2') ? 'L2' : l.startsWith('Local') ? 'Local' : l.startsWith('L1-shared') ? 'L2' : l.includes('shared') ? 'L2' : l.includes('app') ? 'App' : 'Local');

// ---------- per component (FIG) ----------
const usesByImpl = {}; for (const u of use1) if (!u.testOrViewer) (usesByImpl[u.implId] = usesByImpl[u.implId] || []).push(u);
const innerByFig = {}; for (const r of A.inner) (innerByFig[r.parentFig] = innerByFig[r.parentFig] || []).push(r);
const childUsedBy = {}; for (const c of reg1) { const a = anat[c.setId]; if (!a) continue; for (const n of a.nested) if (!['Fill', 'Outline'].includes(n)) (childUsedBy[n] = childUsedBy[n] || new Set()).add(c.name); }
const vdByFig = {}; for (const v of vd1) (vdByFig[v.figId] = vdByFig[v.figId] || []).push(v.vdId);

const GOLDEN = { 'FIG-001': 'button', 'FIG-002': 'button', 'FIG-003': 'button', 'FIG-004': 'button', 'FIG-005': 'button', 'FIG-006': 'button', 'FIG-010': 'badge', 'FIG-011': 'badge', 'FIG-012': 'badge', 'FIG-013': 'textfield', 'FIG-014': 'textfield', 'FIG-015': 'password', 'FIG-016': 'otp', 'FIG-017': 'radio', 'FIG-026': 'radio', 'FIG-035': 'appbar', 'FIG-036': 'navigator', 'FIG-037': 'navigator' };

const comps = reg1.map((c) => {
  const rv = REVAL[c.figId];
  let status = rv ? rv.status : c.primaryStatus;
  const famId = famOf[c.figId];
  const sec = sections[c.name.replace(/ \(Legacy\)$/, '')] || {};
  const secNames = Object.keys(sec);
  const inst = Object.values(sec).reduce((s, n) => s + n, 0);
  const impls = impRows.filter((r) => r.figIds.split(' ').includes(c.figId)).map((r) => {
    const role = (r.roles.split(' ').find((x) => x.startsWith(c.figId + ':')) || '').split(':')[1] || '';
    return { implId: r.implId, name: r.name, role, level: levelCode(r.level), file: r.file, line: r.line, uses: r.productUses, identityStatus: r.identityStatus, tokenRefs: r.tokenRefs, rawVisuals: r.rawVisuals };
  });
  const codeFeatures = new Set(); for (const i of impls) for (const u of usesByImpl[i.implId] || []) codeFeatures.add(u.feature);
  // canonical candidate scoring (not by usage alone)
  const score = (i) => (i.role === 'primary' ? 4 : 0) + (i.level === 'L1' ? 3 : i.level === 'L2' ? 2 : 0) + (/STANDARD/.test(i.identityStatus) ? 2 : 0)
    + (i.tokenRefs + i.rawVisuals ? 2 * i.tokenRefs / (i.tokenRefs + i.rawVisuals) : 1) + Math.min(2, Math.log10(1 + i.uses)) - (i.role === 'candidate' ? 3 : 0);
  for (const i of impls) i.score = Math.round(score(i) * 100) / 100;
  const ranked = impls.filter((i) => i.role !== 'candidate').sort((a, b) => b.score - a.score);
  const canonical = absent(status) ? null : ranked[0] || null;
  // target level by the owner-approved rules
  const fam = famById[famId];
  const nested = anat[c.setId] ? anat[c.setId].nested.filter((n) => !['Fill', 'Outline'].includes(n)) : [];
  const reusedAsChildBy = childUsedBy[c.name] ? [...childUsedBy[c.name]] : [];
  let target = fam.defaultLevel; let targetWhy = 'family default';
  const featureSecs = secNames.filter((s) => !['First', 'Splash'].includes(s));
  const L1SET = new Set('001 002 003 004 005 006 007 008 009 010 011 012 013 014 015 016 017 019 020 021 022 023 024 025 026 027 031 032 033 034 035 036 037 038 039 052 062 151'.split(' ').map((x) => 'FIG-' + x));
  if (!L1SET.has(c.figId)) {
    if (featureSecs.length >= 2 || codeFeatures.size >= 2) { target = 'L2'; targetWhy = `used in ${featureSecs.length} Figma sections / ${codeFeatures.size} code features`; }
    else { target = 'Local'; targetWhy = `single section (${featureSecs.join(',') || '—'}) / ${codeFeatures.size} code feature(s)`; }
  } else targetWhy = 'domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)';
  if (c.figId === 'FIG-052') { target = 'L1'; targetWhy = 'Divider is listed as L1 by the owner rule'; }
  if (c.figId === 'FIG-029' || c.figId === 'FIG-030') { target = 'L2'; targetWhy = 'currency/points semantics = product domain; used in every section (owner rule: domain-bearing → not L1)'; }
  if (['FIG-019', 'FIG-062'].includes(c.figId)) { target = 'L1'; targetWhy = 'domain-free image slot reused by 6+ composites'; }
  if (absent(status)) targetWhy += ' — not built';
  const currentLevels = [...new Set(impls.filter((i) => i.role !== 'candidate').map((i) => i.level))];
  const inner = (innerByFig[c.figId] || []);
  const actions = impls.map((i) => {
    let action;
    if (canonical && i.implId === canonical.implId) action = i.level === target || (target === 'L2' && i.level === 'L1') ? 'KEEP_FIX' : (i.level === 'Local' || i.level === 'App') && target !== 'Local' ? 'PROMOTE_TO_' + target : i.level === 'L1' ? 'KEEP_FIX' : 'MOVE_TO_' + target;
    else if (i.role === 'parallel') action = 'MERGE_INTO_CANONICAL';
    else if (i.role === 'part' || i.role === 'embedded') action = 'KEEP_AS_PART';
    else if (i.role === 'candidate') action = 'VERIFY';
    else action = 'KEEP';
    return { ...i, action };
  });
  const parallels = actions.filter((a) => a.action === 'MERGE_INTO_CANONICAL');
  const callSites = parallels.reduce((s, a) => s + (usesByImpl[a.implId] || []).length, 0);
  const risk = absent(status) ? 'N/A' : callSites > 20 || codeFeatures.size >= 3 ? 'HIGH' : callSites > 5 || codeFeatures.size === 2 ? 'MEDIUM' : 'LOW';
  const visual = GOLDEN[c.figId] ? 'GOLDEN_EXISTS_NOT_FIGMA_COMPARED' : c.visualVerification;
  return {
    figId: c.figId, family: famId, familyName: fam.name, page: c.page, setId: c.setId, name: c.name, link: c.link, variantCount: c.variantCount, axes: c.axes,
    phase1Status: c.primaryStatus, status, bucket: bucket(status), statusChanged: !!rv, revalidation: rv ? rv.why : '', absenceReason: absent(status) ? (rv && /OUT_OF_SCOPE/.test(status) ? 'DECISION_D-223' : NF_REASON(c)) : '',
    confidence: rv ? rv.conf : c.mappingConfidence, mappingType: c.mappingType,
    figmaSections: sec, figmaInstances: inst, codeFeatures: [...codeFeatures], nestedFigmaChildren: nested, reusedAsChildBy,
    currentLevels, targetLevel: target, targetWhy, canonical: canonical ? `${canonical.implId} ${canonical.name}` : '', implementations: actions,
    parallelCount: parallels.length, migrationCallSites: callSites, regressionRisk: risk,
    innerParts: inner.map((r) => ({ child: r.child, childFig: r.childFig, parentImpl: r.parentImpl, status: r.status, via: r.via })),
    visualVerification: visual, visualDiffs: vdByFig[c.figId] || [], phase1Evidence: c.evidence,
  };
});

// ---------- families summary ----------
const fams = Object.values(famById).map((f) => {
  const cs = comps.filter((c) => c.family === f.id);
  const impls = new Map(); for (const c of cs) for (const i of c.implementations) if (i.role !== 'candidate') impls.set(i.implId, i);
  const b = cs.reduce((o, c) => (o[c.bucket] = (o[c.bucket] || 0) + 1, o), {});
  const targets = [...new Set(cs.map((c) => c.targetLevel))];
  const inner = cs.flatMap((c) => c.innerParts);
  return {
    familyId: f.id, family: f.name, components: cs.length, variants: cs.reduce((s, c) => s + Number(c.variantCount), 0), figIds: f.figIds.join(' '),
    exists: (b.EXISTS || 0) + (b.NONSTANDARD || 0) + (b.PARTIAL || 0), partial: b.PARTIAL || 0, nonstandard: b.NONSTANDARD || 0, nf: b.NF || 0, niy: b.NIY || 0, oos: b.OOS || 0,
    implementations: impls.size, independentImplementations: [...impls.values()].filter((i) => i.role === 'primary' || i.role === 'parallel').length,
    parallelImplementations: [...impls.values()].filter((i) => i.role === 'parallel').length,
    currentLevels: [...new Set([...impls.values()].map((i) => i.level))].join(' '), targetLevels: targets.join(' '),
    innerRows: inner.length, innerRebuilt: inner.filter((r) => /REBUILT/.test(r.status)).length, innerNonCanonical: inner.filter((r) => r.status === 'USES_NON_CANONICAL_CHILD').length,
    figmaInstances: cs.reduce((s, c) => s + c.figmaInstances, 0), migrationCallSites: cs.reduce((s, c) => s + c.migrationCallSites, 0),
    risk: cs.some((c) => c.regressionRisk === 'HIGH') ? 'HIGH' : cs.some((c) => c.regressionRisk === 'MEDIUM') ? 'MEDIUM' : cs.every((c) => c.regressionRisk === 'N/A') ? 'N/A' : 'LOW',
  };
});

// ---------- DS feature-token coupling (L1 → domain tokens) ----------
const dsCoupling = [];
const walk = (d) => fs.readdirSync(d, { withFileTypes: true }).flatMap((e) => (e.isDirectory() ? walk(path.join(d, e.name)) : e.name.endsWith('.dart') ? [path.join(d, e.name)] : []));
for (const f of walk(path.join(ROOT, 'packages/design_system/lib/src')).filter((f) => !/[\\/]tokens[\\/]/.test(f))) {
  const rel = path.relative(ROOT, f).replace(/\\/g, '/');
  for (const m of fs.readFileSync(f, 'utf8').matchAll(/^import '[^']*tokens\/generated\/((mission|shop|games|home|player_profile|settings|auth|account|game_details|html_journey)[a-z_]*)\.g\.dart';/gm)) dsCoupling.push({ file: rel, importsToken: m[1], domain: m[2], rule: 'L1 component depends on a feature-named generated token file (F-003)' });
}
const dsExports = fs.readFileSync(path.join(ROOT, 'packages/design_system/lib/design_system.dart'), 'utf8').split('\n').filter((l) => /^export 'src\/tokens\/generated\/(mission|shop|games|home|player_profile|settings|auth|account|game_details|html_journey)/.test(l)).map((l) => l.replace(/^export '|';$/g, ''));

// ---------- identity across all code ----------
const idFileKeys = {};
for (const f of walk(path.join(ROOT, 'lib')).concat(walk(path.join(ROOT, 'packages/design_system/lib')))) {
  for (const m of fs.readFileSync(f, 'utf8').matchAll(/fileKey["']?\s*[:=]\s*["']([A-Za-z0-9]{10,})["']/g)) { const k = m[1]; const o = idFileKeys[k] = idFileKeys[k] || { fileKey: k, occurrences: 0, files: new Set() }; o.occurrences++; o.files.add(path.relative(ROOT, f).replace(/\\/g, '/')); }
}
const idKeys = Object.values(idFileKeys).map((o) => ({ fileKey: o.fileKey, isMaster: o.fileKey === FILEKEY_MASTER, occurrences: o.occurrences, files: o.files.size, sampleFiles: [...o.files].slice(0, 5).join(' ') }));

// ---------- hidden / inline patterns ----------
const PAT = [
  ['HP-01', 'Tour-Tip / Tour On / Navigator Buttons', 'Figma frame (260 screens), not a component', /Tour|Tip|Coach/],
  ['HP-02', 'Modal Frame / Sheet', 'Figma frame (55 + Sheet), not a component', /Sheet|Modal|Dialog/],
  ['HP-03', 'Check Box / Filter Check Boxes', 'Figma frame (46), not a component', /Check/],
  ['HP-04', 'Search Box', 'Figma frame (26), not a component', /Search/],
  ['HP-05', 'Category Card', 'Figma frame (74), not a component', /Categor/],
  ['HP-06', 'Pagination / Indicator', 'Figma frame (151); Pager Dots FIG-151 exists', /Pager|Pagina|Dots|Indicator/],
  ['HP-07', 'Campaign Banner', 'Figma frame (47), not a component', /Banner|Promo/],
  ['HP-08', 'Avatar', 'Figma frame (78), not a component', /Avatar|Initials/],
  ['HP-09', 'Laurel / Rate (rating)', 'Figma frames, not components', /Laurel|Rate|Rating|Star/],
  ['HP-10', 'Reward pill (48×22 r12) / coin value', 'Figma frame; Price Tag FIG-029/030 overlaps', /Reward|Pill|Coin|Points/],
  ['HP-11', 'Receipt Machine', 'Figma frame, not a component', /Receipt/],
  ['HP-12', 'Status timeline / status chip', 'Figma frame, not a component', /Timeline|Status/],
  ['HP-13', 'Filter Tabs (Chips)', 'Figma frame of 6 Chip instances', /Filter/],
  ['HP-14', 'Games Slider / Reel pager', 'Figma frame, not a component', /Slider|Carousel|Reel/],
  ['HP-15', 'Section error / empty / load failure', 'No Figma design (behaviour gap)', /Empty|Failure|Error|Offline/],
  ['HP-16', 'Sheet host / surface', 'Overlaps HP-02', /SheetHost|SheetSurface/],
];
const hidden = [];
for (const u of A.unmapped) for (const [id, name, figma, re] of PAT) if (re.test(u.name)) hidden.push({ patternId: id, pattern: name, figmaStatus: figma, class: u.name, file: u.file, line: u.line, layer: u.layer, productCallSites: u.uses, children: u.children.join(' '), primitives: u.prims.join(' ') });
const hiddenSummary = PAT.map(([id, name, figma]) => { const rows = hidden.filter((h) => h.patternId === id); return { patternId: id, pattern: name, figmaStatus: figma, classes: rows.length, layers: [...new Set(rows.map((r) => r.layer))].join(' '), callSites: rows.reduce((s, r) => s + r.productCallSites, 0) }; });

// ---------- duplicates (4 levels, no double count) ----------
const dupRows = A.dup.map((d) => ({ dupId: d.dupId, level: 'SUBTREE_LAYOUT', size: d.size, depth: d.depth, occurrences: d.occurrences, files: d.files, layers: d.layers, crossFeature: d.crossFeature, skeleton: d.skeleton, sites: d.sites.join(' ; ') }));
const famParallel = fams.map((f) => ({ familyId: f.familyId, family: f.family, fullParallel: f.parallelImplementations }));
const innerDup = A.inner.filter((r) => /REBUILT/.test(r.status));
const tokenDup = dsCoupling.length;

// ---------- migration targets ----------
const mig = [];
for (const c of comps) for (const i of c.implementations.filter((x) => x.action === 'MERGE_INTO_CANONICAL')) for (const u of usesByImpl[i.implId] || []) mig.push({ figId: c.figId, component: c.name, family: c.family, from: `${i.implId} ${i.name}`, to: c.canonical, targetLevel: c.targetLevel, useFile: u.file, useLine: u.line, feature: u.feature, parent: `${u.parentClass}.${u.parentMember}`, rawValueArgs: u.rawValueArgs, risk: c.regressionRisk });
for (const r of A.inner.filter((x) => /REBUILT|NON_CANONICAL/.test(x.status) && x.canonicalChild)) mig.push({ figId: r.parentFig, component: `${r.parent} > ${r.child}`, family: famOf[r.parentFig], from: `${r.parentImpl} ${r.parentClass} (inner ${r.status})`, to: r.canonicalChild, targetLevel: '', useFile: (impById[r.parentImpl] || {}).file, useLine: (impById[r.parentImpl] || {}).line, feature: '', parent: r.via, rawValueArgs: '', risk: 'MEDIUM' });
mig.forEach((m, i) => { m.migId = 'MIG-' + String(i + 1).padStart(3, '0'); });

// ---------- class edges ----------
const edgeRows = []; for (const [k, m] of Object.entries(A.edges)) for (const [c, n] of Object.entries(m)) edgeRows.push({ from: k.split('@')[0], fromFile: k.split('@')[1], to: c.split('@')[0], toFile: c.split('@')[1], calls: n });
const layerOf = (f) => (f.startsWith('packages/design_system/') ? 'L1' : f.startsWith('lib/shared/widgets/') ? 'L2' : f.startsWith('lib/features/') ? 'Local:' + f.split('/')[2] : f.startsWith('lib/shared/') ? 'shared/other' : f.startsWith('lib/app/') ? 'App' : 'other');
for (const e of edgeRows) { e.fromLayer = layerOf(e.fromFile); e.toLayer = layerOf(e.toFile); }
const crossEdges = edgeRows.filter((e) => (e.fromLayer === 'L1' && e.toLayer !== 'L1') || (e.fromLayer === 'L2' && e.toLayer.startsWith('Local')) || (e.fromLayer.startsWith('Local') && e.toLayer.startsWith('Local') && e.fromLayer !== e.toLayer));
const layerViol = [
  ...A.viol.map((v) => ({ kind: 'IMPORT', file: v.file, from: v.from, to: v.to, detail: v.import, rule: v.rule })),
  ...crossEdges.map((e) => ({ kind: 'WIDGET_EDGE', file: e.fromFile, from: e.fromLayer, to: e.toLayer, detail: `${e.from} → ${e.to} (${e.toFile})`, rule: e.fromLayer === 'L1' ? 'L1->L2/Local' : e.fromLayer === 'L2' ? 'L2->Local' : 'Local->other feature' })),
  ...dsCoupling.map((d) => ({ kind: 'TOKEN_COUPLING', file: d.file, from: 'L1', to: 'feature tokens:' + d.domain, detail: d.importsToken, rule: d.rule })),
];

// ---------- token / raw per implementation ----------
const tokenRows = impRows.map((r) => ({ implId: r.implId, name: r.name, file: r.file, level: levelCode(r.level), tokenRefs: r.tokenRefs, rawVisuals: r.rawVisuals, otherVisuals: r.otherVisuals, tokenShare: r.tokenRefs + r.rawVisuals ? (r.tokenRefs / (r.tokenRefs + r.rawVisuals)).toFixed(2) : '', rawSamples: r.rawSamples }));

// ---------- revalidation table ----------
const reval = comps.map((c) => ({ figId: c.figId, component: c.name, page: c.page, phase1Status: c.phase1Status, finalStatus: c.status, bucket: c.bucket, changed: c.statusChanged, absenceReason: c.absenceReason, confidence: c.confidence, evidence: c.revalidation }));

// ---------- write ----------
const counts = {
  components: comps.length, variants: comps.reduce((s, c) => s + Number(c.variantCount), 0), families: fams.length,
  buckets: comps.reduce((o, c) => (o[c.bucket] = (o[c.bucket] || 0) + 1, o), {}),
  phase1Buckets: reg1.reduce((o, c) => (o[bucket(c.primaryStatus)] = (o[bucket(c.primaryStatus)] || 0) + 1, o), {}),
  implementations: impRows.length, implsStillPresent: impRows.filter((r) => r.stillPresent).length,
  independentImplementations: impRows.filter((r) => /primary|parallel/.test(r.roleKinds)).length,
  parallelImplementations: impRows.filter((r) => /parallel/.test(r.roleKinds)).length,
  productUses: use1.filter((u) => !u.testOrViewer).length, uses: use1.length,
  identity: impRows.reduce((o, r) => (o[r.identityStatus] = (o[r.identityStatus] || 0) + 1, o), {}),
  innerRows: A.inner.length, inner: A.inner.reduce((o, r) => (o[r.status] = (o[r.status] || 0) + 1, o), {}),
  duplicateSubtreeGroups: dupRows.length, duplicateCrossFeature: dupRows.filter((d) => d.crossFeature).length, innerRebuiltDuplicates: innerDup.length,
  dsTokenCoupling: tokenDup, dsFeatureTokenExports: dsExports.length, layerViolations: layerViol.reduce((o, v) => (o[v.rule] = (o[v.rule] || 0) + 1, o), {}),
  hiddenPatternClasses: hidden.length, unmappedWidgetClasses: A.unmapped.length, unmappedReused2: A.unmapped.filter((u) => u.uses >= 2).length,
  migrationTargets: mig.length, codeIdentityFileKeys: idKeys, ast: A.counts,
};
fs.writeFileSync(path.join(D, 'component-master-registry.json'), JSON.stringify({
  generated: new Date().toISOString(), figmaFile: FILEKEY_MASTER, codeHead: process.env.HEAD || '', source: 'Phase 1.5 final audit (read-only)',
  levelRules: 'Owner-approved L1/L2/Local (2026-12-06): L1=packages/design_system domain-free; L2=lib/shared/widgets product compositions; Local=lib/features/<f>.',
  counts, families: fams, components: comps, dsFeatureTokenExports: dsExports,
}, null, 1));
const n = {};
n.families = writeCsv('families.csv', fams);
n.reval = writeCsv('revalidation.csv', reval);
n.impl = writeCsv('implementation-registry-final.csv', impRows);
n.inner = writeCsv('inner-part-coverage.csv', A.inner.map((r) => ({ parentFig: r.parentFig, parent: r.parent, child: r.child, childFig: r.childFig || '', parentImpl: r.parentImpl || '', parentClass: r.parentClass || '', role: r.role || '', status: r.status, via: r.via || '', canonicalChild: r.canonicalChild || '' })));
n.dup = writeCsv('duplicate-subtrees.csv', dupRows);
n.hidden = writeCsv('hidden-patterns.csv', hidden);
n.hiddenSum = writeCsv('hidden-pattern-summary.csv', hiddenSummary);
n.viol = writeCsv('layer-violations.csv', layerViol);
n.idkeys = writeCsv('identity-filekeys.csv', idKeys);
n.tokens = writeCsv('token-usage-by-implementation.csv', tokenRows);
n.edges = writeCsv('class-dependency-edges.csv', edgeRows);
n.mig = writeCsv('migration-targets.csv', mig, ['migId', 'figId', 'component', 'family', 'from', 'to', 'targetLevel', 'useFile', 'useLine', 'feature', 'parent', 'rawValueArgs', 'risk']);
n.levels = writeCsv('target-levels.csv', comps.map((c) => ({ figId: c.figId, component: c.name, family: c.family, status: c.status, currentLevels: c.currentLevels.join(' '), targetLevel: c.targetLevel, why: c.targetWhy, canonical: c.canonical, parallelCount: c.parallelCount, migrationCallSites: c.migrationCallSites, risk: c.regressionRisk, figmaSections: Object.keys(c.figmaSections).join(' '), codeFeatures: c.codeFeatures.join(' ') })));
n.unmapped = writeCsv('unmapped-widget-classes.csv', A.unmapped.map((u) => ({ name: u.name, file: u.file, line: u.line, layer: u.layer, productCallSites: u.uses, lines: u.size, children: u.children.join(' '), primitives: u.prims.join(' ') })));
fs.writeFileSync(path.join(M, 'evidence/build-final-stats.json'), JSON.stringify({ counts, written: n }, null, 1));
console.log(JSON.stringify({ counts: { ...counts, codeIdentityFileKeys: idKeys.map((k) => `${k.fileKey}:${k.occurrences}/${k.files}`) }, written: n }, null, 1));
