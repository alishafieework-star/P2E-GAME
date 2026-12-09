// Phase 1.5 read-only deep AST scan (unresolved parse). Writes ONE json to a path outside the repo or inside the
// mission evidence folder. Never edits source.
// Captures, per file: imports, classes (fields, ctor params, mixins, State link), Widget helpers, every capitalized
// constructor call (callee, args, parent class/member, parent call), widget-tree shape signatures of every subtree with
// >= 3 constructor nodes (for hidden/nested duplication), visual property expressions (color, padding, radius, text
// style, size, duration, curve, gradient, shadow ...), identity params/args, animation usage.
// Usage: dart run astscan2.dart <repoRoot> <out.json>
import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

const widgetBases = {
  'StatelessWidget', 'StatefulWidget', 'ConsumerWidget', 'ConsumerStatefulWidget', 'HookWidget', 'HookConsumerWidget',
  'SingleChildRenderObjectWidget', 'LeafRenderObjectWidget', 'MultiChildRenderObjectWidget', 'InheritedWidget',
  'ImplicitlyAnimatedWidget', 'AnimatedWidget', 'CustomPainter', 'CustomClipper', 'RenderObjectWidget', 'ProxyWidget',
  'InheritedNotifier', 'InheritedModel', 'StatefulHookWidget', 'StatefulHookConsumerWidget', 'ShapeBorder', 'OutlinedBorder',
};
const visualKeys = {
  'color', 'backgroundColor', 'foregroundColor', 'borderColor', 'fillColor', 'textColor', 'iconColor', 'shadowColor',
  'padding', 'margin', 'borderRadius', 'radius', 'border', 'side', 'shape', 'gradient', 'boxShadow', 'shadows',
  'style', 'fontSize', 'fontWeight', 'height', 'width', 'size', 'letterSpacing', 'fontFamily', 'duration',
  'reverseDuration', 'curve', 'opacity', 'elevation', 'spacing', 'runSpacing', 'mainAxisSpacing', 'crossAxisSpacing',
  'constraints', 'alignment', 'strokeWidth', 'blurRadius', 'offset', 'decoration', 'clipBehavior', 'textAlign',
  'minHeight', 'maxHeight', 'minWidth', 'maxWidth', 'gap', 'dimension',
};
const childKeys = {'child', 'children', 'title', 'subtitle', 'leading', 'trailing', 'icon', 'label', 'content', 'body', 'header', 'footer', 'prefix', 'suffix', 'action', 'actions', 'background', 'foreground', 'placeholder', 'bottom', 'top', 'sliver', 'slivers', 'builder', 'itemBuilder'};

String layerOf(String p) {
  if (p.startsWith('packages/design_system/lib/src/')) return 'DS';
  if (p.startsWith('packages/design_system/')) return 'DS-other';
  if (p.startsWith('lib/shared/widgets/')) return 'shared/widgets';
  if (p.startsWith('lib/shared/')) return 'shared/other';
  if (p.startsWith('lib/features/')) return 'feature:${p.split('/')[2]}';
  if (p.startsWith('lib/app/')) return 'app';
  if (p.startsWith('lib/core/')) return 'core';
  if (p.startsWith('apps/design_system_viewer/')) return 'viewer';
  if (p.startsWith('test/') || p.contains('/test/')) return 'test';
  return 'other';
}

int fnv(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h;
}

String trunc(String s, [int n = 80]) => s.length > n ? '${s.substring(0, n - 3)}...' : s;

class Shape {
  Shape(this.sig, this.skel, this.size, this.depth);
  final String sig; // callee + sorted named-arg keys + children
  final String skel; // callee + children only
  final int size;
  final int depth;
}

class V extends RecursiveAstVisitor<void> {
  V(this.file, this.unit);
  final String file;
  final CompilationUnit unit;
  final classes = <Map<String, Object?>>[];
  final helpers = <Map<String, Object?>>[];
  final calls = <Map<String, Object?>>[];
  final shapes = <Map<String, Object?>>[];
  final visuals = <Map<String, Object?>>[];
  final identity = <Map<String, Object?>>[];
  final imports = <String>[];
  String? curClass;
  String? curMember;
  final callStack = <String>[];
  int line(int off) => unit.lineInfo.getLocation(off).lineNumber;

  @override
  void visitImportDirective(ImportDirective n) {
    imports.add(n.uri.stringValue ?? '?');
    super.visitImportDirective(n);
  }

  @override
  void visitClassDeclaration(ClassDeclaration n) {
    final name = n.namePart.typeName.lexeme;
    final sup = n.extendsClause?.superclass.name.lexeme;
    final supArgs = n.extendsClause?.superclass.typeArguments?.arguments.map((a) => a.toSource()).toList() ?? const [];
    final fields = <Map<String, String>>[];
    final ctorParams = <String>[];
    for (final m in n.body.members) {
      if (m is FieldDeclaration && !m.isStatic) {
        for (final v in m.fields.variables) {
          fields.add({'name': v.name.lexeme, 'type': m.fields.type?.toSource() ?? '?'});
        }
      }
      if (m is ConstructorDeclaration && m.name == null) {
        for (final p in m.parameters.parameters) {
          ctorParams.add('${p.isRequired ? '!' : ''}${p.name?.lexeme ?? '?'}');
          final pn = p.name?.lexeme ?? '';
          if (pn == 'elementId' || pn == 'componentId' || pn == 'identity' || pn == 'designRef') {
            identity.add({'kind': 'param', 'name': pn, 'class': name, 'line': line(p.offset), 'required': p.isRequired});
          }
        }
      }
    }
    classes.add({
      'name': name, 'super': sup, 'superArgs': supArgs, 'line': line(n.offset), 'endLine': line(n.end),
      'isWidget': sup != null && !(sup == 'State' || sup == 'ConsumerState') && (widgetBases.contains(sup) || sup.endsWith('Widget') || sup.endsWith('Painter') || sup.endsWith('Clipper')),
      'isState': sup == 'State' || sup == 'ConsumerState',
      'mixins': n.withClause?.mixinTypes.map((t) => t.name.lexeme).toList() ?? const [],
      'fields': fields, 'ctorParams': ctorParams,
      'methods': n.body.members.whereType<MethodDeclaration>().map((m) => m.name.lexeme).toList(),
    });
    final prev = curClass;
    curClass = name;
    super.visitClassDeclaration(n);
    curClass = prev;
  }

  @override
  void visitEnumDeclaration(EnumDeclaration n) {
    classes.add({'name': n.namePart.typeName.lexeme, 'isEnum': true, 'line': line(n.offset), 'endLine': line(n.end), 'values': n.body.constants.map((c) => c.name.lexeme).toList()});
    super.visitEnumDeclaration(n);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration n) {
    final rt = n.returnType?.toSource() ?? '';
    final name = n.name.lexeme;
    if (RegExp(r'^(Widget|PreferredSizeWidget|List<Widget>|Iterable<Widget>)\??$').hasMatch(rt) && name != 'build') {
      helpers.add({'kind': 'method', 'class': curClass, 'name': name, 'line': line(n.offset), 'lines': line(n.end) - line(n.offset) + 1, 'returns': rt});
    }
    final prev = curMember;
    curMember = name;
    super.visitMethodDeclaration(n);
    curMember = prev;
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration n) {
    final rt = n.returnType?.toSource() ?? '';
    if (RegExp(r'^(Widget|PreferredSizeWidget|List<Widget>|Iterable<Widget>)\??$').hasMatch(rt)) {
      helpers.add({'kind': 'function', 'class': null, 'name': n.name.lexeme, 'line': line(n.offset), 'lines': line(n.end) - line(n.offset) + 1, 'returns': rt});
    }
    final prev = curMember;
    curMember = n.name.lexeme;
    super.visitFunctionDeclaration(n);
    curMember = prev;
  }

  // ----- shapes -----
  static String? calleeOf(Expression e) {
    if (e is InstanceCreationExpression) {
      final c = e.constructorName.name?.name;
      return c == null ? e.constructorName.type.name.lexeme : '${e.constructorName.type.name.lexeme}.$c';
    }
    if (e is MethodInvocation) {
      final t = e.target;
      final n = e.methodName.name;
      if (t == null && RegExp(r'^_?[A-Z]').hasMatch(n)) return n;
      if (t is SimpleIdentifier && RegExp(r'^_?[A-Z]').hasMatch(t.name) && RegExp(r'^[a-z]').hasMatch(n)) return '${t.name}.$n';
      if (t == null && n.startsWith('_build')) return '#$n';
    }
    return null;
  }

  static ArgumentList? argsOf(Expression e) => e is InstanceCreationExpression ? e.argumentList : e is MethodInvocation ? e.argumentList : null;

  Shape? shapeOf(Expression e) {
    if (e is ParenthesizedExpression) return shapeOf(e.expression);
    if (e is ConditionalExpression) {
      final a = shapeOf(e.thenExpression);
      final b = shapeOf(e.elseExpression);
      if (a == null && b == null) return null;
      return Shape('?(${a?.sig ?? '_'}|${b?.sig ?? '_'})', '?(${a?.skel ?? '_'}|${b?.skel ?? '_'})', (a?.size ?? 0) + (b?.size ?? 0), 1 + [a?.depth ?? 0, b?.depth ?? 0].reduce((x, y) => x > y ? x : y));
    }
    final callee = calleeOf(e);
    final args = argsOf(e);
    if (callee == null || args == null) return null;
    final keys = <String>[];
    final kids = <Shape>[];
    for (final a in args.arguments) {
      if (a is NamedArgument) {
        keys.add(a.name.lexeme);
        final x = a.argumentExpression;
        if (x is ListLiteral) {
          for (final el in x.elements) {
            if (el is Expression) {
              final s = shapeOf(el);
              if (s != null) kids.add(s);
            }
          }
        } else {
          final s = shapeOf(x);
          if (s != null) kids.add(s);
        }
      } else {
        final s = shapeOf(a.argumentExpression);
        if (s != null) kids.add(s);
      }
    }
    keys.sort();
    final size = 1 + kids.fold<int>(0, (t, k) => t + k.size);
    final depth = 1 + kids.fold<int>(0, (t, k) => k.depth > t ? k.depth : t);
    return Shape('$callee{${keys.join(',')}}(${kids.map((k) => k.sig).join(';')})', '$callee(${kids.map((k) => k.skel).join(';')})', size, depth);
  }

  void record(Expression e, String callee, ArgumentList args) {
    final named = <String, String>{};
    for (final a in args.arguments) {
      if (a is NamedArgument) {
        named[a.name.lexeme] = trunc(a.argumentExpression.toSource(), 90);
        if (visualKeys.contains(a.name.lexeme)) {
          visuals.add({'callee': callee, 'key': a.name.lexeme, 'expr': trunc(a.argumentExpression.toSource(), 120), 'line': line(a.offset), 'class': curClass, 'member': curMember});
        }
        if (a.name.lexeme == 'elementId' || a.name.lexeme == 'componentId') {
          final x = a.argumentExpression;
          identity.add({
            'kind': 'arg', 'name': a.name.lexeme, 'callee': callee, 'class': curClass, 'member': curMember, 'line': line(a.offset),
            'expr': trunc(x.toSource(), 120),
            'form': x is SimpleStringLiteral ? 'literal' : x is StringInterpolation ? 'interpolated' : x is SimpleIdentifier ? 'forwarded' : x is PrefixedIdentifier || x is PropertyAccess ? 'forwarded-property' : 'expression',
          });
        }
      }
    }
    calls.add({
      'callee': callee, 'line': line(e.offset), 'class': curClass, 'member': curMember, 'parent': callStack.isEmpty ? null : callStack.last,
      'args': named, 'positional': args.arguments.where((a) => a is! NamedArgument).length,
    });
    // Only top-of-subtree shapes are interesting for duplication: record when the parent is not a call (root of an
    // expression tree) or always for size >= 3, the grouping step decides.
    final s = shapeOf(e);
    if (s != null && s.size >= 3) {
      shapes.add({'callee': callee, 'line': line(e.offset), 'endLine': line(e.end), 'class': curClass, 'member': curMember, 'size': s.size, 'depth': s.depth, 'hash': fnv(s.sig), 'skelHash': fnv(s.skel), 'skel': trunc(s.skel, 300), 'root': callStack.isEmpty});
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression n) {
    final c = calleeOf(n)!;
    record(n, c, n.argumentList);
    callStack.add(c);
    super.visitInstanceCreationExpression(n);
    callStack.removeLast();
  }

  @override
  void visitMethodInvocation(MethodInvocation n) {
    final c = calleeOf(n);
    if (c != null && !c.startsWith('#')) {
      record(n, c, n.argumentList);
      callStack.add(c);
      super.visitMethodInvocation(n);
      callStack.removeLast();
      return;
    }
    if (c != null) calls.add({'callee': c, 'line': line(n.offset), 'class': curClass, 'member': curMember, 'parent': callStack.isEmpty ? null : callStack.last, 'args': const {}, 'positional': 0});
    super.visitMethodInvocation(n);
  }

  @override
  void visitConstructorReference(ConstructorReference n) {
    calls.add({'callee': n.constructorName.type.name.lexeme, 'line': line(n.offset), 'class': curClass, 'member': curMember, 'parent': null, 'args': const {}, 'positional': 0, 'tearOff': true});
    super.visitConstructorReference(n);
  }
}

void main(List<String> args) {
  final root = args[0];
  final files = <Map<String, Object?>>[];
  for (final dir in ['lib', 'packages/design_system/lib', 'packages/design_system/test', 'apps/design_system_viewer/lib', 'test']) {
    final d = Directory('$root/$dir');
    if (!d.existsSync()) continue;
    for (final f in d.listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final rel = f.path.substring(root.length + 1).replaceAll('\\', '/');
      final generated = rel.endsWith('.g.dart') || rel.endsWith('.freezed.dart') || rel.contains('/generated/');
      final src = f.readAsStringSync();
      final r = parseString(content: src, path: f.path, throwIfDiagnostics: false);
      final v = V(rel, r.unit);
      r.unit.accept(v);
      files.add({
        'file': rel, 'layer': layerOf(rel), 'generated': generated, 'lines': r.unit.lineInfo.lineCount, 'imports': v.imports,
        'classes': v.classes, 'helpers': v.helpers, 'calls': generated ? const [] : v.calls, 'shapes': generated ? const [] : v.shapes,
        'visuals': generated ? const [] : v.visuals, 'identity': v.identity, 'parseErrors': r.errors.length,
      });
    }
  }
  File(args[1]).writeAsStringSync(jsonEncode({'root': root, 'scannedAt': DateTime.now().toIso8601String(), 'files': files}));
  int sum(String k) => files.fold<int>(0, (a, f) => a + (f[k] as List).length);
  stdout.writeln('files=${files.length} classes=${sum('classes')} calls=${sum('calls')} shapes=${sum('shapes')} visuals=${sum('visuals')} identity=${sum('identity')}');
}
