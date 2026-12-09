// Shared helpers for token generators (P1 carry-over, Windows-safe).
//  - dartExe(): resolves a spawnable Dart executable (node cannot spawn dart.bat).
//  - same(a, b): EOL-tolerant comparison, because checkouts use CRLF (core.autocrlf)
//    while generators emit LF.
const fs = require('fs');
const path = require('path');

const norm = (s) => String(s).replace(/\r\n/g, '\n');
const same = (a, b) => norm(a) === norm(b);

function dartExe() {
  if (process.env.DART) return process.env.DART;
  const exe = process.platform === 'win32' ? 'dart.exe' : 'dart';
  const dirs = (process.env.PATH || '').split(path.delimiter);
  for (const d of dirs) {
    for (const rel of ['.', path.join('cache', 'dart-sdk', 'bin')]) {
      const f = path.join(d, rel, exe);
      if (fs.existsSync(f)) return f;
    }
  }
  return 'dart';
}

module.exports = { norm, same, dartExe };

// sha256 that ignores CRLF/LF differences for text files (binary files hash raw).
function sha256(input) {
  const crypto = require('crypto');
  let b = Buffer.isBuffer(input) ? input : Buffer.from(input);
  if (!b.subarray(0, 8000).includes(0)) b = Buffer.from(norm(b.toString('utf8')), 'utf8');
  return crypto.createHash('sha256').update(b).digest('hex');
}
module.exports.sha256 = sha256;

// R-ID-01 (W4, D-443): Figma file keys live only in DesignSource. Generators
// emit a DesignSource reference instead of a quoted key and import it.
const designSourceKeys = {
  '7P9rKyX2Qketzjwwah4peT': 'masterFileKey',
  '7PGTHT5CQzbTsWZQnPIQce': 'legacyDevelopmentFileKey',
  'fIJ70UuEUkL93YMFsNeket': 'legacyGamesFileKey',
  '6j6P4U7CuCpb2veyJfXKoW': 'legacyMissionFileKey',
  '7BurKbCwclcabEGJ7cLcKz': 'legacyLibraryFileKey',
  'zfeAauxjuQsZW3ymibOIFi': 'legacyIconsFileKey',
};
function designSourceRefs(code, importUri) {
  let count = 0;
  const keys = Object.keys(designSourceKeys).join('|');
  const out = String(code).replace(new RegExp('(["\'])(' + keys + ')\\1', 'g'), (m, q, key) => {
    count++;
    return 'DesignSource.' + designSourceKeys[key];
  });
  if (!count) return out;
  const lines = out.split('\n');
  let at = 0;
  for (let i = 0; i < lines.length; i++) {
    if (lines[i].startsWith('import ')) at = i + 1;
    else if (lines[i].startsWith('//') && at === i) at = i + 1;
  }
  lines.splice(at, 0, `import '${importUri}';`);
  return lines.join('\n');
}
module.exports.designSourceRefs = designSourceRefs;
