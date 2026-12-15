// Persian text styles in Figma (Persian/<Variant>/<Role>-<Size>) keep the English
// font size but use taller line boxes for Body and Status roles. Source:
// Figma local text styles, file bhvCKliwxvkI59IYMt0MpU (read-only). Other roles
// share the English line height.
const persianLineHeights = {
  'Body-Large': 24,
  'Body-Medium': 22,
  'Body-Small': 18,
  'Status-Large': 16,
  'Status-Medium': 14,
};

/** Dart height expression for a style: `persian ? fa/size : en/size`. */
function heightExpression(sourceName, size, lineHeight) {
  const role = /^English\/(?:Baseline|Variant|Muted)\/([A-Za-z]+-[A-Za-z]+)$/.exec(sourceName ?? '')?.[1];
  const persian = role == null ? undefined : persianLineHeights[role];
  if (persian == null || persian === lineHeight) return `${lineHeight} / ${size}`;
  return `persian ? ${persian} / ${size} : ${lineHeight} / ${size}`;
}
module.exports = {heightExpression};
