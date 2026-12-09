// Signal S7/S8 (read-only): Figma component names mentioned in Dart doc comments / "Figma ..." comments,
// and in docs/design-system/contracts/*.md (by name or by main-file set id).
// Usage: node doc-hits.js <repoRoot> <out.json>
const fs = require('fs');
const path = require('path');
const [root, outPath] = process.argv.slice(2);
const figma = require('../figma-detail.js');
const files = [];
function walk(d) {
  for (const e of fs.readdirSync(d, { withFileTypes: true })) {
    const p = path.join(d, e.name);
    if (e.isDirectory()) { if (!/generated|\.dart_tool|^build$/.test(e.name)) walk(p); } else if (p.endsWith('.dart')) files.push(p);
  }
}
walk(path.join(root, 'lib'));
walk(path.join(root, 'packages/design_system/lib'));
const rel = (p) => path.relative(root, p).replace(/\\/g, '/');
const src = files.map((f) => [rel(f), fs.readFileSync(f, 'utf8').split('\n')]);
const cdir = path.join(root, 'docs/design-system/contracts');
const csrc = fs.readdirSync(cdir).map((f) => [f, fs.readFileSync(path.join(cdir, f), 'utf8')]);
const esc = (s) => s.replace(/[.*+?^${}()|[\]\\/]/g, '\\$&');
const out = {};
for (const c of figma) {
  const n = c.name.replace(/ \(Legacy\)/, '');
  const quoted = new RegExp(`(^|[^A-Za-z])${esc(n)}([^A-Za-z]|$)`, 'i');
  const figmaLine = new RegExp(`Figma[^\\n]{0,80}${esc(n)}`, 'i');
  const hits = [];
  for (const [f, lines] of src) lines.forEach((l, i) => {
    const t = l.trim();
    if (figmaLine.test(l) || ((t.startsWith('///') || t.startsWith('//')) && quoted.test(t) && /[A-Z]/.test(n[0]) && t.includes(n))) hits.push(`${f}:${i + 1}`);
  });
  const ch = csrc.filter(([, s]) => s.includes(n) || s.includes(c.id)).map(([f]) => f);
  out[c.id] = { name: c.name, code: hits.slice(0, 10), contracts: ch.slice(0, 10) };
}
fs.writeFileSync(outPath, JSON.stringify(out, null, 1));
for (const [id, o] of Object.entries(out)) console.log(`${o.name} | ${o.code.slice(0, 4).join(' ')} | ${o.contracts.slice(0, 5).join(' ')}`);
