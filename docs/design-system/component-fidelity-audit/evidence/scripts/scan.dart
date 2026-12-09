// Read-only static scan of the Flutter repo. Writes JSON to args[1].
import 'dart:convert';
import 'dart:io';

final widgetRe = RegExp(
    r'^(?:abstract\s+|final\s+|base\s+|sealed\s+)*class\s+(\w+)(?:<[^>{]*>)?\s+extends\s+(StatelessWidget|StatefulWidget|ConsumerWidget|ConsumerStatefulWidget|HookWidget|SingleChildRenderObjectWidget|LeafRenderObjectWidget|MultiChildRenderObjectWidget|InheritedWidget|ImplicitlyAnimatedWidget|AnimatedWidget|CustomPainter|RenderObjectWidget|ProxyWidget|InheritedNotifier\b[^{]*|\w+Widget)\b',
    multiLine: true);

String layerOf(String p) {
  if (p.startsWith('packages/design_system/lib/src/')) return 'DS(package)';
  if (p.startsWith('lib/shared/widgets/')) return 'shared/widgets';
  if (p.startsWith('lib/shared/')) return 'shared/other';
  if (p.startsWith('lib/features/')) {
    final f = p.split('/')[2];
    return 'feature:$f';
  }
  if (p.startsWith('lib/app/')) return 'app';
  if (p.startsWith('lib/core/')) return 'core';
  if (p.startsWith('apps/design_system_viewer/')) return 'viewer';
  return 'other';
}

void main(List<String> args) {
  final root = args[0];
  final files = <String, String>{};
  for (final dir in ['lib', 'packages/design_system/lib', 'apps/design_system_viewer/lib']) {
    final d = Directory('$root/$dir');
    if (!d.existsSync()) continue;
    for (final f in d.listSync(recursive: true)) {
      if (f is File && f.path.endsWith('.dart')) {
        final rel = f.path.substring(root.length + 1).replaceAll('\\', '/');
        files[rel] = f.readAsStringSync();
      }
    }
  }
  final widgets = <Map<String, Object?>>[];
  for (final e in files.entries) {
    if (e.key.endsWith('.g.dart')) continue;
    for (final m in widgetRe.allMatches(e.value)) {
      final line = '\n'.allMatches(e.value.substring(0, m.start)).length + 1;
      widgets.add({
        'name': m.group(1),
        'base': m.group(2)!.split(RegExp(r'[\s<]'))[0],
        'file': e.key,
        'line': line,
        'private': m.group(1)!.startsWith('_'),
        'layer': layerOf(e.key),
      });
    }
  }
  // usage counts for public widgets in lib + package (excluding viewer, tests)
  final prodFiles = files.entries
      .where((e) => !e.key.startsWith('apps/') && !e.key.endsWith('.g.dart'))
      .toList();
  for (final w in widgets) {
    if (w['private'] == true) {
      // count within own file
      final name = w['name'] as String;
      final src = files[w['file']]!;
      w['uses'] = RegExp('\\b${RegExp.escape(name)}\\s*(\\(|\\.)').allMatches(src).length;
      continue;
    }
    final name = w['name'] as String;
    final re = RegExp('\\b${RegExp.escape(name)}\\s*(\\(|\\.[a-z]\\w*\\s*\\()');
    var total = 0;
    final consumers = <String>{};
    final usedFiles = <String>[];
    for (final e in prodFiles) {
      final c = re.allMatches(e.value).length;
      if (c == 0) continue;
      var n = c;
      if (e.key == w['file']) {
        // subtract constructor declarations like `const Name({`
        n -= RegExp('(const\\s+)?${RegExp.escape(name)}(\\.\\w+)?\\(\\s*\\{').allMatches(e.value).length;
        if (n <= 0) continue;
      }
      total += n;
      consumers.add(layerOf(e.key));
      usedFiles.add(e.key);
    }
    var viewer = 0;
    for (final e in files.entries.where((e) => e.key.startsWith('apps/'))) {
      viewer += re.allMatches(e.value).length;
    }
    w['uses'] = total;
    w['consumers'] = consumers.toList()..sort();
    w['usedFiles'] = usedFiles.length;
    w['usedFilesSample'] = usedFiles.take(6).toList();
    w['viewerUses'] = viewer;
  }
  // identity per file
  final identityFiles = <String>{};
  for (final e in files.entries) {
    if (RegExp(r'ElementIdentity\b|elementId\s*:|UiIdentity').hasMatch(e.value)) identityFiles.add(e.key);
  }
  for (final w in widgets) {
    w['fileHasIdentity'] = identityFiles.contains(w['file']);
  }
  // pattern scans in features/shared/app
  final patterns = <String, RegExp>{
    'rawColorHex': RegExp(r'Color\(0x[0-9A-Fa-f]{6,8}\)'),
    'materialColors': RegExp(r'\bColors\.\w+'),
    'iconsMaterial': RegExp(r'\b(Icons|CupertinoIcons)\.\w+'),
    'literalFontSize': RegExp(r'fontSize:\s*\d'),
    'literalEdgeInsets': RegExp(r'EdgeInsets(Directional)?\.(all|symmetric|only|fromLTRB|fromSTEB)\(\s*(\w+:\s*)?\d'),
    'literalRadius': RegExp(r'(BorderRadius(Directional)?\.(circular|all)|Radius\.circular)\(\s*\d'),
    'literalDuration': RegExp(r'Duration\(\s*(milliseconds|seconds|microseconds):\s*\d'),
    'literalSizedBox': RegExp(r'SizedBox\(\s*(width|height):\s*\d'),
    'physicalEdgeInsets': RegExp(r'EdgeInsets\.(only\([^)]*\b(left|right):|fromLTRB)'),
    'physicalAlignment': RegExp(r'Alignment\.(centerLeft|centerRight|topLeft|topRight|bottomLeft|bottomRight)'),
    'physicalTextAlign': RegExp(r'TextAlign\.(left|right)\b'),
    'positionedPhysical': RegExp(r'Positioned\([^)]*\b(left|right):'),
    'platformBranch': RegExp(r'Platform\.is\w+|defaultTargetPlatform'),
    'bannedMaterial': RegExp(r'\b(ElevatedButton|FilledButton|OutlinedButton|TextButton|IconButton|TextField|TextFormField|Card|Chip|Switch|SwitchListTile|Checkbox|Radio|AlertDialog|showDialog|showModalBottomSheet|SnackBar|AppBar)\s*[\(.<]'),
    'overrideTag': RegExp(r'//\s*OVERRIDE\(O-\d+\)'),
    'physicalTag': RegExp(r'//\s*PHYSICAL'),
    'boxShadow': RegExp(r'BoxShadow\('),
    'gestureDetector': RegExp(r'\b(GestureDetector|InkWell)\('),
    'dsSrcImport': RegExp(r"package:p2e_design_system/src/"),
    'crossFeatureSrcImport': RegExp(r"features/(\w+)/src/"),
  };
  final scan = <String, Map<String, Object?>>{};
  for (final pn in patterns.keys) {
    scan[pn] = {'total': 0, 'byLayer': <String, int>{}, 'topFiles': <String, int>{}};
  }
  for (final e in files.entries) {
    if (e.key.endsWith('.g.dart')) continue;
    final layer = layerOf(e.key);
    for (final pe in patterns.entries) {
      var c = pe.value.allMatches(e.value).length;
      if (pe.key == 'crossFeatureSrcImport' && layer.startsWith('feature:')) {
        final own = layer.substring(8);
        c = pe.value
            .allMatches(e.value)
            .where((m) => m.group(1) != own && e.value.substring(0, m.start).split('\n').last.trimLeft().startsWith('import'))
            .length;
      } else if (pe.key == 'crossFeatureSrcImport') {
        c = pe.value
            .allMatches(e.value)
            .where((m) => e.value.substring(0, m.start).split('\n').last.trimLeft().startsWith('import'))
            .length;
      }
      if (c == 0) continue;
      final s = scan[pe.key]!;
      s['total'] = (s['total'] as int) + c;
      final bl = s['byLayer'] as Map<String, int>;
      bl[layer] = (bl[layer] ?? 0) + c;
      (s['topFiles'] as Map<String, int>)[e.key] = c;
    }
  }
  for (final s in scan.values) {
    final tf = s['topFiles'] as Map<String, int>;
    final sorted = tf.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    s['fileCount'] = tf.length;
    s['topFiles'] = {for (final e in sorted.take(15)) e.key: e.value};
  }
  // file sizes
  final big = files.entries.where((e) => !e.key.endsWith('.g.dart')).map((e) => MapEntry(e.key, '\n'.allMatches(e.value).length)).toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  // DS exports
  final dsLib = files['packages/design_system/lib/design_system.dart'] ?? '';
  File(args[1]).writeAsStringSync(const JsonEncoder.withIndent(' ').convert({
    'fileCount': files.length,
    'widgets': widgets,
    'scan': scan,
    'largestFiles': {for (final e in big.take(30)) e.key: e.value},
    'dsExports': RegExp(r"export\s+'([^']+)'").allMatches(dsLib).map((m) => m.group(1)).toList(),
  }));
  stdout.writeln('files=${files.length} widgets=${widgets.length}');
}
