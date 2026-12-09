import 'dart:convert';
import 'dart:io';

import 'registry_lib.dart';

/// Builds design/registry/node-map.json: every Figma identity literal found in code
/// (old file key, set/variant node id, raw names) mapped to a Master Component Set.
/// Read-only on Figma: it uses names recorded in code plus the Master inventory in
/// design/registry/components.json. Ambiguity is reported, never guessed (ADR-DS-04).
///
///   dart run tool/registry/node_map.dart           # write
///   dart run tool/registry/node_map.dart --check   # fail when stale
const nodeMapOut = 'design/registry/node-map.json';

String norm(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'\s*-\s*(dark|light)\s*mode\b'), '')
    .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
    .trim();

String? _first(String window, String key) {
  // Dart source uses key: 'v'; generated JSON-like data uses "key": "v".
  final m = RegExp('["\']?\\b$key["\']?\\s*:\\s*["\']([^"\']*)["\']')
      .firstMatch(window);
  return m?[1];
}

class Binding {
  Binding(
    this.fileKey,
    this.nodeId,
    this.setId,
    this.setName,
    this.variantName,
    this.componentId,
  );
  final String fileKey;
  final String? nodeId;
  final String? setId;
  final String setName;
  final String variantName;
  final String? componentId;
}

/// Lexical extraction: each fileKey literal anchors a window around its identity call.
List<(String file, Binding b)> extractBindings(List<ScannedFile> files) {
  // A key is either a string literal or a `DesignSource.legacy*FileKey` symbol (P3).
  final keyRe = RegExp(
    '[\'"](${historicalFileKeys.join('|')})[\'"]|DesignSource\\.(legacy\\w+FileKey)',
  );
  final out = <(String, Binding)>[];
  for (final f in files) {
    if (f.path.contains('/identity/generated/')) continue;
    final text = f.clean;
    final hits = keyRe.allMatches(text).toList();
    for (var i = 0; i < hits.length; i++) {
      final m = hits[i];
      final from = (m.start - 260).clamp(0, text.length);
      final nextAnchor = i + 1 < hits.length ? hits[i + 1].start : text.length;
      final to = (m.end + 520).clamp(0, nextAnchor);
      final before = text.substring(from, m.start);
      final after = text.substring(m.end, to);
      final cut = before.lastIndexOf('componentId');
      final window = '${cut >= 0 ? before.substring(cut) : ''}${m[0]}$after';
      final variantId =
          _first(window, 'variantId') ??
          _first(window, 'nodeId') ??
          _first(window, 'figmaNodeId');
      final setId = _first(window, 'componentSetId') ?? _first(window, 'setId');
      out.add((
        f.path,
        Binding(
          m[1] ?? legacyFileKeySymbols[m[2]!]!,
          variantId,
          setId,
          _first(window, 'rawSetName') ??
              _first(window, 'setName') ??
              _first(window, 'name') ??
              '',
          _first(window, 'rawVariantName') ??
              _first(window, 'variantName') ??
              '',
          _first(window, 'componentId'),
        ),
      ));
    }
  }
  return out;
}

String buildNodeMapJson(Directory root) {
  final registry = jsonDecode(
    File('${root.path}/design/registry/components.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final sets = (registry['figma'] as List).cast<Map<String, Object?>>();
  final byName = <String, List<Map<String, Object?>>>{};
  final bySetId = <String, Map<String, Object?>>{};
  for (final s in sets) {
    byName.putIfAbsent(norm(s['name'] as String), () => []).add(s);
    bySetId[s['setId'] as String] = s;
  }

  // Hand-verified entries (live read-only get_metadata on Master), keyed by "fileKey|nodeId".
  final overridesFile = File(
    '${root.path}/design/registry/node-map-overrides.json',
  );
  final overrides = overridesFile.existsSync()
      ? (jsonDecode(overridesFile.readAsStringSync()) as Map)
            .cast<String, Object?>()
      : <String, Object?>{};
  final grouped = <String, Map<String, Object?>>{};
  for (final (file, b) in extractBindings(scanRuntimeTrees(root))) {
    final id = b.setId ?? b.nodeId ?? '';
    final key = '${b.fileKey}|$id|${b.setName}|${b.variantName}';
    final e = grouped.putIfAbsent(key, () {
      String status;
      String method;
      Map<String, Object?>? target;
      String? note;
      final byId = bySetId[b.setId ?? ''] ?? bySetId[b.nodeId ?? ''];
      final named = b.setName.isEmpty ? null : byName[norm(b.setName)];
      final manual = overrides['${b.fileKey}|${b.nodeId}'] as Map?;
      final isIcon =
          b.setName.startsWith('Icon=') ||
          b.variantName.startsWith('Icon=') ||
          file.contains('/icons/generated/');
      if (manual != null) {
        status = manual['status'] as String;
        method = 'manual-live';
        note = manual['note'] as String?;
      } else if (isIcon) {
        status = 'mapped';
        method = 'icon-library';
        note = 'Variant inside Master Icons frames Outline 14466:880 / Fill 14466:925 (frame existence read live 2026-12-06); per-icon node check belongs to P3.';
      } else if (b.nodeId == null && b.setId == null && b.setName.isEmpty) {
        status = 'dynamic';
        method = 'none';
        note = 'fileKey is a constant; node ids are runtime variables, not statically mappable. The P3 Resolver replaces them.';
      } else if (byId != null) {
        status = 'mapped';
        method = 'id';
        target = byId;
      } else if (named != null && named.length == 1) {
        status = 'mapped';
        method = 'name';
        target = named.single;
      } else if (named != null && named.length > 1) {
        status = 'ambiguous';
        method = 'name';
        note =
            'name matches ${named.length} Master sets: ${named.map((s) => s['figId']).join(' ')}';
      } else if (b.setName.isEmpty) {
        status = 'ambiguous';
        method = 'none';
        note = 'no recorded name (screen, frame or unnamed node); resolve in P3 with get_metadata';
      } else {
        status = 'no-equivalent';
        method = 'name';
        note = 'recorded name has no Master Component Set (frame, instance or local design)';
      }
      return <String, Object?>{
        'oldFileKey': b.fileKey,
        'oldNodeId': b.nodeId,
        'oldSetId': b.setId,
        'rawSetName': b.setName,
        'rawVariantName': b.variantName,
        'componentId': b.componentId,
        'status': status,
        'method': method,
        if (target != null) 'masterSetId': target['setId'],
        if (target != null) 'figId': target['figId'],
        if (target != null) 'masterName': target['name'],
        'note': ?note,
        'files': <String>[],
        'occurrences': 0,
      };
    });
    (e['files'] as List<String>).add(file);
    e['occurrences'] = (e['occurrences'] as int) + 1;
  }

  final entries = grouped.values.toList();
  for (final e in entries) {
    e['files'] = (e['files'] as List<String>).toSet().toList()..sort();
  }
  entries.sort(
    (
      a,
      b,
    ) => '${a['oldFileKey']}|${a['oldSetId'] ?? a['oldNodeId']}|${a['rawSetName']}|${a['rawVariantName']}'
        .compareTo(
          '${b['oldFileKey']}|${b['oldSetId'] ?? b['oldNodeId']}|${b['rawSetName']}|${b['rawVariantName']}',
        ),
  );

  int count(String s) => entries.where((e) => e['status'] == s).length;
  final total = entries.length;
  final occ = entries.fold<int>(0, (a, e) => a + (e['occurrences'] as int));
  final occAmbiguous = entries
      .where((e) => e['status'] == 'ambiguous')
      .fold<int>(0, (a, e) => a + (e['occurrences'] as int));
  final doc = <String, Object?>{
    '_generated': 'GENERATED by tool/registry/node_map.dart - do not edit',
    'schema': 1,
    'masterFile': masterFileKey,
    'idStability': 'Sampled live on Master 2026-12-06: set ids from the old copy exist unchanged in Master (3/3: 14466:880, 18618:11749, 18436:1611). Treat as likely, verify per id in P3.',
    'summary': {
      'entries': total,
      'occurrences': occ,
      'mapped': count('mapped'),
      'noEquivalent': count('no-equivalent'),
      'dynamic': count('dynamic'),
      'ambiguous': count('ambiguous'),
      'unambiguousEntriesPercent': total == 0
          ? 100
          : ((total - count('ambiguous')) * 1000 ~/ total) / 10,
      'staticallyResolvedPercent': total == 0
          ? 100
          : ((total - count('ambiguous') - count('dynamic')) * 1000 ~/ total) /
                10,
      'unambiguousOccurrencesPercent': occ == 0
          ? 100
          : ((occ - occAmbiguous) * 1000 ~/ occ) / 10,
    },
    'entries': entries,
  };
  return '${const JsonEncoder.withIndent('  ').convert(doc)}\n';
}

void main(List<String> args) {
  final root = Directory.current;
  final text = buildNodeMapJson(root);
  final file = File('${root.path}/$nodeMapOut');
  if (args.contains('--check')) {
    final current = file.existsSync()
        ? file.readAsStringSync().replaceAll('\r\n', '\n')
        : '';
    if (current != text) {
      stderr.writeln(
        'node-map is stale: run `dart run tool/registry/node_map.dart`.',
      );
      exitCode = 1;
    } else {
      stdout.writeln('node-map is up to date.');
    }
    return;
  }
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(text);
  final j = jsonDecode(text) as Map<String, Object?>;
  stdout.writeln('Wrote $nodeMapOut ${j['summary']}');
}
