import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    final value = data?['legacyGallery'];
    if (value is! Map ||
        !RegExp(r'^[a-f0-9]{32}$').hasMatch(value['runId'].toString()) ||
        !RegExp(r'^[a-f0-9]{64}$')
            .hasMatch(value['expectedPngSha256'].toString())) {
      throw StateError('Missing native legacy-gallery evidence');
    }
    await File(
      'docs/reports/setting/evidence/phase-03/phase03-legacy-gallery-driver.json',
    ).writeAsString('${const JsonEncoder.withIndent('  ').convert(value)}\n');
  },
);
