const fs = require('fs');
const path = require('path');
const { execFileSync } = require('node:child_process');

const root = path.resolve(__dirname, '../..');
const source = JSON.parse(
  fs.readFileSync(
    path.join(root, 'design/engineering/shop_components.json'),
    'utf8',
  ),
);

const camel = (name) => name[0].toLowerCase() + name.slice(1);

const metricLines = Object.entries(source.metrics)
  .map(([name, value]) => {
    const number = Number(value);
    // Motion fractions, drag and perspective must retain the source precision.
    const literal = Number.isInteger(number) ? `${number}.0` : String(number);
    return `  static const ${name} = ${literal};`;
  })
  .join('\n');

const roleLines = Object.entries(source.roles)
  .map(
    ([name, role]) =>
      `  static const ${name} = ThemedRole(dark: '${role}', light: '${role}');`,
  )
  .join('\n');

const paintLines = Object.entries(source.paints)
  .map(([name, paint]) => {
    const arg = `RawPaint(Color(0xFF${paint.hex.slice(1)}), fallbackRole: '${paint.fallback}')`;
    return `  static const ${name} = ThemedPaint(dark: ${arg}, light: ${arg});`;
  })
  .join('\n');

const textLines = Object.entries(source.text)
  .map(([name, style]) => {
    return `  static final ${camel(name)} = BundledTypography.resolve(
    const TextStyle(
      fontFamily: '${style.family || 'Outfit'}',
      package: 'p2e_design_system',
      fontSize: ${style.size},
      fontWeight: FontWeight.w${style.weight},
      height: ${style.height} / ${style.size},
      letterSpacing: ${style.tracking},
    ),
  );`;
  })
  .join('\n\n');

const curves = Object.entries(source.curves || {}).map(([name, values]) => `  static const ${name} = Cubic(${values.join(', ')});`).join('\n');

const dart = `// GENERATED from design/engineering/shop_components.json
// by tool/tokens/generate_shop_components.cjs. Do not edit.
import 'package:flutter/material.dart';

import '../../theme/bundled_typography.dart';
import '../../theme/themed_role.dart';

/// Shop wireframe geometry. Values are measured frames, not Figma variables.
abstract final class ShopMetrics {
${metricLines}
}

/// Semantic roles already on the product skin. Shop widgets do not invent colors.
abstract final class ShopRoles {
${roleLines}
}

/// Unbound Plus-hero gradient stops (R-108). Other skins fall back to roles.
abstract final class ShopPaints {
${paintLines}
}

/// Shared shop text. Callers pass the words; these styles only set the metrics.
abstract final class ShopText {
${textLines}
}

/// Engineering motion approved in D-174, extracted from the owner HTML.
abstract final class ShopMotion {
${curves}
  static Duration duration(double ms) => Duration(microseconds: (ms * 1000).round());
}
`;

const out = path.join(
  root,
  'packages/design_system/lib/src/tokens/generated/shop_components_tokens.g.dart',
);
fs.writeFileSync(out, dart);
// Resolve the SDK executable without a machine-specific path or shell quoting.
const executable = process.platform === 'win32' ? 'dart.exe' : 'dart';
const candidates = (process.env.PATH || '').split(path.delimiter).flatMap(dir => [
  path.join(dir, executable),
  path.join(dir, 'cache/dart-sdk/bin', executable),
]);
const dartExecutable = process.env.DART || candidates.find(file => fs.existsSync(file));
if (!dartExecutable) throw Error('Dart SDK executable is required to format generated Shop tokens.');
execFileSync(dartExecutable, ['format', out], { stdio: 'pipe' });
console.log(`wrote ${path.relative(root, out)}`);
