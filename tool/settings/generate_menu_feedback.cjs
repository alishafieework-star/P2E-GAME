const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const root = path.resolve(__dirname, '../..');
const spec = JSON.parse(fs.readFileSync(path.join(root, 'design/engineering/menu_feedback.json'), 'utf8'));
const frames = Math.round(spec.sampleRate * spec.durationMs / 1000);
const wav = Buffer.alloc(44 + frames * 2);
wav.write('RIFF', 0); wav.writeUInt32LE(wav.length - 8, 4); wav.write('WAVEfmt ', 8);
wav.writeUInt32LE(16, 16); wav.writeUInt16LE(1, 20); wav.writeUInt16LE(1, 22);
wav.writeUInt32LE(spec.sampleRate, 24); wav.writeUInt32LE(spec.sampleRate * 2, 28);
wav.writeUInt16LE(2, 32); wav.writeUInt16LE(16, 34); wav.write('data', 36);
wav.writeUInt32LE(frames * 2, 40);
for (let i = 0; i < frames; i++) {
  const envelope = Math.sin(Math.PI * i / (frames - 1)) ** 2;
  const sample = Math.sin(2 * Math.PI * spec.frequencyHz * i / spec.sampleRate);
  wav.writeInt16LE(Math.round(sample * envelope * spec.peak * 32767), 44 + i * 2);
}
const target = path.join(root, 'assets/audio/menu_click.wav');
if (process.argv.includes('--check')) {
  if (!fs.existsSync(target) || !fs.readFileSync(target).equals(wav)) throw new Error('Stale menu feedback asset');
} else {
  fs.mkdirSync(path.dirname(target), {recursive: true}); fs.writeFileSync(target, wav);
}
console.log(`Menu feedback: ${frames} mono PCM16 frames; SHA-256 ${crypto.createHash('sha256').update(wav).digest('hex')}`);
