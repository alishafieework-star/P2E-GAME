import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    const root = 'docs/reports/setting/evidence/phase-06';
    final runId = data?['legalRunId'];
    final captures = data?['legalCaptures'];
    if (runId is! String ||
        !RegExp(r'^[a-f0-9]{32}$').hasMatch(runId) ||
        captures is! Map ||
        captures.length != 4) {
      throw StateError('Missing current native Legal evidence');
    }
    await Directory('$root/runtime').create(recursive: true);
    for (final entry in captures.entries) {
      final name = entry.key as String;
      if (!RegExp(r'^(terms|privacy)-(top|end)$').hasMatch(name)) {
        throw StateError('Unexpected Legal capture name');
      }
      final metadata = Map<String, dynamic>.from(entry.value as Map);
      if (metadata['runId'] != runId) throw StateError('Stale Legal capture');
      final png = base64Decode(metadata.remove('png') as String);
      const signature = [137, 80, 78, 71, 13, 10, 26, 10];
      if (png.length < 8 ||
          List.generate(8, (i) => png[i] == signature[i]).contains(false)) {
        throw StateError('Invalid Legal PNG');
      }
      await File('$root/runtime/phase06-legal-native-$name.png')
          .writeAsBytes(png);
      await File('$root/runtime/phase06-legal-native-$name.json').writeAsString(
        '${const JsonEncoder.withIndent('  ').convert(metadata)}\n',
      );
    }
    await File('$root/phase06-legal-native-driver.json').writeAsString(
      '${const JsonEncoder.withIndent('  ').convert({'runId': runId, 'checks': data?['legalChecks'], 'captures': captures.keys.toList()})}\n',
    );
  },
);
