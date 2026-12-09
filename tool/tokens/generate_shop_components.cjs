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
// Source: design/engineering/shop_components.json
// Snapshot: engineering file (measured frames, not Figma variables)
// Layer: product tokens (lib/shared, D-442)
import 'package:flutter/material.dart';

import 'package:p2e_design_system/design_system.dart';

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
  'lib/shared/tokens/generated/shop_components_tokens.g.dart',
);
fs.writeFileSync(out, dart);
// L1 component tokens (ADR-DS-03): domain-free names for the values Design System components
// consume. Values come from the same engineering source as Shop*; no Shop name in L1.
const l1Metrics = (name) => {
  const value = source.metrics[name];
  if (value === undefined) throw new Error(`Missing Shop metric ${name}`);
  const number = Number(value);
  return Number.isInteger(number) ? `${number}.0` : String(number);
};
const l1Role = (name) => {
  const role = source.roles[name];
  if (!role) throw new Error(`Missing Shop role ${name}`);
  return `  static const ${name} = ThemedRole(dark: '${role}', light: '${role}');`;
};
const l1Text = (name, member) => {
  const style = source.text[name];
  if (!style) throw new Error(`Missing Shop text ${name}`);
  return `  static final ${member} = BundledTypography.resolve(
    const TextStyle(
      fontFamily: '${style.family || 'Outfit'}',
      package: 'p2e_design_system',
      fontSize: ${style.size},
      fontWeight: FontWeight.w${style.weight},
      height: ${style.height} / ${style.size},
      letterSpacing: ${style.tracking},
    ),
  );`;
};
const accent = source.paints.plusHeroStart;
const accentArg = `RawPaint(Color(0xFF${accent.hex.slice(1)}), fallbackRole: '${accent.fallback}')`;
const l1Dart = `// GENERATED from design/engineering/shop_components.json
// by tool/tokens/generate_shop_components.cjs. Do not edit.
// Source: design/engineering/shop_components.json (Shop wireframe frames, not Figma variables).
// Snapshot: engineering file; values identical to Shop* tokens (ADR-DS-03).
// Layer: component (L1)
import 'package:flutter/painting.dart';

import '../../../theme/bundled_typography.dart';
import '../../../theme/themed_role.dart';

/// Semantic roles used by Design System sheets and fields.
abstract final class ControlRoles {
${['surface', 'outlineVariant', 'onSurfaceMuted', 'emphasis'].map(l1Role).join('\n')}
}

abstract final class BoxedFieldTokens {
  static const height = ${l1Metrics('inputHeight')};
  static const radius = ${l1Metrics('discountRadius')};
  static const inset = ${l1Metrics('discountInset')};
  static const stroke = ${l1Metrics('discountStroke')};
  static const mark = ${l1Metrics('mark')};
  static const gap = ${l1Metrics('gapXl')};
  static const focusAccent = ThemedPaint(dark: ${accentArg}, light: ${accentArg});
${l1Text('discountInput', 'input')}
}

abstract final class ModalSheetTokens {
  static const scrimAlpha = ${l1Metrics('modalScrimAlpha')};
  static const transitionMs = ${l1Metrics('transitionMs')};
  static Duration transition() => Duration(microseconds: (transitionMs * 1000).round());
${l1Text('sheet', 'title')}
}
`;
const l1Out = path.join(
  root,
  'packages/design_system/lib/src/tokens/generated/components/modal_field_tokens.g.dart',
);
fs.mkdirSync(path.dirname(l1Out), { recursive: true });
fs.writeFileSync(l1Out, l1Dart);
// Resolve the SDK executable without a machine-specific path or shell quoting.
const executable = process.platform === 'win32' ? 'dart.exe' : 'dart';
const candidates = (process.env.PATH || '').split(path.delimiter).flatMap(dir => [
  path.join(dir, executable),
  path.join(dir, 'cache/dart-sdk/bin', executable),
]);
const dartExecutable = process.env.DART || candidates.find(file => fs.existsSync(file));
if (!dartExecutable) throw Error('Dart SDK executable is required to format generated Shop tokens.');
execFileSync(dartExecutable, ['format', out, l1Out], { stdio: 'pipe' });
console.log(`wrote ${path.relative(root, out)}`);
