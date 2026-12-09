// Generates the Figma Master Filled Button paints (OD-03: Master wins).
// Source: design/registry/master-button-paints.json (read-only Master capture).
import 'dart:io';

import 'generate_buttons.dart' as helpers;

const source = 'design/registry/master-button-paints.json';
const out =
    'packages/design_system/lib/src/tokens/generated/components/button_master_tokens.g.dart';

String _color(String hex) => 'Color(0xff${hex.substring(1)})';

Future<void> main(List<String> args) async {
  final data = helpers.readJson(source);
  if (data['readOnly'] != true) {
    throw StateError('Master capture must be read-only evidence');
  }
  final filled = helpers.object(data['filled']);
  final fill = helpers.object(filled['fill']);
  final label = helpers.object(filled['label']);
  final text = await helpers.format('''
// GENERATED – do not edit
// Source: $source (Figma Master ${data['fileKey']}, read-only; variables on node ${filled['nodeId']}).
// Snapshot: Master capture ${data['capturedAt']}.
// Layer: component (L1)
import 'dart:ui';

/// Filled Button paints of the Figma Master. Master binds the theme-independent
/// palette variables, so Light and Dark share them (OD-03: Master wins).
abstract final class ButtonMasterTokens {
  /// ${fill['variable']}
  static const filledFill = ${_color(fill['hex'] as String)};

  /// ${label['variable']}
  static const filledLabel = ${_color(label['hex'] as String)};
}
''');
  final file = File(out);
  if (args.contains('--check')) {
    if (!file.existsSync() ||
        file.readAsStringSync().replaceAll('\r\n', '\n') != text) {
      throw StateError('Stale Master Button tokens');
    }
    return;
  }
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(text);
}
