// Builds the machine-readable registries in ../../data from the evidence sources.
// Usage (from repo root): node docs/design-system/component-fidelity-audit/evidence/scripts/build.js
// Read-only for the product: it writes only inside the audit folder.
const fs = require('fs');
const path = require('path');
const AUDIT = path.resolve(__dirname, '..', '..');
const DATA = path.join(AUDIT, 'data');
fs.mkdirSync(DATA, { recursive: true });
const FK = '7P9rKyX2Qketzjwwah4peT';
const sets = require('./figma_sets.js');
const mapping = require('./mapping.js');
const findings = require('./findings.js');
const scan = JSON.parse(fs.readFileSync(path.join(AUDIT, 'evidence', 'flutter-static-scan.json'), 'utf8'));

const csvCell = (v) => {
  const s = Array.isArray(v) ? v.join(' | ') : v === undefined || v === null ? '' : String(v);
  return /[",\n]/.test(s) ? '"' + s.replace(/"/g, '""') + '"' : s;
};
const writeCsv = (name, rows, cols) => {
  const out = [cols.join(',')].concat(rows.map((r) => cols.map((c) => csvCell(r[c])).join(',')));
  fs.writeFileSync(path.join(DATA, name), '﻿' + out.join('\n') + '\n', 'utf8');
};
const writeJson = (name, obj) => fs.writeFileSync(path.join(DATA, name), JSON.stringify(obj, null, 1) + '\n', 'utf8');
const link = (id) => `https://www.figma.com/design/${FK}/?node-id=${id.replace(':', '-')}`;

// ---------- Figma inventory ----------
const figma = sets.map((r, i) => {
  const [pageId, pageName, setId, setName, variantCount, axes, props, size] = r;
  return {
    figmaComponentId: 'FIG-' + String(i + 1).padStart(3, '0'),
    pageId, pageName: pageName.trim(), setId, setName, kind: axes && axes !== '-' ? 'COMPONENT_SET' : 'COMPONENT',
    variantCount, axes, nonVariantProps: props, firstVariantSize: size, link: link(setId),
  };
});

// ---------- Flutter inventory ----------
const levelOf = (w) => {
  if (w.layer === 'DS(package)') return 'Global L1';
  if (w.layer === 'shared/widgets') return 'Global L2';
  if (w.layer.startsWith('feature:')) return /\/widgets\//.test(w.file) ? 'Local (widget)' : 'Local (screen/other)';
  if (w.layer === 'viewer') return 'Viewer (dev)';
  return w.layer;
};
const flutterNameToFigma = {};
for (const [setId, m] of Object.entries(mapping)) for (const n of m.f || []) (flutterNameToFigma[n] = flutterNameToFigma[n] || []).push(setId);
const flutter = scan.widgets.map((w, i) => ({
  flutterComponentId: 'FLT-' + String(i + 1).padStart(4, '0'),
  className: w.name, baseClass: w.base, file: w.file, line: w.line, private: w.private,
  layer: w.layer, level: levelOf(w),
  productUses: w.private ? null : w.uses, privateInFileUses: w.private ? w.uses : null,
  consumerLayers: w.consumers || [], usedFiles: w.usedFiles ?? null, viewerUses: w.viewerUses ?? null,
  fileHasIdentity: w.fileHasIdentity,
  mappedFigmaSets: flutterNameToFigma[w.name] || [],
}));

// ---------- Mapping ----------
const map = figma.map((s) => {
  const m = mapping[s.setId] || { f: [], ev: 'NONE', doc: '', st: ['UNVERIFIED'], fd: [] };
  const st = new Set(m.st);
  if (m.ev !== 'NODE_ID_IN_CODE') st.add('UNVERIFIED');
  return {
    figmaComponentId: s.figmaComponentId, pageName: s.pageName, setId: s.setId, setName: s.setName, variantCount: s.variantCount,
    flutterCandidates: m.f, evidence: m.ev, doc: m.doc, primaryStatus: m.st[0] || 'UNVERIFIED', statuses: [...st], findings: m.fd, link: s.link,
  };
});

// ---------- Findings ----------
const fcols = ['id', 'sev', 'scope', 'cat', 'title', 'comp', 'family', 'level', 'figma', 'link', 'flutter', 'cls', 'doc', 'expected', 'actual', 'diff', 'variants', 'states', 'pages', 'root', 'evidence', 'verify', 'fix', 'deps', 'risk', 'conf'];
const ids = new Set(findings.map((f) => f.id));
const dangling = [...new Set(map.flatMap((m) => m.findings))].filter((x) => !ids.has(x));
if (dangling.length) throw new Error('Mapping references undefined findings: ' + dangling.join(','));

// ---------- Statistics ----------
const count = (arr, key) => arr.reduce((a, x) => { const k = typeof key === 'function' ? key(x) : x[key]; a[k] = (a[k] || 0) + 1; return a; }, {});
const pub = flutter.filter((w) => !w.private);
const stats = {
  generatedAt: new Date().toISOString(),
  figma: {
    fileKey: FK, pagesInScope: new Set(figma.map((s) => s.pageId)).size,
    mainComponentsTotal: figma.length,
    componentSets: figma.filter((s) => s.kind === 'COMPONENT_SET').length,
    standaloneComponents: figma.filter((s) => s.kind === 'COMPONENT').length,
    variantsTotal: figma.reduce((a, s) => a + s.variantCount, 0),
    byPage: Object.fromEntries(Object.entries(count(figma, 'pageName')).sort((a, b) => b[1] - a[1])),
  },
  mapping: {
    denominator: map.length,
    byEvidence: count(map, 'evidence'),
    byPrimaryStatus: count(map, 'primaryStatus'),
    statusOccurrences: map.flatMap((m) => m.statuses).reduce((a, s) => ((a[s] = (a[s] || 0) + 1), a), {}),
    variantsInMissingSets: map.filter((m) => m.primaryStatus === 'MISSING_IN_FLUTTER').reduce((a, m) => a + m.variantCount, 0),
  },
  flutter: {
    dartFilesScanned: scan.fileCount, widgetClassesTotal: flutter.length,
    publicWidgets: pub.length, privateWidgets: flutter.length - pub.length,
    publicByLevel: count(pub, 'level'),
    publicUnusedInProduct: count(pub.filter((w) => w.productUses === 0 && w.level !== 'Viewer (dev)'), 'level'),
    publicWithoutIdentityInFile: count(pub.filter((w) => !w.fileHasIdentity && w.level !== 'Viewer (dev)'), 'level'),
    sharedWithSingleConsumerLayer: pub.filter((w) => w.level === 'Global L2' && w.consumerLayers.filter((c) => c.startsWith('feature:')).length === 1 && !w.consumerLayers.includes('shared/widgets')).map((w) => w.className),
  },
  patternScan: Object.fromEntries(Object.entries(scan.scan).map(([k, v]) => [k, { total: v.total, files: v.fileCount, byLayer: v.byLayer }])),
  findings: { total: findings.length, bySeverity: count(findings, 'sev'), byScope: count(findings, 'scope'), byConfidence: count(findings, 'conf') },
};

writeJson('figma-component-inventory.json', figma);
writeCsv('figma-component-inventory.csv', figma, Object.keys(figma[0]));
writeJson('flutter-component-inventory.json', flutter);
writeCsv('flutter-component-inventory.csv', flutter, Object.keys(flutter[0]));
writeJson('component-mapping.json', map);
writeCsv('component-mapping.csv', map, Object.keys(map[0]));
writeJson('findings-registry.json', findings);
writeCsv('findings-registry.csv', findings, fcols);
writeJson('statistics.json', stats);
console.log(JSON.stringify(stats, null, 1));
