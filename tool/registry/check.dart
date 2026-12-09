import 'dart:convert';
import 'dart:io';

import 'registry_lib.dart';

/// Evaluates registry and architecture rules against tool/architecture_baseline.json.
///
/// Modes (ADR-DS-11): `error` must be 0; `ratchet` may never exceed the baseline;
/// `warn` is reported only; `static` records a baseline measured elsewhere.
///
///   dart run tool/registry/check.dart
///   dart run tool/registry/check.dart --update-baseline      # lowers counts only
///   dart run tool/registry/check.dart --update-baseline --allow-increase  # first run
const baselinePath = 'tool/architecture_baseline.json';

/// Counts taken from the final audit for rules that need a resolved AST (P4).
const staticCounts = <String, int>{'R-CMP-01': 75};

Map<String, Object?> readBaseline(Directory root) {
  final f = File('${root.path}/$baselinePath');
  if (!f.existsSync()) return {};
  return (jsonDecode(f.readAsStringSync()) as Map).cast<String, Object?>();
}

/// Returns failure messages; empty means pass. Pure so tests can call it.
List<String> compare(
  List<RuleResult> results,
  Map<String, Object?> baseline, {
  Map<String, String> modes = ruleModes,
}) {
  final rules = (baseline['rules'] as Map?)?.cast<String, Object?>() ?? {};
  final failures = <String>[];
  for (final r in results) {
    final mode = modes[r.id] ?? 'warn';
    final base = (rules[r.id] as Map?)?['count'] as int?;
    if (mode == 'error' && r.count > 0) {
      failures.add('${r.id}: ${r.count} violation(s), must be 0');
    } else if (mode == 'ratchet') {
      if (base == null) {
        failures.add(
          '${r.id}: no baseline recorded (run --update-baseline --allow-increase)',
        );
      } else if (r.count > base) {
        failures.add('${r.id}: ${r.count} > baseline $base (new violations)');
      }
    }
  }
  return failures;
}

Map<String, Object?> buildBaseline(
  List<RuleResult> results,
  Map<String, Object?> previous, {
  required bool allowIncrease,
}) {
  final old = (previous['rules'] as Map?)?.cast<String, Object?>() ?? {};
  final rules = <String, Object?>{};
  for (final r in results) {
    final mode = ruleModes[r.id] ?? 'warn';
    final prev = (old[r.id] as Map?)?['count'] as int?;
    var count = r.count;
    if (!r.measured) {
      count = prev ?? staticCounts[r.id] ?? 0;
    } else if (!allowIncrease && prev != null && count > prev) {
      count = prev; // never raise silently
    }
    rules[r.id] = {
      'mode': mode,
      'count': count,
      'measured': r.measured,
      if (r.note.isNotEmpty) 'note': r.note,
    };
  }
  return {
    'schema': 1,
    'description': 'Ratchet baseline for tool/registry/check.dart (ADR-DS-11). Counts only go down.',
    'rules': rules,
  };
}

void main(List<String> args) {
  final root = Directory.current;
  final results = evaluateRules(root);
  final baseline = readBaseline(root);

  if (args.contains('--update-baseline')) {
    final next = buildBaseline(
      results,
      baseline,
      allowIncrease: args.contains('--allow-increase'),
    );
    File('${root.path}/$baselinePath').writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(next)}\n',
    );
    stdout.writeln('Baseline written to $baselinePath');
    return;
  }

  final rules = (baseline['rules'] as Map?)?.cast<String, Object?>() ?? {};
  for (final r in results) {
    final base = (rules[r.id] as Map?)?['count'];
    final mode = ruleModes[r.id] ?? 'warn';
    stdout.writeln(
      '${r.id.padRight(9)} ${mode.padRight(8)} count=${r.measured ? r.count : 'n/a'} baseline=${base ?? '-'}',
    );
    if (args.contains('--verbose')) {
      for (final i in r.items.take(40)) {
        stdout.writeln('    $i');
      }
    }
  }
  final failures = compare(results, baseline);
  if (failures.isNotEmpty) {
    stderr.writeln(failures.join('\n'));
    exitCode = 1;
  } else {
    stdout.writeln('Registry checks passed (ratchet baseline respected).');
  }
}
