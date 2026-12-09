// T3 size parity (ADR-DS-10, threshold ±0px): every Button variant the code
// renders has the height of its Figma Master variant. The Master side is the
// read-only capture in design/registry/master-variants.json (2026-12-07).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

Map<String, Map<String, Object?>> _masterVariants() {
  final json = jsonDecode(
    File('../../design/registry/master-variants.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return {
    for (final set in (json['sets'] as List).cast<Map<String, Object?>>())
      for (final v in (set['variants'] as List).cast<Map<String, Object?>>())
        v['id'] as String: {
          ...v,
          'setId': set['setId'],
          'setName': set['name'],
        },
  };
}

void main() {
  final master = _masterVariants();

  test('Master capture is read-only evidence of the Button family', () {
    final json = jsonDecode(
      File('../../design/registry/master-variants.json').readAsStringSync(),
    ) as Map<String, Object?>;
    expect(json['fileKey'], DesignSource.masterFileKey);
    expect(json['readOnly'], isTrue);
    expect(master, isNotEmpty);
  });

  for (final input in ButtonSpec.all) {
    for (final brightness in Brightness.values) {
      test(
        '${input.id} ${brightness.name} height equals the Master variant',
        () {
          final spec = ButtonSpec.lookup(
            family: input.family,
            size: input.size,
            type: input.type,
            brightness: brightness,
          );
          final ref = ComponentSource.resolveLegacy(spec.id);
          expect(ref, isNotNull, reason: 'no Master variant for ${spec.id}');
          final variant = master[ref!.nodeId];
          expect(
            variant,
            isNotNull,
            reason: 'Master capture lacks ${ref.nodeId}',
          );
          expect(variant!['setId'], ref.setId);
          expect(
            spec.height,
            (variant['height']! as num).toDouble(),
            reason:
                '${ref.setName} ${ref.variantName} (${ref.nodeId}) is '
                '${variant['height']} high in Master',
          );
        },
      );
    }
  }

  // Persian twins: Language=FA variants keep the English frame height (±0px).
  var faChecked = 0;
  for (final input in ButtonSpec.all) {
    final ref = ComponentSource.resolveLegacyFa(input.id);
    if (ref == null) continue;
    faChecked++;
    test('${input.id} FA height equals the Master ${ref.variantName}', () {
      final variant = master[ref.nodeId];
      expect(variant, isNotNull, reason: 'Master capture lacks ${ref.nodeId}');
      expect(variant!['setId'], ref.setId);
      expect(
        input.height,
        (variant['height']! as num).toDouble(),
        reason: '${ref.setName} ${ref.variantName} (${ref.nodeId})',
      );
    });
  }

  test('FA mapping covers the sets that Master has FA twins for', () {
    expect(faChecked, 60);
  });
}
