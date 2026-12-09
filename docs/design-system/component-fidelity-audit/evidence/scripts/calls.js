// Usage: node calls.js <root> <WidgetName> <paramRegex>
// Counts constructor calls of a widget whose argument list contains a parameter matching regex.
const fs = require('fs'), path = require('path');
const [root, widget, rx] = process.argv.slice(2);
const re = new RegExp(rx);
let total = 0, hit = 0; const files = {};
function walk(d) {
  for (const f of fs.readdirSync(d)) {
    const p = path.join(d, f);
    if (fs.statSync(p).isDirectory()) walk(p);
    else if (p.endsWith('.dart') && !p.endsWith('.g.dart')) {
      const s = fs.readFileSync(p, 'utf8');
      const startRe = new RegExp('\\b' + widget + '(\\.\\w+)?\\(', 'g');
      let m;
      while ((m = startRe.exec(s))) {
        let depth = 0, j = m.index + m[0].length - 1;
        for (; j < s.length; j++) { if (s[j] === '(') depth++; else if (s[j] === ')') { depth--; if (depth === 0) break; } }
        const body = s.slice(m.index, j);
        if (/^\s*\{/.test(s.slice(j + 1, j + 4)) || /const\s+$/.test(s.slice(m.index - 7, m.index)) && /\{\s*$/.test(body.slice(0, 40))) {}
        total++;
        if (re.test(body)) { hit++; const k = p.replace(root, '').replace(/\\/g, '/'); files[k] = (files[k] || 0) + 1; }
      }
    }
  }
}
for (const d of ['lib']) walk(path.join(root, d));
console.log(JSON.stringify({ widget, rx, totalCalls: total, matching: hit, files: Object.keys(files).length, top: Object.entries(files).sort((a, b) => b[1] - a[1]).slice(0, 25) }, null, 1));
