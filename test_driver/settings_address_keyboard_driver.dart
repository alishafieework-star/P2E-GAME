import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  timeout: const Duration(minutes: 3),
  responseDataCallback: (data) async {
    final folder =
        Platform.environment['SETTINGS_KEYBOARD_EVIDENCE'] ??
        'docs/reports/setting/evidence/phase-07/runtime';
    final captures = data?['addressKeyboardCaptures'];
    if (captures is! Map || captures.length != 4) {
      throw StateError('Missing native address keyboard captures');
    }
    await Directory(folder).create(recursive: true);
    for (final entry in captures.entries) {
      final name = entry.key as String;
      if (!RegExp(r'^phase07-(details|manual)(-postal)?-native-keyboard$')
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
