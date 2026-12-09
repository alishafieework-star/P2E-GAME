// Path C bridge (read-only). Direct access to the historical copy file 7PGTHT5CQzbTsWZQnPIQce was refused by the
// Figma MCP ("no edit access"; use_figma and get_metadata both). The bridge therefore uses the read-only snapshots
// that were exported from that copy into the repo (design/figma/**, docs/snapshots/**).
// For each code node id that is NOT present in the main file, find the snapshot record that names it.
// Usage: node path-c-bridge.js <repoRoot> <out.json>
const fs = require('fs');
const path = require('path');
const [root, outPath] = process.argv.slice(2);
const missing = require(path.join(root, 'docs/design-system/component-fidelity-audit/evidence/figma-node-id-check.json')).missing;
const dirs = ['docs/snapshots', 'design/figma'].map((d) => path.join(root, d));
const jsonFiles = [];
(function walk(d) { if (!fs.existsSync(d)) return; for (const e of fs.readdirSync(d, { withFileTypes: true })) { const p = path.join(d, e.name); if (e.isDirectory()) walk(p); else if (/\.(json|md)$/.test(e.name) && fs.statSync(p).size < 30e6) jsonFiles.push(p); } })(dirs[0]);
(function walk(d) { if (!fs.existsSync(d)) return; for (const e of fs.readdirSync(d, { withFileTypes: true })) { const p = path.join(d, e.name); if (e.isDirectory()) walk(p); else if (/\.(json|md)$/.test(e.name) && fs.statSync(p).size < 30e6) jsonFiles.push(p); } })(dirs[1]);
const texts = jsonFiles.map((f) => ({ f: path.relative(root, f).replace(/\\/g, '/'), s: fs.readFileSync(f, 'utf8') }));
const out = [];
for (const id of missing) {
  const hits = [];
  for (const { f, s } of texts) {
    let i = s.indexOf(`"${id}"`); if (i < 0) i = s.indexOf(id);
    if (i < 0) continue;
    // nearest "name": "...", "setName"/"componentSet" within a window around the id
    const win = s.slice(Math.max(0, i - 400), i + 600);
    const names = [...win.matchAll(/"(?:name|setName|componentSetName|component|mainComponent|frame)"\s*:\s*"([^"]{1,80})"/g)].map((m) => m[1]);
    const fileKey = (s.match(/(7PGTHT5CQzbTsWZQnPIQce|fIJ70UuEUkL93YMFsNeket|6j6P4U7CuCpb2veyJfXKoW|7P9rKyX2Qketzjwwah4peT)/) || [])[1] || null;
    hits.push({ file: f, fileKey, names: [...new Set(names)].slice(0, 4) });
    if (hits.length >= 3) break;
  }
  out.push({ nodeId: id, resolved: hits.length > 0, hits });
}
fs.writeFileSync(outPath, JSON.stringify({ source: 'repo snapshots of historical Figma files (read-only); live copy file not accessible', generatedFrom: missing.length, results: out }, null, 1));
for (const r of out) console.log(r.nodeId, r.resolved ? r.hits.map((h) => `${h.fileKey || '?'}|${h.names.join(' / ')}|${h.file}`)[0] : 'UNRESOLVED');
