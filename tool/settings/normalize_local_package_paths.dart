import 'dart:convert';
import 'dart:io';

/// Normalize generated package URIs without changing dependency resolution.
/// Flutter3.47's lightweight-engine runner reads relative roots against the
/// project directory instead of package_config.json. Absolute file URIs are
/// valid package_config data and avoid that tool-only relocation error.
void main() {
  for (final path in [
    '.dart_tool/package_config.json',
    'packages/design_system/.dart_tool/package_config.json',
    'apps/design_system_viewer/.dart_tool/package_config.json',
  ]) {
    final file = File(path).absolute;
    final config = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    for (final package in config['packages'] as List) {
      final root = Uri.parse(package['rootUri'] as String);
      if (!root.isAbsolute) {
        package['rootUri'] = file.uri.resolveUri(root).toString();
      }
    }
    file.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(config)}\n',
    );
    stdout.writeln('Normalized generated package paths: $path');
  }
}
