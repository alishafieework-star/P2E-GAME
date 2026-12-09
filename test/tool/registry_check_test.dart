import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/registry/build.dart' show parseCsv;
import '../../tool/registry/check.dart';
import '../../tool/registry/registry_lib.dart';

void main() {
  late Directory root;
  setUp(() => root = Directory.systemTemp.createTempSync('p2e-registry-'));
  tearDown(() => root.deleteSync(recursive: true));
  void write(String name, String body) {
    final file = File('${root.path}/$name');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(body);
  }

  group('parseCsv', () {
    test('handles BOM, quotes, commas and CRLF', () {
      final rows = parseCsv('﻿a,b\r\n1,"x, ""y"""\r\n2,z\r\n');
      expect(rows, [
        ['a', 'b'],
        ['1', 'x, "y"'],
        ['2', 'z'],
      ]);
    });
  });

  group('rules', () {
    test('R-DS-01 flags a feature-named token import in an L1 component', () {
      write(
        '$dsSrc/components/chips/chip.dart',
        "import '../../tokens/generated/games_components.g.dart';\n"
            "import '../../tokens/generated/button_tokens.g.dart';\n",
      );
      final r = ruleDs01(scanRuntimeTrees(root));
      expect(r.count, 1);
      expect(r.items.single, contains('games_components.g.dart'));
    });

    test('R-DS-01 accepts tokens under generated/components/', () {
      write(
        '$dsSrc/components/fields/s.dart',
        "import '../../tokens/generated/components/control_tokens.g.dart';\n",
      );
      expect(ruleDs01(scanRuntimeTrees(root)).count, 0);
    });

    test('R-DS-01 accepts the component own generated spec', () {
      write(
        '$dsSrc/components/buttons/b.dart',
        "import '../../tokens/specs/generated/app_button_spec.g.dart';\n",
      );
      expect(ruleDs01(scanRuntimeTrees(root)).count, 0);
    });

    test('R-DS-02 flags feature token exports from the barrel', () {
      write(
        dsBarrel,
        "export 'src/tokens/generated/shop_components_tokens.g.dart';\n"
        "export 'src/tokens/generated/skin_roles.g.dart';\n",
      );
      expect(ruleDs02(scanRuntimeTrees(root)).count, 1);
    });

    test('R-DS-02 ignores generated identity sources in the barrel', () {
      write(
        dsBarrel,
        "export 'src/identity/generated/design_source.g.dart';\n"
        "export 'src/identity/generated/component_source.g.dart';\n",
      );
      expect(ruleDs02(scanRuntimeTrees(root)).count, 0);
    });

    test('R-DS-04 flags Riverpod and go_router in L2 only', () {
      write(
        'lib/shared/widgets/a.dart',
        "import 'package:flutter_riverpod/flutter_riverpod.dart';\n"
            "import 'package:go_router/go_router.dart';\n",
      );
      write(
        'lib/features/x/src/b.dart',
        "import 'package:go_router/go_router.dart';\n",
      );
      expect(ruleDs04(scanRuntimeTrees(root)).count, 2);
    });

    test(
      'R-ID-01 counts key literals, ignores comments and generated identity',
      () {
        write(
          'lib/a.dart',
          "const k = '7PGTHT5CQzbTsWZQnPIQce';\n// '7PGTHT5CQzbTsWZQnPIQce'\n",
        );
        write(
          '$dsSrc/identity/generated/design_source.g.dart',
          "const m = '$masterFileKey';\n",
        );
        expect(ruleId01(scanRuntimeTrees(root)).count, 1);
      },
    );

    test('R-REG-01 flags unregistered public widget classes only', () {
      write(
        '$dsSrc/components/x/a.dart',
        'class AppA extends StatelessWidget {}\nclass _Hidden extends StatelessWidget {}\n',
      );
      final files = scanRuntimeTrees(root);
      expect(ruleReg01(files, {}).count, 1);
      expect(ruleReg01(files, {'AppA'}).count, 0);
    });

    test('R-TOK-01 requires Source, Snapshot and Layer in the header', () {
      write(
        '$dsSrc/tokens/generated/ok.g.dart',
        '// Source: a\n// Snapshot: b\n// Layer: core\n',
      );
      write('$dsSrc/tokens/generated/old.g.dart', '// Source: a\n');
      final r = ruleTok01(scanRuntimeTrees(root));
      expect(r.items, ['$dsSrc/tokens/generated/old.g.dart']);
    });

    test('R-DOC-01 finds stale lib/ui references in agent files', () {
      write('AGENTS.md', 'see lib/ui/tokens\n');
      write('docs/agents/rules/r.md', 'clean\n');
      expect(ruleDoc01(root).items, ['AGENTS.md:1']);
    });
  });

  group('ratchet', () {
    // Mode behavior is tested with explicit modes; production modes are all
    // `error` since P7 (D-451).
    const modes = {
      'R-DS-01': 'ratchet',
      'R-ID-01': 'ratchet',
      'R-DOC-01': 'error',
      'R-REG-02': 'warn',
    };
    Map<String, Object?> baseline(Map<String, int> counts) => {
      'rules': {
        for (final e in counts.entries) e.key: {'count': e.value},
      },
    };

    test('passes at baseline and when violations drop', () {
      expect(
        compare(
          [RuleResult('R-DS-01', 18, const [])],
          baseline({'R-DS-01': 18}),
          modes: modes,
        ),
        isEmpty,
      );
      expect(
        compare(
          [RuleResult('R-DS-01', 5, const [])],
          baseline({'R-DS-01': 18}),
          modes: modes,
        ),
        isEmpty,
      );
    });

    test('fails when a ratchet rule grows', () {
      final f = compare(
        [RuleResult('R-ID-01', 452, const [])],
        baseline({'R-ID-01': 451}),
        modes: modes,
      );
      expect(f.single, contains('R-ID-01'));
    });

    test('fails on an error rule and on a missing baseline', () {
      expect(
        compare(
          [RuleResult('R-DOC-01', 1, const [])],
          baseline({}),
          modes: modes,
        ),
        isNotEmpty,
      );
      expect(
        compare(
          [RuleResult('R-DS-01', 0, const [])],
          baseline({}),
          modes: modes,
        ),
        isNotEmpty,
      );
    });

    test('warn rules never fail', () {
      expect(
        compare(
          [RuleResult('R-REG-02', 9, const [])],
          baseline({}),
          modes: modes,
        ),
        isEmpty,
      );
    });

    test('every measured production rule is error (P7)', () {
      for (final e in ruleModes.entries) {
        expect(
          e.value,
          e.key == 'R-CMP-01' ? 'static' : 'error',
          reason: e.key,
        );
      }
    });

    test('buildBaseline never raises a count without allowIncrease', () {
      final prev = baseline({'R-DS-01': 18});
      final next = buildBaseline(
        [RuleResult('R-DS-01', 30, const [])],
        prev,
        allowIncrease: false,
      );
      expect(((next['rules'] as Map)['R-DS-01'] as Map)['count'], 18);
    });
  });
}
