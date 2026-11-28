import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  const root = 'docs/reports/figma-mission/implementation/live';
  await Directory(root).create(recursive: true);
  await integrationDriver(
    writeResponseOnFailure: true,
    onScreenshot: (name, bytes, [args]) async {
      if (!RegExp(r'^[a-z0-9-]+$').hasMatch(name)) return false;
      await File('$root/repair-$name.png').writeAsBytes(bytes);
      return true;
    },
    responseDataCallback: (data) async {
      final result = Map<String, dynamic>.from(data ?? {});
      result.remove('screenshots');
      await File('$root/repair-live-results.json')
          .writeAsString(const JsonEncoder.withIndent('  ').convert(result));
    },
  );
}
