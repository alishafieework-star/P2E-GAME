import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    const folder = 'docs/reports/setting/evidence/phase-06/runtime';
    await Directory(folder).create(recursive: true);
    final captures = data?['privacyCaptures'];
    if (captures is! Map || captures.length != 2) {
      throw StateError('Missing native Privacy captures');
    }
    for (final entry in captures.entries) {
      final name = entry.key as String;
      if (!RegExp(r'^phase06-privacy-native-(viewport|points)$')
          .hasMatch(name)) {
        throw StateError('Unexpected native evidence name');
      }
      final value = Map<String, dynamic>.from(entry.value as Map);
      final png = base64Decode(value.remove('png') as String);
      if (png.length < 8 ||
          png[0] != 137 ||
          png[1] != 80 ||
          png[2] != 78 ||
          png[3] != 71) {
        throw StateError('Invalid native PNG');
      }
      await File('$folder/$name.png').writeAsBytes(png);
      await File(
        '$folder/$name.json',
      ).writeAsString('${const JsonEncoder.withIndent('  ').convert(value)}\n');
    }
  },
);
