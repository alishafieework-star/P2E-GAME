// Builds the Phase-1 data files from: figma-detail.js, adjudication.js, discovery-candidates.json, path-c-bridge.json,
// doc-comment-and-contract-hits.json and the AST scan. Read-only for everything outside the mission folder.
// Usage: node build.js <repoRoot> <ast.json>
const fs = require('fs');
const path = require('path');
const [root, astPath] = process.argv.slice(2);
const M = path.join(root, 'docs/design-system/component-reconciliation-phase-1');
const figma = require('../figma-detail.js');
const adj = require('./adjudication.js');
const disc = require('../discovery-candidates.json');
const docHits = require('../doc-comment-and-contract-hits.json');
const ast = JSON.parse(fs.readFileSync(astPath, 'utf8'));
const files = ast.files.filter((f) => !f.generated);
const srcCache = {};
const src = (f) => (srcCache[f] ??= fs.readFileSync(path.join(root, f), 'utf8').split('\n'));

// ---------- class index ----------
const classes = {};
for (const f of files) for (const c of f.classes) if (!c.isEnum) (classes[c.name] ??= []).push({ ...c, file: f.file, layer: f.layer });
const helpers = {};
for (const f of files) for (const h of f.helpers) helpers[`${h.class}#${h.name}`] = { ...h, file: f.file, layer: f.layer };
const callsBy = {}; // callee -> [{file,line,inClass,inMember,args}]
for (const f of files) for (const c of f.calls) (callsBy[c.callee] ??= []).push({ ...c, file: f.file, layer: f.layer });

function level(file, name) {
  const priv = name.startsWith('_');
  if (file.startsWith('packages/design_system/lib/src/')) return priv ? 'L1-private' : 'L1 (DS package)';
  if (file.startsWith('lib/shared/widgets/')) return priv ? 'L2-private' : 'L2 (shared/widgets)';
  if (file.startsWith('lib/features/')) {
    const feat = file.split('/')[2];
    const inWidgets = /\/presentation\/(.+\/)?widgets\//.test(file);
    return `${priv ? 'Private' : inWidgets ? 'Local' : 'Screen-local'} (${feat})`;
  }
  if (file.startsWith('lib/app/')) return 'App';
  return 'Other';
}

function resolve(ref) {
  const [spec, role = 'primary'] = ref.split('|');
  if (spec.startsWith('inline:')) {
    const [, file, line] = spec.match(/^inline:(.+):(\d+)$/);
    return [{ name: `inline@${path.basename(file)}:${line}`, kind: 'inline', file, line: +line, endLine: +line, layer: 'inline', role }];
  }
  if (spec.includes('#')) {
    const [cls, m] = spec.split('#');
    const h = Object.values(helpers).find((x) => x.name === m && (x.class === cls || cls === 'AccountDestinationScreen' || cls === 'AccountFollowups'));
    if (h) return [{ name: `${h.class}.${m}`, kind: 'helper', file: h.file, line: h.line, endLine: h.line + h.lines - 1, layer: h.layer, role }];
    return [{ name: spec, kind: 'helper', file: '?', line: 0, endLine: 0, layer: '?', role, unresolved: true }];
  }
  const [cname, frag] = spec.split('@');
  const cs = (classes[cname] || []).filter((c) => !frag || c.file.includes(frag));
  if (!cs.length) return [{ name: spec, kind: 'class', file: '?', line: 0, endLine: 0, layer: '?', role, unresolved: true }];
  return cs.map((c) => ({ name: cname, kind: c.name.startsWith('_') ? 'private-class' : (c.super === 'CustomPainter' ? 'painter' : 'class'), file: c.file, line: c.line, endLine: c.endLine, layer: c.layer, role, super: c.super }));
}

// ---------- token / raw value audit per implementation ----------
const RAW = {
  rawColor: /\bColor\(0x|\bColors\.|Color\.fromARGB|Color\.fromRGBO/g,
  rawEdgeInsets: /EdgeInsets(?:Directional)?\.(?:all|only|symmetric|fromLTRB|fromSTEB)\(\s*(?:[a-z]+:\s*)?\d/g,
  rawRadius: /(?:Radius|BorderRadius(?:Directional)?)\.circular\(\s*\d/g,
  rawFontSize: /fontSize:\s*\d/g,
  rawDuration: /Duration\((?:milliseconds|seconds):\s*\d/g,
  rawSizedBox: /SizedBox\((?:width|height):\s*\d/g,
  physical: /EdgeInsets\.(?:only|fromLTRB)|Alignment\.(?:centerLeft|centerRight|topLeft|topRight|bottomLeft|bottomRight)|TextAlign\.(?:left|right)|\bPositioned\(/g,
};
function tokenAudit(file, a, b) {
  if (file === '?' || !a) return null;
  const lines = src(file).slice(a - 1, b);
  const t = lines.join('\n');
  const out = {};
  for (const [k, re] of Object.entries(RAW)) out[k] = (t.match(re) || []).length;
  out.overrideTags = (t.match(/OVERRIDE\(O-\d+\)/g) || []).length;
  out.physicalTags = (t.match(/PHYSICAL:/g) || []).length;
  out.tokenRefs = (t.match(/\b_T(?:okens)?\.[a-zA-Z]|SkinTheme|ThemedRole|ThemedPaint|\.color\('|AppSpacing|AppRadius|textTheme\.|Spec\.|Tokens\./g) || []).length;
  const whole = src(file).join(String.fromCharCode(10));
  out.localTokenConsts = (whole.match(/static const (?:double|int|Duration|Color|EdgeInsets\w*)\s+\w+\s*=\s*[^;]*\d/g) || []).length;
  out.roleStrings = [...new Set((t.match(/['"](?:Surface|On Surface|Outline|Primary|Base Color|Supporting Colors?|Status)[^'"]{0,40}['"]/g) || []))].slice(0, 6).join(' ; ');
  return out;
}

// ---------- identity per implementation ----------
function identityMechanism(t) {
  const m = [];
  if (/ElementIdentity\(/.test(t)) m.push('ElementIdentity');
  if (/UiIdentityScope/.test(t)) m.push('UiIdentityScope');
  if (/\bthis\.elementId\b|final String\??\s+elementId/.test(t)) m.push('elementId-param');
  if (/elementId:/.test(t)) m.push('elementId-arg');
  if (/componentId:/.test(t)) m.push('componentId');
  if (/designRef|DesignRef|nodeId:/.test(t)) m.push('designRef');
  return m.join('+') || 'none-in-class';
}
function identityOf(file, a, b, name) {
  const f = files.find((x) => x.file === file);
  if (!f) return { elementIds: [], componentIds: [] };
  const inRange = f.elementIds.filter((e) => e.line >= a && e.line <= b);
  return {
    elementIds: [...new Set(inRange.filter((e) => e.key === 'elementId').map((e) => e.value))].slice(0, 6),
    componentIds: [...new Set(inRange.filter((e) => e.key === 'componentId').map((e) => e.value))].slice(0, 6),
    designRefs: [...new Set(f.nodeRefs.filter((r) => r.line >= a && r.line <= b).map((r) => r.value))].slice(0, 6),
    identityMechanism: identityMechanism(src(file).slice(a - 1, b).join(String.fromCharCode(10))),
  };
}

// ---------- assemble ----------
const figIdBySet = Object.fromEntries(disc.map((d) => [d.setId, d.figId]));
const registry = [];
const recon = [];
const variantRows = [];
const implRows = new Map();
const usageRows = [];
const depEdges = [];
const statusCount = {};
const STATUS = { DS: 'EXISTS_AS_DS_COMPONENT', SH: 'EXISTS_AS_SHARED_COMPONENT', LOC: 'EXISTS_AS_LOCAL_COMPONENT', PRIV: 'EXISTS_AS_PRIVATE_WIDGET', INL: 'EXISTS_INLINE', HLP: 'EXISTS_AS_HELPER', COMP: 'EXISTS_AS_COMPOSITION', EMB: 'EXISTS_EMBEDDED', PART: 'EXISTS_PARTIALLY', MULTI: 'MULTIPLE_IMPLEMENTATIONS', CAND: 'CANDIDATE_UNVERIFIED', NF: 'NOT_FOUND_AFTER_DEEP_SEARCH', NIY: 'NOT_IMPLEMENTED_YET', OOS: 'OUT_OF_CURRENT_BUILD_SCOPE' };
const nameToFig = {};

for (const comp of figma) {
  const figId = figIdBySet[comp.id];
  const a = adj[figId];
  if (!a) throw new Error(`no adjudication for ${figId} ${comp.name}`);
  const d = disc.find((x) => x.figId === figId);
  const impls = a.im.flatMap(resolve);
  for (const s of a.st) statusCount[STATUS[s]] = (statusCount[STATUS[s]] || 0) + 1;
  const primary = impls.find((i) => i.role === 'primary') || impls[0] || null;
  for (const i of impls) {
    const key = `${i.name}@${i.file}:${i.line}`;
    if (!implRows.has(key)) {
      const ta = tokenAudit(i.file, i.line, i.endLine);
      const id = identityOf(i.file, i.line, i.endLine, i.name);
      const uses = (callsBy[i.name.split('.').pop()] || []).filter((c) => !(c.file === i.file && c.line >= i.line && c.line <= i.endLine) && (!i.name.startsWith('_') || c.file === i.file));
      implRows.set(key, { implId: `IMP-${String(implRows.size + 1).padStart(3, '0')}`, ...i, level: i.file === '?' ? '?' : level(i.file, i.name.split('.')[0]), figIds: [], roles: [], tokens: ta, identity: id, useCount: i.kind === 'class' || i.kind === 'private-class' ? uses.length : null, productUses: uses.filter((u) => u.layer !== 'viewer').length, viewerUses: uses.filter((u) => u.layer === 'viewer').length, uses });
    }
    const r = implRows.get(key);
    r.figIds.push(figId); r.roles.push(`${figId}:${i.role}`);
    (nameToFig[i.name] ??= new Set()).add(figId);
  }
  // variants
  const axes = [];
  const variants = comp.v.map((v) => {
    const [vid, ...rest] = v.split('=');
    const propsStr = rest.join('=');
    const props = {};
    if (propsStr !== '(standalone)') for (const p of propsStr.split(',')) { const [k, val] = p.split('='); props[k] = val; if (!axes.includes(k)) axes.push(k); }
    return { variantId: vid, props };
  });
  const implemented = !a.st.every((s) => ['NF', 'NIY', 'OOS'].includes(s));
  for (const v of variants) {
    const perAxis = {};
    let worst = implemented ? (a.conf === 'LOW' ? 'CANDIDATE_ONLY' : 'SUPPORTED_UNVERIFIED') : 'NOT_COVERED';
    if (!implemented) worst = a.st.includes('NIY') ? 'NOT_COVERED_NOT_IMPLEMENTED_YET' : 'NOT_COVERED_NOT_FOUND';
    for (const [k, val] of Object.entries(v.props)) {
      let st;
      if (k === 'Language') st = !implemented ? 'NOT_COVERED' : val === 'EN' ? 'EN_LTR_DEFAULT' : 'FA_RTL_VIA_DIRECTIONALITY_UNVERIFIED';
      else {
        const ax = a.cov[k] || a.cov['*'];
        st = ax ? (ax[val] || ax['*'] || 'SUPPORTED_UNVERIFIED') : (implemented ? 'SUPPORTED_UNVERIFIED' : 'NOT_COVERED');
      }
      perAxis[k] = st;
    }
    const sts = Object.values(perAxis);
    if (implemented && sts.some((s) => /NOT_COVERED|NOT_IN_ENUM|NOT_IN_DS/.test(s))) worst = 'PARTIALLY_COVERED_OR_GAP';
    else if (implemented && sts.some((s) => /LOCAL_ONLY|OTHER_WIDGET|RASTER_ONLY|LABEL_DIFFERS|DATA_ONLY/.test(s))) worst = 'COVERED_ELSEWHERE_OR_DIFFERENT';
    else if (implemented && sts.length && sts.every((s) => /BY_ENUM|BY_DATA|CONTINUOUS|EN_LTR|VIA_THEME|FA_RTL/.test(s)) && sts.some((s) => /BY_ENUM|BY_DATA|CONTINUOUS/.test(s))) worst = 'MECHANISM_EXISTS_UNRENDERED';
    variantRows.push({ figId, component: comp.name, variantId: v.variantId, props: propsStr(v.props), axisCoverage: Object.entries(perAxis).map(([k, s]) => `${k}=${s}`).join(' ; '), coverage: worst, primaryImpl: primary ? primary.name : '', verification: 'UNVERIFIED_NO_RENDER' });
  }
  function propsStr(p) { return Object.entries(p).map(([k, v]) => `${k}=${v}`).join(','); }
  const nested = Object.entries(comp.nested).filter(([n]) => !['Fill', 'Outline'].includes(n));
  for (const [n, c] of nested) depEdges.push({ from: figId, fromName: comp.name, to: n, count: c, source: 'figma-nested' });
  const rec = {
    figId, page: comp.page.replace(/^- /, ''), setId: comp.id, name: comp.name, kind: comp.v[0].includes('(standalone)') ? 'COMPONENT' : 'COMPONENT_SET',
    variantCount: comp.v.length, axes: axes.join('|') || '-', size: `${comp.w}x${comp.h}`, layout: comp.layout,
    nestedDS: nested.map(([n, c]) => `${n}×${c}`).join(' ; '), iconInstances: (comp.nested.Fill || 0) + (comp.nested.Outline || 0),
    sampleTexts: comp.texts.join(' | '),
    link: `https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=${comp.id.replace(':', '-')}`,
    statuses: a.st.map((s) => STATUS[s]), primaryStatus: STATUS[a.st[0]], mappingType: a.map, mappingConfidence: a.conf, visualVerification: a.vis,
    evidence: a.ev, implementations: impls.map((i) => `${i.name} [${i.role}] ${i.file}:${i.line}`), note: a.note,
    contracts: (docHits[comp.id] || {}).contracts || [], docCommentHits: (docHits[comp.id] || {}).code || [],
    previous: d.prev, levelsPhysical: [...new Set(impls.map((i) => (i.file === '?' ? '?' : level(i.file, i.name.split('.')[0]))))],
    searchLog: { classTokens: d.signals.classes.length, helpers: d.signals.helpers.length, arbKeys: d.signals.arb.length, literals: d.signals.literals.length, elementIds: d.signals.elementIds.length, nodeIdsInDart: d.signals.nodeIds.length },
  };
  registry.push(rec);
  recon.push(rec);
}

// usage rows + flutter dependency edges
const mappedNames = new Set(Object.keys(nameToFig));
for (const r of implRows.values()) {
  if (!r.uses) continue;
  for (const u of r.uses) {
    const feat = u.file.startsWith('lib/features/') ? u.file.split('/')[2] : u.layer;
    const screen = path.basename(u.file, '.dart');
    const params = Object.entries(u.args || {}).filter(([k]) => !['key', 'child', 'children', 'onPressed', 'onTap', 'onChanged'].includes(k)).map(([k, v]) => `${k}=${v}`).join(' ; ').slice(0, 300);
    const rawArgs = Object.values(u.args || {}).filter((v) => /Color\(0x|Colors\.|^\d+(\.\d+)?$|EdgeInsets\.\w+\(\d|fontSize/.test(v)).length;
    usageRows.push({ implId: r.implId, impl: r.name, figIds: [...new Set(r.figIds)].join(' '), feature: feat, screenFile: screen, file: u.file, line: u.line, parentClass: u.inClass || '', parentMember: u.inMember || '', ctor: u.ctor || '', params, rawValueArgs: rawArgs, implLevel: r.level, testOrViewer: u.layer === 'viewer' ? 'viewer' : '' });
    if (u.inClass && mappedNames.has(u.inClass) && u.inClass !== r.name) depEdges.push({ from: u.inClass, fromName: u.inClass, to: r.name, count: 1, source: 'flutter-callsite', file: `${u.file}:${u.line}` });
  }
}

// ---------- write ----------
const csv = (rows, cols) => [cols.join(','), ...rows.map((r) => cols.map((c) => { let v = r[c]; if (Array.isArray(v)) v = v.join(' ; '); if (v && typeof v === 'object') v = JSON.stringify(v); v = v == null ? '' : String(v); return /[",\n]/.test(v) ? `"${v.replace(/"/g, '""')}"` : v; }).join(','))].join('\n');
fs.mkdirSync(path.join(M, 'data'), { recursive: true });
fs.writeFileSync(path.join(M, 'data/component-registry.json'), JSON.stringify({ source: { fileKey: '7P9rKyX2Qketzjwwah4peT', access: 'read-only use_figma, 2026-12-06', pages: 25 }, codeSnapshot: '2026-12-06T14:32+01:00 (AST rescan 15:1x)', components: registry }, null, 1));
fs.writeFileSync(path.join(M, 'data/component-reconciliation.csv'), csv(recon.map((r) => ({ ...r, statuses: r.statuses.join(' ; '), evidence: r.evidence.join(' '), implementations: r.implementations.join(' ; '), levelsPhysical: r.levelsPhysical.join(' ; '), previous: r.previous ? `${r.previous.status}/${r.previous.evidence}` : '' })), ['figId', 'page', 'name', 'setId', 'kind', 'variantCount', 'axes', 'primaryStatus', 'statuses', 'mappingType', 'mappingConfidence', 'visualVerification', 'evidence', 'implementations', 'levelsPhysical', 'previous', 'note', 'link']));
fs.writeFileSync(path.join(M, 'data/variant-coverage.csv'), csv(variantRows, ['figId', 'component', 'variantId', 'props', 'coverage', 'axisCoverage', 'primaryImpl', 'verification']));
const implArr = [...implRows.values()];
fs.writeFileSync(path.join(M, 'data/implementation-registry.csv'), csv(implArr.map((r) => ({ ...r, figIds: [...new Set(r.figIds)].join(' '), roles: r.roles.join(' '), elementIds: r.identity.elementIds.join(' ; '), componentIds: r.identity.componentIds.join(' ; '), designRefs: (r.identity.designRefs || []).join(' ; '), identityMechanism: r.identity.identityMechanism, ...(r.tokens || {}) })), ['implId', 'name', 'kind', 'file', 'line', 'endLine', 'level', 'super', 'figIds', 'roles', 'useCount', 'productUses', 'viewerUses', 'identityMechanism', 'elementIds', 'componentIds', 'designRefs', 'localTokenConsts', 'tokenRefs', 'rawColor', 'rawEdgeInsets', 'rawRadius', 'rawFontSize', 'rawDuration', 'rawSizedBox', 'physical', 'overrideTags', 'physicalTags', 'roleStrings', 'unresolved']));
fs.writeFileSync(path.join(M, 'data/component-usage.csv'), csv(usageRows, ['implId', 'impl', 'figIds', 'feature', 'screenFile', 'file', 'line', 'parentClass', 'parentMember', 'ctor', 'params', 'rawValueArgs', 'implLevel', 'testOrViewer']));
fs.writeFileSync(path.join(M, 'evidence/dependency-edges.json'), JSON.stringify(depEdges, null, 1));
const stats = {
  components: registry.length, variants: variantRows.length, statusCount,
  primaryStatus: registry.reduce((m, r) => ((m[r.primaryStatus] = (m[r.primaryStatus] || 0) + 1), m), {}),
  confidence: registry.reduce((m, r) => ((m[r.mappingConfidence] = (m[r.mappingConfidence] || 0) + 1), m), {}),
  mappingType: registry.reduce((m, r) => ((m[r.mappingType] = (m[r.mappingType] || 0) + 1), m), {}),
  visual: registry.reduce((m, r) => ((m[r.visualVerification] = (m[r.visualVerification] || 0) + 1), m), {}),
  variantCoverage: variantRows.reduce((m, r) => ((m[r.coverage] = (m[r.coverage] || 0) + 1), m), {}),
  implementations: implArr.length, unresolvedImpl: implArr.filter((r) => r.unresolved).map((r) => r.name), usageRows: usageRows.length, depEdges: depEdges.length,
  multi: registry.filter((r) => r.statuses.includes('MULTIPLE_IMPLEMENTATIONS')).length,
};
fs.writeFileSync(path.join(M, 'evidence/build-stats.json'), JSON.stringify(stats, null, 1));
console.log(JSON.stringify(stats, null, 1));
