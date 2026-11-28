// Execute the original HTML burst function, not a transcription of its physics.
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const crypto = require('crypto');
const root = path.resolve(__dirname, '../..');
const [tapePath, outputPath] = process.argv.slice(2);
if (!tapePath || !outputPath) throw new Error('Supply random tape and output paths.');
const htmlPath = path.join(root, 'docs/Sample/Payment Machine.html');
const html = fs.readFileSync(htmlPath, 'utf8');
const begin = html.indexOf('function burst(){');
const end = html.indexOf('async function play()', begin);
if (begin < 0 || end < 0) throw new Error('Original burst function was not found.');
const script = html.slice(begin, end);
const tapeBytes = fs.readFileSync(tapePath);
const tape = JSON.parse(tapeBytes).values;
let consumed = 0, queued = null;
const sourceMath = Object.create(Math);
sourceMath.random = () => {
  if (consumed >= tape.length) throw new Error('Random tape exhausted.');
  return tape[consumed++];
};
const particles = [];
const bounds = { width: 402, height: 788 };
const cf = { appendChild: (element) => particles.push(element) };
Object.defineProperty(cf, 'innerHTML', { set() {} });
const sandbox = {
  Math: sourceMath, frame: {getBoundingClientRect: () => bounds}, cf,
  document: {createElement: () => ({style: {}})},
  performance: {now: () => 0}, cancelAnimationFrame: () => {},
  requestAnimationFrame: (callback) => { queued = callback; return 1; },
};
vm.createContext(sandbox);
vm.runInContext('let raf = 0;\n' + script + '\nburst();', sandbox);
const selected = new Set([0, 1, 2, 5, 10, 30, 60, 120, 180, 240]);
const samples = [];
for (let frame = 0; frame <= 240; frame++) {
  if (frame && queued) {
    const callback = queued; queued = null; callback(frame * 16.7);
  }
  if (!selected.has(frame)) continue;
  samples.push({frame, particles: particles.map((p) => {
    const css = /^width:([^p]+)px;height:([^p]+)px;background:([^;]+);border-radius:(.+)$/.exec(p.style.cssText);
    const transform = /^translate\(([^p]+)px,([^p]+)px\) rotate\(([^d]+)deg\) rotateX\(([^d]+)deg\)$/.exec(p.style.transform);
    if (!css || !transform) throw new Error('Unexpected source CSS format.');
    return [Number(css[1]), Number(css[2]), css[4] === '50%', Number(transform[1]), Number(transform[2]), Number(transform[3]), Number(transform[4]), css[3]];
  })});
}
const sha = (bytes) => crypto.createHash('sha256').update(bytes).digest('hex');
fs.writeFileSync(outputPath, JSON.stringify({
  source: 'docs/Sample/Payment Machine.html', sourceSha256: sha(html),
  functionSha256: sha(script), randomTapeSha256: sha(tapeBytes),
  seed: 635306, randomValuesConsumed: consumed, bounds, frameMs: 16.7,
  description: 'Original burst() in Node VM with minimal DOM and manual RAF. Physics oracle only; CSS layout/rasterization are not simulated.',
  samples,
}) + '\n');
process.stdout.write(`Recorded ${particles.length} source particles at ${samples.length} times (${consumed} random draws).\n`);
