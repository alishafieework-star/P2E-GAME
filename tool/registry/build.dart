import 'dart:convert';
import 'dart:io';

import 'registry_lib.dart';

/// Builds design/registry/components.json (ADR-DS-04/05), the machine-readable
/// registry: Master Component Sets (FIG), Flutter implementations and families.
///
/// Inputs are the owner-approved audit data (read-only) plus a live lexical
/// scan that re-verifies every implementation still exists.
///
///   dart run tool/registry/build.dart           # write
///   dart run tool/registry/build.dart --check   # fail when the file is stale
const out = 'design/registry/components.json';
const audit = 'docs/design-system/component-reconciliation-final-audit/data';
const fidelity = 'docs/design-system/component-fidelity-audit/data';
const plan = 'docs/design-system/architecture-standardization-master-plan/data';

/// RFC 4180-ish CSV parser (quotes, doubled quotes, embedded newlines, BOM).
List<List<String>> parseCsv(String text) {
  if (text.startsWith('﻿')) text = text.substring(1);
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(c);
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == ',') {
      row.add(cell.toString());
      cell.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      if (row.length > 1 || row.first.isNotEmpty) rows.add(row);
      row = <String>[];
    } else {
      cell.write(c);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString());
    rows.add(row);
  }
  return rows;
}

List<Map<String, String>> readCsv(Directory root, String path) {
  final rows = parseCsv(File('${root.path}/$path').readAsStringSync());
  final head = rows.first;
  return [
    for (final r in rows.skip(1))
      {for (var i = 0; i < head.length; i++) head[i]: i < r.length ? r[i] : ''},
  ];
}

String eolNormalize(String s) => s.replaceAll('\r\n', '\n');

String buildRegistryJson(Directory root) {
  final figma = readCsv(root, '$fidelity/figma-component-inventory.csv');
  final impls = readCsv(root, '$audit/implementation-registry-final.csv');
  final master = jsonDecode(
    File('${root.path}/$audit/component-master-registry.json')
        .readAsStringSync(),
  ) as Map<String, Object?>;
  final masterByFig = {
    for (final c in (master['components'] as List).cast<Map<String, Object?>>())
      c['figId'] as String: c,
  };
  final families = readCsv(root, '$plan/family-strategy.csv');

  // Re-verify implementations against the working tree.
  final files = {for (final f in scanRuntimeTrees(root)) f.path: f};
  bool present(String name, String file, String kind) {
    final f = files[file];
    if (f == null) return false;
    // Helpers and inline patterns have no class declaration: the file must exist.
    if (kind != 'class' && kind != 'private-class') return true;
    return RegExp('\\b(?:class|enum|mixin|extension)\\s+$name\\b')
        .hasMatch(f.clean);
  }

  final figEntries = [
    for (final f in figma)
      () {
        final m =
            masterByFig[f['figmaComponentId']] ?? const <String, Object?>{};
        return <String, Object?>{
          'figId': f['figmaComponentId'],
          'page': f['pageName'],
          'pageId': f['pageId'],
          'setId': f['setId'],
          'name': f['setName'],
          'variantCount': int.tryParse(f['variantCount'] ?? '') ?? 0,
          'axes': f['axes'],
          'family': m['family'],
          'bucket': m['bucket'],
          'targetLevel': m['targetLevel'],
          'link': f['link'],
        };
      }(),
  ];

  final implEntries = [
    for (final i in impls)
      <String, Object?>{
        'implId': i['implId'],
        'name': i['name'],
        'kind': i['kind'],
        'file': i['file'],
        'level': i['level'],
        'figIds': (i['figIds'] ?? '')
            .split(' ')
            .where((e) => e.isNotEmpty)
            .toList(),
        'present': present(i['name']!, i['file']!, i['kind']!),
      },
  ];

  // Components created after the audit (never edit the audit CSV).
  final addedFile = File(
    '${root.path}/design/registry/implementations-added.json',
  );
  if (addedFile.existsSync()) {
    final added =
        (jsonDecode(addedFile.readAsStringSync())
                as Map<String, Object?>)['implementations']
            as List;
    var n = 0;
    for (final a in added.cast<Map<String, Object?>>()) {
      n++;
      implEntries.add(<String, Object?>{
        'implId': 'IMP-ADD-${n.toString().padLeft(3, '0')}',
        'name': a['name'],
        'kind': a['kind'],
        'file': a['file'],
        'level': a['level'],
        'figIds': (a['figIds'] as List).cast<String>(),
        'present': present(
          a['name']! as String,
          a['file']! as String,
          a['kind']! as String,
        ),
      });
    }
  }

  final doc = <String, Object?>{
    '_generated': 'GENERATED by tool/registry/build.dart - do not edit',
    'schema': 1,
    'figmaFile': masterFileKey,
    'sources': [
      '$fidelity/figma-component-inventory.csv',
      '$audit/implementation-registry-final.csv',
      '$audit/component-master-registry.json',
      '$plan/family-strategy.csv',
      'design/registry/implementations-added.json',
    ],
    'counts': {
      'figma': figEntries.length,
      'implementations': implEntries.length,
      'implementationsPresent': implEntries
          .where((e) => e['present'] == true)
          .length,
      'families': families.length,
    },
    'figma': figEntries,
    'implementations': implEntries,
    'families': [
      for (final f in families)
        {
          'key': f['key'],
          'family': f['family'],
          'wave': f['wave'],
          'order': f['order'],
          'targetLevel': f['targetLevel'],
          'canonical': f['canonical'],
          'actions': f['actions'],
        },
    ],
  };
  return '${const JsonEncoder.withIndent('  ').convert(doc)}\n';
}

void main(List<String> args) {
  final root = Directory.current;
  final text = buildRegistryJson(root);
  final file = File('${root.path}/$out');
  if (args.contains('--check')) {
    final current = file.existsSync()
        ? eolNormalize(file.readAsStringSync())
        : '';
    if (current != text) {
      stderr.writeln(
        'Registry is stale: run `dart run tool/registry/build.dart`.',
      );
      exitCode = 1;
    } else {
      stdout.writeln('Registry is up to date.');
    }
    return;
  }
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(text);
  final j = jsonDecode(text) as Map<String, Object?>;
  stdout.writeln('Wrote $out ${j['counts']}');
}
