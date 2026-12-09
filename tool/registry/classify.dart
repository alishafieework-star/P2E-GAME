import 'dart:convert';
import 'dart:io';

import 'build.dart' show readCsv;
import 'registry_lib.dart';

/// Initial classification of hidden patterns and unmapped widget classes (EB-015).
/// Every class gets either a family (a migration target) or a valid Local home.
/// Rules are mechanical and explainable; the owner can override in
/// design/registry/classification-overrides.json (class name -> {disposition, family}).
///
///   dart run tool/registry/classify.dart          # write design/registry/classification.json
///   dart run tool/registry/classify.dart --check
const classificationOut = 'design/registry/classification.json';
const auditData =
    'docs/design-system/component-reconciliation-final-audit/data';

/// Hidden pattern -> owning family (docs/.../data/family-strategy.csv).
const patternFamily = <String, Map<String, String>>{
  'HP-01': {
    'family': 'FAM-13',
    'why': 'Tour tip/step controls belong to Steps, Tour and Pager',
  },
  'HP-02': {
    'family': 'SHEET-HOST',
    'why': 'No Master Set: AppSheet is provisional (D-136); decide a Sheet family before P5',
  },
  'HP-03': {
    'family': 'FAM-05',
    'why': 'Selection Control System (checkbox) shares the selection family',
  },
  'HP-04': {'family': 'FAM-04', 'why': 'Search is a Text Field variant'},
  'HP-05': {
    'family': 'LOCAL',
    'why': 'Category card: no Master Set, single-purpose layout',
  },
  'HP-06': {'family': 'FAM-13', 'why': 'Pager dots (FIG-151) exist'},
  'HP-07': {'family': 'FAM-25', 'why': 'Campaign cards'},
  'HP-08': {
    'family': 'FAM-30',
    'why': 'PlayerAvatar is already L2 (profile/stats)',
  },
  'HP-09': {'family': 'FAM-24', 'why': 'Ratings and Reviews'},
  'HP-10': {'family': 'FAM-11', 'why': 'Price Tag (Points / Icon)'},
  'HP-11': {'family': 'FAM-18', 'why': 'Details, Receipt and Bottom CTA'},
  'HP-12': {
    'family': 'FAM-03',
    'why': 'Status chip is a Badge variant (AppStatusChip merge)',
  },
  'HP-13': {'family': 'FAM-07', 'why': 'Filter chips'},
  'HP-14': {'family': 'FAM-20', 'why': 'Home modules (ReelTile)'},
  'HP-15': {
    'family': 'STATE-PATTERN',
    'why': 'No Figma design (R-009): provisional state pattern',
  },
  'HP-16': {'family': 'SHEET-HOST', 'why': 'Overlaps HP-02'},
};

String classify(Directory root) {
  final files = scanRuntimeTrees(root);
  final byName = <String, List<ScannedFile>>{};
  for (final f in files) {
    for (final m in RegExp(
      r'^(?:abstract\s+|final\s+|base\s+)*class\s+(\w+)',
      multiLine: true,
    ).allMatches(f.clean)) {
      byName.putIfAbsent(m[1]!, () => []).add(f);
    }
  }
  final ovFile = File(
    '${root.path}/design/registry/classification-overrides.json',
  );
  final overrides = ovFile.existsSync()
      ? (jsonDecode(ovFile.readAsStringSync()) as Map).cast<String, Object?>()
      : <String, Object?>{};

  // Which top-level homes reference a class name (a call or type use).
  Set<String> homes(String name, String definedIn) {
    final re = RegExp('\\b$name\\b');
    final out = <String>{};
    for (final f in files) {
      if (f.path == definedIn) continue;
      if (re.hasMatch(f.clean)) out.add(f.layer);
    }
    return out;
  }

  final hidden = readCsv(root, '$auditData/hidden-patterns.csv');
  final hiddenOut = <Map<String, Object?>>[];
  for (final h in hidden) {
    final p =
        patternFamily[h['patternId']] ??
        const {'family': 'UNASSIGNED', 'why': ''};
    final ov = overrides[h['class']] as Map?;
    hiddenOut.add({
      'class': h['class'],
      'file': h['file'],
      'patternId': h['patternId'],
      'family': ov?['family'] ?? p['family'],
      'disposition':
          ov?['disposition'] ??
          (p['family'] == 'LOCAL' ? 'local-valid' : 'migrate-with-family'),
      'present': byName.containsKey(h['class']),
    });
  }

  final unmapped = readCsv(root, '$auditData/unmapped-widget-classes.csv');
  final unmappedOut = <Map<String, Object?>>[];
  for (final u in unmapped) {
    final name = u['name']!;
    final sites = int.tryParse(u['productCallSites'] ?? '') ?? 0;
    final defined = byName[name]?.map((f) => f.path).toSet() ?? <String>{};
    final present = defined.isNotEmpty;
    final ownLayer = u['layer'] ?? '';
    final h = present ? homes(name, defined.first) : <String>{};
    final outside = h.where((l) => l != ownLayer).toSet();
    String disposition;
    String? why;
    final ov = overrides[name] as Map?;
    if (ov != null) {
      disposition = ov['disposition'] as String;
      why = 'owner override';
    } else if (!present) {
      disposition = 'gone';
      why = 'class no longer exists at HEAD';
    } else if (name.startsWith('_')) {
      disposition = 'private-local';
      why = 'file-private; cannot be reused outside its file';
    } else if (sites < 2) {
      disposition = 'local-valid';
      why = 'fewer than two call sites';
    } else if (outside.isEmpty) {
      disposition = 'local-valid';
      why = 'reused only inside its own layer ($ownLayer)';
    } else {
      disposition = 'promote-candidate';
      why =
          'referenced from ${outside.join(', ')} outside $ownLayer: classify in the family cycle (ADR-DS-02)';
    }
    unmappedOut.add({
      'class': name,
      'file': u['file'],
      'layer': ownLayer,
      'callSites': sites,
      'disposition': disposition,
      'why': why,
      'otherLayers': (outside.toList()..sort()),
    });
  }

  int count(List<Map<String, Object?>> l, String d) =>
      l.where((e) => e['disposition'] == d).length;
  final promote = unmappedOut
      .where((e) => e['disposition'] == 'promote-candidate')
      .toList();
  final doc = <String, Object?>{
    '_generated': 'GENERATED by tool/registry/classify.dart - do not edit',
    'schema': 1,
    'summary': {
      'hiddenClasses': hiddenOut.length,
      'hiddenWithFamilyOrLocal': hiddenOut
          .where((e) => e['family'] != 'UNASSIGNED')
          .length,
      'unmappedClasses': unmappedOut.length,
      'unmappedReusedAtLeast2': unmappedOut
          .where((e) => (e['callSites'] as int) >= 2)
          .length,
      'localValid': count(unmappedOut, 'local-valid'),
      'privateLocal': count(unmappedOut, 'private-local'),
      'gone': count(unmappedOut, 'gone'),
      'promoteCandidates': promote.length,
    },
    'hiddenPatterns': {for (final e in patternFamily.entries) e.key: e.value},
    'hidden': hiddenOut,
    'unmapped': unmappedOut,
  };
  return '${const JsonEncoder.withIndent('  ').convert(doc)}\n';
}

void main(List<String> args) {
  final root = Directory.current;
  final text = classify(root);
  final file = File('${root.path}/$classificationOut');
  if (args.contains('--check')) {
    final current = file.existsSync()
        ? file.readAsStringSync().replaceAll('\r\n', '\n')
        : '';
    if (current != text) {
      stderr.writeln(
        'classification is stale: run `dart run tool/registry/classify.dart`.',
      );
      exitCode = 1;
    } else {
      stdout.writeln('classification is up to date.');
    }
    return;
  }
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(text);
  stdout.writeln(
    'Wrote $classificationOut ${(jsonDecode(text) as Map)['summary']}',
  );
}
