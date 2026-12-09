// Phase 1.5 analysis over the deep AST (astscan2.dart output) + Phase-1 registry + Figma evidence.
// Read-only over the repo. Writes only to <missionDir>/evidence/analysis.json (intermediate, reproducible).
// Usage: node analyze.js <ast2.json>
const fs = require('fs');
const path = require('path');
const M = path.resolve(__dirname, '../..');
const P1 = path.resolve(M, '../component-reconciliation-phase-1');
const ast = require(path.resolve(process.argv[2]));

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
const reg1 = require(path.join(P1, 'data/component-registry.json')).components;
const imp1 = parseCsv(fs.readFileSync(path.join(P1, 'data/implementation-registry.csv'), 'utf8'));
const anat = require(path.join(M, 'evidence/figma-anatomy.json')).components;

// ---------- class index ----------
const files = ast.files.filter((f) => !f.generated);
const classes = []; // {name,file,layer,super,line,endLine,isWidget,isState,stateOf}
for (const f of files) for (const c of f.classes) if (!c.isEnum) classes.push({ ...c, file: f.file, layer: f.layer });
const byName = {}; for (const c of classes) (byName[c.name] = byName[c.name] || []).push(c);
const widgetish = (c) => c && (c.isWidget || c.isState);
// map State class -> widget class (State<Foo>)
for (const c of classes) if (c.isState && c.superArgs && c.superArgs[0]) c.stateOf = c.superArgs[0].replace(/<.*/, '');
function resolve(name, fromFile) {
  const base = name.split('.')[0];
  const cands = byName[base]; if (!cands) return null;
  if (base.startsWith('_')) return cands.find((c) => c.file === fromFile) || null;
  if (cands.length === 1) return cands[0];
  return cands.find((c) => c.file === fromFile) || cands.find((c) => !c.layer.startsWith('test') && c.layer !== 'viewer') || cands[0];
}
const key = (c) => `${c.name}@${c.file}`;
// owner: State class attributed to its widget
function owner(clsName, file) {
  const c = resolve(clsName, file); if (!c) return null;
  if (c.isState && c.stateOf) { const w = resolve(c.stateOf, file); if (w) return w; }
  return c;
}

// ---------- class -> children edges ----------
const edges = new Map(); // ownerKey -> Map(childKey -> count)
const prim = new Map(); // ownerKey -> Map(flutterPrimitive -> count)
const FLUTTER = /^(Container|Row|Column|Stack|Positioned|PositionedDirectional|Padding|SizedBox|Text|RichText|TextSpan|Icon|Image|DecoratedBox|ClipRRect|ClipOval|Align|Center|Expanded|Flexible|Wrap|ListView|GridView|CustomPaint|GestureDetector|InkWell|Material|AnimatedContainer|AnimatedOpacity|AnimatedSwitcher|AnimatedBuilder|TweenAnimationBuilder|FadeTransition|SlideTransition|ScaleTransition|Opacity|LinearProgressIndicator|CircularProgressIndicator|FractionallySizedBox|LayoutBuilder|Divider|VerticalDivider|Spacer|Semantics|Transform|TextButton|ElevatedButton|FilledButton|OutlinedButton|IconButton|TextField|TextFormField|Switch|Checkbox|Radio|Chip|Card|AlertDialog|SnackBar|AppBar|BackdropFilter|ShaderMask|Hero|PageView|TabBar|Scrollbar|CustomScrollView|SliverList|SliverToBoxAdapter|ConstrainedBox|AspectRatio|FittedBox|IntrinsicHeight|IntrinsicWidth|Visibility|Offstage|IgnorePointer|AbsorbPointer|MouseRegion|Listener|Builder|StreamBuilder|FutureBuilder|ValueListenableBuilder|BoxDecoration|ShapeDecoration|LinearGradient|RadialGradient|BoxShadow|Border|BorderSide|RoundedRectangleBorder|StadiumBorder|CircleBorder|EdgeInsets|EdgeInsetsDirectional|BorderRadius|BorderRadiusDirectional|Radius|TextStyle|Duration|Color|AnimationController|CurvedAnimation|Tween|SvgPicture)$/;
for (const f of files) {
  if (f.layer === 'test' || f.layer === 'other') continue;
  for (const call of f.calls) {
    if (!call.class) continue;
    const o = owner(call.class, f.file); if (!o) continue;
    const ok = key(o);
    const base = call.callee.split('.')[0];
    const ch = resolve(base, f.file);
    if (ch && widgetish(ch) && ch !== o) {
      const ck = key(ch.isState && ch.stateOf ? (resolve(ch.stateOf, ch.file) || ch) : ch);
      if (ck === ok) continue;
      const m = edges.get(ok) || new Map(); m.set(ck, (m.get(ck) || 0) + 1); edges.set(ok, m);
    } else if (FLUTTER.test(base)) {
      const m = prim.get(ok) || new Map(); m.set(base, (m.get(base) || 0) + 1); prim.set(ok, m);
    }
  }
}
function closure(k, maxDepth = 8) {
  const seen = new Map(); const q = [[k, 0]];
  while (q.length) { const [x, d] = q.shift(); if (d >= maxDepth) continue; for (const [y] of edges.get(x) || []) if (!seen.has(y) && y !== k) { seen.set(y, d + 1); q.push([y, d + 1]); } }
  return seen; // childKey -> depth
}
function primClosure(k) { const out = new Map(); for (const x of [k, ...closure(k).keys()]) for (const [p, n] of prim.get(x) || []) out.set(p, (out.get(p) || 0) + n); return out; }

// ---------- implementation index (Phase-1 IMP ids preserved) ----------
const impByKey = {}; const impById = {};
for (const r of imp1) {
  const name = r.name.split('#')[0].split('.')[0];
  const file = r.file;
  const c = (byName[name] || []).find((x) => x.file === file) || (byName[name] || [])[0];
  const k = c ? key(c) : null;
  const rec = { implId: r.implId, name: r.name, file, kind: r.kind, level: r.level, figIds: r.figIds.split(' ').filter(Boolean), roles: r.roles, key: k, stillExists: !!c || r.kind !== 'class' };
  impById[r.implId] = rec; if (k) (impByKey[k] = impByKey[k] || []).push(rec);
}
const implsOfFig = (figId) => imp1.filter((r) => r.figIds.split(' ').includes(figId)).map((r) => impById[r.implId]);

// ---------- Figma name -> FIG ----------
const figByName = {}; for (const c of reg1) figByName[c.name.replace(/ \(Legacy\)$/, '')] = c.figId;
figByName['Wallet Card'] = 'FIG-135'; // new Wallet card (20502:113); legacy is FIG-133
const ICON_SETS = new Set(['Fill', 'Outline']);
const LIB_SETS = new Set(['Teal Coin', 'Companies Logo', 'Card Finish', 'Card Chip', 'Platform Icons', 'iPhone - Status Bar', 'My Game Mark', 'Small Fill Button - Dark Mode']);

// child-family heuristics: what a rebuilt inner part looks like when the canonical child is not used
const HINT = {
  'Progress Bar': { cls: /Progress|Track|Meter/, prim: ['LinearProgressIndicator', 'FractionallySizedBox'] },
  'Price Tag / Points': { cls: /Reward|Points|Coin|Price|Pill|Token/, prim: [] },
  'Price Tag / Icon': { cls: /Coin|Money|Token|Currency|Points/, prim: [] },
  'Large Badge Base': { cls: /Badge|Chip|Tag|Pill|Status/, prim: [] },
  'Medium Badge Base': { cls: /Badge|Chip|Tag|Pill|Status/, prim: [] },
  'Small Badge Base': { cls: /Badge|Chip|Tag|Pill|Status/, prim: [] },
  'Small Button': { cls: /Button|Action|Cta/, prim: ['TextButton', 'GestureDetector', 'InkWell'] },
  'Small Fill Button': { cls: /Button|Action|Cta/, prim: ['TextButton', 'GestureDetector', 'InkWell'] },
  'Medium Fill Button': { cls: /Button|Action|Cta/, prim: ['TextButton', 'GestureDetector', 'InkWell'] },
  'Icon Button': { cls: /Icon(Button|Action)|Close|Back/, prim: ['IconButton', 'GestureDetector', 'InkWell'] },
  Timer: { cls: /Countdown|Timer|Flip/, prim: [] },
  Thumbnail: { cls: /Image|Thumb|Cover|Art|Media/, prim: ['Image', 'ClipRRect'] },
  Radio: { cls: /Radio|Choice|Mark|Selection/, prim: ['Radio'] },
  Switch: { cls: /Switch|Toggle/, prim: ['Switch'] },
  'Tour Step Dot': { cls: /Dot|Step|Progress|Pager|Indicator/, prim: [] },
  'Step Wizard': { cls: /Step|Wizard|Progress/, prim: [] },
  'Tab Item': { cls: /Tab/, prim: [] },
  'Mission Item': { cls: /Mission(Task|Item|Row|Step|Quest)|Task|Quest/, prim: [] },
  'Game Compact Card': { cls: /Game.*(Card|Tile)/, prim: [] },
  'Game Row': { cls: /Game.*Row/, prim: [] },
  'Base Label Text Field': { cls: /Field|Input/, prim: ['TextField', 'TextFormField'] },
  'Logo Tile': { cls: /Logo/, prim: [] },
  'Wallet Card': { cls: /Wallet.*Card/, prim: [] },
  'Tier Badge': { cls: /Tier/, prim: [] },
  'Theme Option': { cls: /Theme/, prim: [] },
  'Requirement Row': { cls: /Requirement/, prim: [] },
  'Help Tab': { cls: /Help/, prim: [] },
  'Ad Section Header': { cls: /Ad|Sponsor|SectionHeader/, prim: [] },
  'Mission Card': { cls: /Mission.*Card|Quest.*Card/, prim: [] },
  'Vertical Navigation Item': { cls: /Navigation(Item)?|NavItem/, prim: [] },
  'Tier': {},
};

const ROOT = path.resolve(M, '../../..');
const srcCache = {}; const srcLines = (f) => (srcCache[f] = srcCache[f] || fs.readFileSync(path.join(ROOT, f), 'utf8').split('\n'));
const SRCKW = {
  'Price Tag / Icon': /AppIconId\.\w*(coin|token|gem|point|star|crown|money)\w*|[cC]oin\w*|points?Icon/,
  'Price Tag / Points': /RewardPill|RewardBadge|PointsTag|_?PointsPill|reward\w*|points\w*/i,
  'Switch': /AppSwitch|\bSwitch\b/, 'Radio': /AppRadio|ChoiceMark|Radio/, 'Tour Step Dot': /\bdots?\b|Dot|stepIndex/,
  'Vertical Navigation Item': /NavigationItem|NavItem/, 'Large Badge Base': /AppBadge|Badge|badge|Pill|\bpill\b|chip/, 'Medium Badge Base': /AppBadge|Badge|badge|Pill|chip/, 'Small Badge Base': /AppBadge|Badge|badge|Pill|chip/,
  'Medium Fill Button': /AppButton|PressAction/, 'Small Button': /AppButton|PressAction/, 'Small Fill Button': /AppButton|PressAction/,
  'Logo Tile': /[lL]ogo/, 'Progress Bar': /AppProgress\w*|ProgressTrack|FractionallySizedBox|widthFactor/, 'Timer': /Countdown\w*|countdown|remaining\w*|TimerText|_Timer/,
  'Tab Item': /_?Tab\w*|segment/, 'Thumbnail': /Image\w*|thumbnail|cover/, 'Mission Item': /task\w*|Task\w*/, 'Icon Button': /AppIconButton|PressAction|_CircleIconButton/,
  'Game Row': /GameInfoRow|GameRow/, 'Step Wizard': /Step\w*|step\w*/, 'ID Card': /Guide|card|Card/,
};
// ---------- recursive coverage: for each composite FIG, each nested child, each parent impl ----------
const inner = [];
for (const c of reg1) {
  const a = anat[c.setId]; if (!a) continue;
  const kids = a.nested.filter((n) => !ICON_SETS.has(n));
  if (!kids.length) continue;
  const parents = implsOfFig(c.figId).filter((r) => r && r.key && !/candidate/.test(r.roles.split(' ').find((x) => x.startsWith(c.figId + ':')) || ''));
  for (const kidName of kids) {
    const kidFig = figByName[kidName] || null;
    const kidImpls = kidFig ? implsOfFig(kidFig).filter((r) => r && r.key) : [];
    const kidKeys = new Set(kidImpls.map((r) => r.key));
    const primaryKid = kidFig ? kidImpls.find((r) => (r.roles.split(' ').find((x) => x.startsWith(kidFig + ':')) || '').endsWith(':primary')) : null;
    if (!parents.length) { inner.push({ parentFig: c.figId, parent: c.name, child: kidName, childFig: kidFig, parentImpl: null, status: ABS(c) ? 'PARENT_NOT_IMPLEMENTED' : 'PARENT_HAS_NO_CLASS_IMPL', via: '' }); continue; }
    for (const p of parents) {
      const role = (p.roles.split(' ').find((x) => x.startsWith(c.figId + ':')) || '').split(':')[1] || '';
      if (LIB_SETS.has(kidName)) { inner.push({ parentFig: c.figId, parent: c.name, child: kidName, childFig: null, parentImpl: p.implId, parentClass: p.name, role, status: 'LIBRARY_ASSET', via: '' }); continue; }
      const cl = closure(p.key);
      const hit = [...cl.keys()].filter((k) => kidKeys.has(k) || k === p.key && kidKeys.has(k));
      const selfIsKid = kidKeys.has(p.key);
      let status; let via = '';
      if (hit.length || selfIsKid) {
        const usesPrimary = primaryKid && (hit.includes(primaryKid.key) || p.key === primaryKid.key);
        status = usesPrimary ? 'USES_CANONICAL_CHILD' : 'USES_NON_CANONICAL_CHILD';
        via = hit.map((k) => (impByKey[k] || []).map((r) => `${r.implId}:${r.name}`).join('|')).join(' ');
      } else {
        const h = HINT[kidName] || {};
        const named = [...cl.keys()].filter((k) => h.cls && h.cls.test(k.split('@')[0]));
        const pc = primClosure(p.key);
        const prims = (h.prim || []).filter((x) => pc.has(x));
        if (named.length) { status = 'REBUILT_AS_OTHER_CLASS'; via = named.slice(0, 4).join(' '); }
        else if (prims.length) { status = 'REBUILT_INLINE'; via = prims.join(' '); }
        else {
          const kw = SRCKW[kidName]; let m = null;
          if (kw) for (const k of [p.key, ...cl.keys()]) { const [cn, fl] = k.split('@'); const c = (byName[cn] || []).find((x) => x.file === fl); if (!c) continue; const txt = srcLines(fl).slice(c.line - 1, c.endLine).join('\n'); const mm = txt.match(kw); if (mm) { m = cn + ':' + mm[0]; break; } }
          if (m) { status = 'REBUILT_INLINE'; via = 'src:' + m; } else { const pc0 = (byName[p.key.split('@')[0]] || []).find((x) => x.file === p.key.split('@')[1]); const slot = pc0 && (pc0.fields || []).some((f) => /^(Widget|List<Widget>|AppIcon|WidgetBuilder)??$/.test(f.type || '')); status = slot ? 'NOT_IN_SUBTREE_SLOT_POSSIBLE' : 'NOT_FOUND_IN_SUBTREE'; }
        }
      }
      inner.push({ parentFig: c.figId, parent: c.name, child: kidName, childFig: kidFig, parentImpl: p.implId, parentClass: p.name, role, status, via, canonicalChild: primaryKid ? `${primaryKid.implId}:${primaryKid.name}` : '' });
    }
  }
}
function ABS(c) { return ['NOT_FOUND_AFTER_DEEP_SEARCH', 'NOT_IMPLEMENTED_YET'].includes(c.primaryStatus); }

// ---------- duplicate subtrees ----------
const shapes = [];
for (const f of files) if (!['test', 'viewer', 'other'].includes(f.layer) && !f.layer.startsWith('DS-other')) for (const s of f.shapes) shapes.push({ ...s, file: f.file, layer: f.layer });
// keep maximal subtrees: drop shapes nested inside a bigger shape with same file range? keep all, group by skelHash
const bySkel = {};
for (const s of shapes) if (s.size >= 6) (bySkel[s.skelHash] = bySkel[s.skelHash] || []).push(s);
let dupGroups = Object.values(bySkel).filter((g) => new Set(g.map((s) => `${s.file}:${s.class}`)).size >= 2);
// remove groups fully contained in a larger group (same occurrences) to avoid multi-level double counting
dupGroups.sort((a, b) => b[0].size - a[0].size);
const covered = new Set(); const dupKept = [];
for (const g of dupGroups) {
  const occ = g.map((s) => `${s.file}:${s.line}`);
  const inside = g.every((s) => [...covered].some((cv) => { const [f, a, b] = cv.split('|'); return f === s.file && s.line >= +a && s.endLine <= +b; }));
  if (inside) continue;
  dupKept.push(g); for (const s of g) covered.add(`${s.file}|${s.line}|${s.endLine}`);
}
const dup = dupKept.map((g, i) => ({
  dupId: `DUP-${String(i + 1).padStart(3, '0')}`, size: g[0].size, depth: g[0].depth, skeleton: g[0].skel, occurrences: g.length,
  files: [...new Set(g.map((s) => s.file))].length, layers: [...new Set(g.map((s) => s.layer))].join(' '), crossFeature: new Set(g.map((s) => s.layer)).size > 1,
  sites: g.map((s) => `${s.file}:${s.line} (${s.class || '-'}.${s.member || '-'})`),
}));

// ---------- layer violations (imports) ----------
const viol = [];
for (const f of files) {
  if (['test', 'viewer', 'other'].includes(f.layer)) continue;
  for (const u of f.imports) {
    let to = null;
    if (u.startsWith('package:mygame_p2e/')) { const p = 'lib/' + u.slice('package:mygame_p2e/'.length); to = p.startsWith('lib/features/') ? 'feature:' + p.split('/')[2] : p.startsWith('lib/shared/widgets/') ? 'shared/widgets' : p.startsWith('lib/shared/') ? 'shared/other' : p.startsWith('lib/app/') ? 'app' : p.startsWith('lib/core/') ? 'core' : 'lib'; }
    else if (!u.includes(':')) { const p = path.posix.normalize(path.posix.join(path.posix.dirname(f.file), u)); to = p.startsWith('lib/features/') ? 'feature:' + p.split('/')[2] : p.startsWith('lib/shared/widgets/') ? 'shared/widgets' : p.startsWith('lib/shared/') ? 'shared/other' : p.startsWith('lib/app/') ? 'app' : p.startsWith('lib/core/') ? 'core' : p.startsWith('packages/design_system/') ? 'DS' : null; if (to && p.includes('/src/') && f.layer.startsWith('feature:') && to.startsWith('feature:') && to !== f.layer) to += '(src)'; }
    else if (u.startsWith('package:p2e_design_system/src')) to = 'DS-src';
    if (!to) continue;
    let rule = null;
    if (f.layer === 'DS' && /^(feature|shared|app|lib)/.test(to)) rule = 'L1->L2/Local/App';
    if (f.layer === 'shared/widgets' && to.startsWith('feature:')) rule = 'L2->Local';
    if (f.layer.startsWith('feature:') && to.startsWith('feature:') && to.replace('(src)', '') !== f.layer) rule = 'Local->other feature';
    if (!f.layer.startsWith('DS') && to === 'DS-src') rule = 'consumer imports DS src/';
    if (rule) viol.push({ file: f.file, from: f.layer, to, import: u, rule });
  }
}

// ---------- identity ----------
const idRows = [];
for (const f of files) if (!['test', 'other'].includes(f.layer)) for (const i of f.identity) idRows.push({ ...i, file: f.file, layer: f.layer });

// ---------- visual value classification ----------
const tokenRe = /\b(tokens?|Tokens|AppSpacing|AppRadius|AppColors|Skin|skin|roles?\.|Role|context\.(colors|skin|tokens|spacing|type|text)|Theme\.of|theme\.|TextStyles?|AppText|Motion|motion|spec\.|Spec\b|\.g\.|Generated|kButton|_tokens|Insets\.|Dims|ColorTokens|textTheme)/;
const rawNumRe = /^(const\s+)?(EdgeInsets(Directional)?\.(all|symmetric|only|fromLTRB|fromSTEB)\([\d.,\s:a-z]*\)|BorderRadius(Directional)?\.(circular|all)\([\d.\s]*\)|Radius\.circular\([\d.]+\)|[\d.]+|Duration\(\w+:\s*\d+\)|Color\(0x[0-9A-Fa-f]+\)|Colors\.\w+(\.with\w+\(.*\))?)$/;
const vis = {};
for (const f of files) {
  if (['test', 'viewer', 'other'].includes(f.layer)) continue;
  for (const v of f.visuals) {
    const o = owner(v.class || '', f.file); const k = o ? key(o) : `${v.class}@${f.file}`;
    const r = vis[k] = vis[k] || { file: f.file, layer: f.layer, cls: o ? o.name : v.class, token: 0, raw: 0, rawSamples: [], other: 0, keys: {} };
    const e = v.expr.trim();
    if (tokenRe.test(e)) r.token++; else if (rawNumRe.test(e) || /Color\(0x|Colors\./.test(e)) { r.raw++; if (r.rawSamples.length < 6) r.rawSamples.push(`${v.key}=${e}@${v.line}`); } else r.other++;
    r.keys[v.key] = (r.keys[v.key] || 0) + 1;
  }
}

// ---------- unmapped widget classes (hidden component candidates) ----------
const mappedKeys = new Set(Object.keys(impByKey));
const usesOf = {}; // childKey -> count of call sites in product
for (const [, m] of edges) for (const [k, n] of m) usesOf[k] = (usesOf[k] || 0) + n;
const unmapped = classes.filter((c) => c.isWidget && !['test', 'viewer', 'other'].includes(c.layer) && !c.layer.startsWith('DS-other') && !mappedKeys.has(key(c)) && !/Screen$|Page$|Route|App$|Shell|Scope$|Provider|Painter$|Clipper$|Delegate|Body$|View$/.test(c.name))
  .map((c) => ({ key: key(c), name: c.name, file: c.file, line: c.line, layer: c.layer, uses: usesOf[key(c)] || 0, children: [...(edges.get(key(c)) || new Map()).keys()].map((k) => k.split('@')[0]).slice(0, 8), prims: [...(prim.get(key(c)) || new Map()).keys()].slice(0, 10), size: c.endLine - c.line + 1 }));

// ---------- stats revalidation ----------
const stillExist = imp1.filter((r) => impById[r.implId].stillExists).length;
const gone = imp1.filter((r) => !impById[r.implId].stillExists).map((r) => `${r.implId}:${r.name}@${r.file}`);
const out = {
  generated: new Date().toISOString(), astScannedAt: ast.scannedAt,
  counts: {
    files: ast.files.length, productFiles: files.filter((f) => !['test', 'viewer', 'other'].includes(f.layer)).length, testFiles: files.filter((f) => f.layer === 'test').length,
    classes: classes.length, widgetClasses: classes.filter((c) => c.isWidget).length, stateClasses: classes.filter((c) => c.isState).length,
    productWidgetClasses: classes.filter((c) => c.isWidget && !['test', 'viewer', 'other'].includes(c.layer)).length,
    calls: files.reduce((s, f) => s + f.calls.length, 0), shapes: shapes.length, edges: [...edges.values()].reduce((s, m) => s + m.size, 0),
    phase1Impls: imp1.length, phase1ImplsStillPresent: stillExist,
  },
  goneImpls: gone, inner, dup, viol, identity: idRows, visuals: vis, unmapped,
  edges: Object.fromEntries([...edges].map(([k, m]) => [k, Object.fromEntries(m)])), prim: Object.fromEntries([...prim].map(([k, m]) => [k, Object.fromEntries(m)])),
};
fs.writeFileSync(path.join(M, 'evidence/analysis.json'), JSON.stringify(out));
const cnt = (a, f) => a.reduce((o, x) => { const k = f(x); o[k] = (o[k] || 0) + 1; return o; }, {});
console.log(JSON.stringify({ counts: out.counts, gone: gone.length, inner: cnt(inner, (x) => x.status), dup: dup.length, dupCross: dup.filter((d) => d.crossFeature).length, viol: cnt(viol, (v) => v.rule), identity: cnt(idRows, (i) => i.kind + ':' + (i.form || '')), unmapped: unmapped.length, unmappedUsed2: unmapped.filter((u) => u.uses >= 2).length }, null, 1));
