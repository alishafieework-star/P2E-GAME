// Runs every token generator with --check and reports pass/fail (P1 carry-over).
// Usage: node tool/tokens/run_checks.cjs [--verbose]
const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const dir = __dirname;
const verbose = process.argv.includes('--verbose');
const files = fs.readdirSync(dir).filter((f) => /^generate_.*\.(cjs|dart)$/.test(f)).sort();
let failed = 0;
for (const f of files) {
  const cmd = f.endsWith('.dart') ? 'dart' : 'node';
  const args = f.endsWith('.dart') ? ['run', path.join('tool/tokens', f), '--check'] : [path.join('tool/tokens', f), '--check'];
  const r = spawnSync(cmd, args, { cwd: path.resolve(dir, '..', '..'), encoding: 'utf8', shell: process.platform === 'win32' });
  const ok = r.status === 0;
  if (!ok) failed++;
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${f}`);
  if (!ok && verbose) console.log('     ' + `${r.stdout || ''}${r.stderr || ''}`.trim().split('\n').slice(0, 4).join('\n     '));
}
console.log(`${files.length - failed}/${files.length} generators pass --check`);
process.exitCode = failed ? 1 : 0;
