import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/registry/identity.dart';
import '../../tool/registry/node_map.dart';
import '../../tool/registry/registry_lib.dart';

void main() {
  late Directory root;
  setUp(() => root = Directory.systemTemp.createTempSync('p2e-identity-'));
  tearDown(() => root.deleteSync(recursive: true));

  test('DesignSource declares the Master key and every legacy symbol once', () {
    final text = buildDesignSource();
    expect(text, contains("masterFileKey = '$masterFileKey'"));
    for (final e in legacyFileKeySymbols.entries) {
      expect(text, contains("static const ${e.key} = '${e.value}';"));
    }
    expect(
      legacyFileKeySymbols.values.toSet(),
      historicalFileKeys,
      reason: 'every historical key needs a DesignSource symbol',
    );
  });

  test('node map resolves a DesignSource symbol like the old literal', () {
    final dir = Directory('${root.path}/lib')..createSync(recursive: true);
    File('${dir.path}/a.dart').writeAsStringSync(
      'final x = Id(\n'
      "  componentId: 'c.one',\n"
      '  fileKey: DesignSource.legacyGamesFileKey,\n'
      "  variantId: '1:2',\n"
      "  rawSetName: 'Switch',\n"
      ');\n',
    );
    final bindings = extractBindings(scanRuntimeTrees(root));
    expect(
      bindings.single.$2.fileKey,
      legacyFileKeySymbols['legacyGamesFileKey'],
    );
    expect(bindings.single.$2.nodeId, '1:2');
  });
}
