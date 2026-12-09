// Read-only AST scan (unresolved parse) of a Flutter repo.
// Usage: dart run bin/astscan.dart <repoRoot> <out.json>
import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

const widgetBases = {
  'StatelessWidget', 'StatefulWidget', 'ConsumerWidget', 'ConsumerStatefulWidget',
  'HookWidget', 'HookConsumerWidget', 'SingleChildRenderObjectWidget', 'LeafRenderObjectWidget',
  'MultiChildRenderObjectWidget', 'InheritedWidget', 'ImplicitlyAnimatedWidget', 'AnimatedWidget',
  'CustomPainter', 'CustomClipper', 'RenderObjectWidget', 'ProxyWidget', 'InheritedNotifier',
  'InheritedModel', 'StatefulHookWidget', 'StatefulHookConsumerWidget', 'ShapeBorder', 'OutlinedBorder',
};
final nodeIdRe = RegExp(r'\b\d{1,6}[:\-]\d{1,7}\b');

String layerOf(String p) {
  if (p.startsWith('packages/design_system/lib/src/')) return 'DS';
  if (p.startsWith('packages/design_system/')) return 'DS-other';
  if (p.startsWith('lib/shared/widgets/')) return 'shared/widgets';
  if (p.startsWith('lib/shared/')) return 'shared/other';
  if (p.startsWith('lib/features/')) return 'feature:${p.split('/')[2]}';
  if (p.startsWith('lib/app/')) return 'app';
  if (p.startsWith('lib/core/')) return 'core';
  if (p.startsWith('apps/design_system_viewer/')) return 'viewer';
  return 'other';
}

class V extends RecursiveAstVisitor<void> {
  V(this.file, this.unit, this.src);
  final String file;
  final CompilationUnit unit;
  final String src;
  final classes = <Map<String, Object?>>[];
  final helpers = <Map<String, Object?>>[];
  final calls = <Map<String, Object?>>[];
  final elementIds = <Map<String, Object?>>[];
  final nodeRefs = <Map<String, Object?>>[];
  String? curClass;
  String? curMember;
  int line(int off) => unit.lineInfo.getLocation(off).lineNumber;

  @override
  void visitClassDeclaration(ClassDeclaration n) {
    final name = n.namePart.typeName.lexeme;
    final sup = n.extendsClause?.superclass.name.lexeme;
    final fields = <Map<String, String>>[];
    for (final m in n.body.members) {
      if (m is FieldDeclaration && !m.isStatic) {
        for (final v in m.fields.variables) {
          fields.add({'name': v.name.lexeme, 'type': m.fields.type?.toSource() ?? '?'});
        }
      }
    }
    final ctorParams = <String>[];
    for (final m in n.body.members) {
      if (m is ConstructorDeclaration && m.name == null) {
        for (final p in m.parameters.parameters) {
          ctorParams.add('${p.isRequired ? '!' : ''}${p.name?.lexeme ?? '?'}');
        }
      }
    }
    final buildMethods = n.body.members.whereType<MethodDeclaration>().map((m) => m.name.lexeme).toList();
    classes.add({
      'name': name, 'super': sup, 'line': line(n.offset),
      'isWidget': sup != null && (widgetBases.contains(sup) || sup.endsWith('Widget') || sup.startsWith('State')),
      'isState': sup == 'State' || sup == 'ConsumerState',
      'isEnum': false, 'fields': fields, 'ctorParams': ctorParams, 'methods': buildMethods,
      'endLine': line(n.end),
    });
    final prev = curClass;
    curClass = name;
    super.visitClassDeclaration(n);
    curClass = prev;
  }

  @override
  void visitEnumDeclaration(EnumDeclaration n) {
    classes.add({
      'name': n.namePart.typeName.lexeme, 'super': null, 'line': line(n.offset), 'isWidget': false, 'isState': false, 'isEnum': true,
      'values': n.body.constants.map((c) => c.name.lexeme).toList(), 'endLine': line(n.end),
    });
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
    if (RegExp(r'^(Widget|PreferredSizeWidget|List<Widget>|Iterable<Widget>|Future<\w+\?>)\??$').hasMatch(rt)) {
      helpers.add({'kind': 'function', 'class': null, 'name': n.name.lexeme, 'line': line(n.offset), 'lines': line(n.end) - line(n.offset) + 1, 'returns': rt});
    }
    final prev = curMember;
    curMember = n.name.lexeme;
    super.visitFunctionDeclaration(n);
    curMember = prev;
  }

  Map<String, String> namedArgs(ArgumentList a) {
    final m = <String, String>{};
    for (final e in a.arguments) {
      if (e is NamedArgument) {
        var s = e.argumentExpression.toSource();
        if (s.length > 90) s = '${s.substring(0, 87)}...';
        m[e.name.lexeme] = s;
      }
    }
    return m;
  }

  void addCall(String callee, String? ctor, ArgumentList args, int off) {
    calls.add({
      'callee': callee, 'ctor': ctor, 'line': line(off), 'inClass': curClass, 'inMember': curMember,
      'args': namedArgs(args), 'positional': args.arguments.where((e) => e is! NamedArgument).length,
    });
    final eid = args.arguments.whereType<NamedArgument>().where((e) => e.name.lexeme == 'elementId' || e.name.lexeme == 'componentId');
    for (final e in eid) {
      elementIds.add({'key': e.name.lexeme, 'value': e.argumentExpression.toSource(), 'literal': e.argumentExpression is SimpleStringLiteral, 'callee': callee, 'line': line(off), 'inClass': curClass});
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression n) {
    addCall(n.constructorName.type.name.lexeme, n.constructorName.name?.name, n.argumentList, n.offset);
    super.visitInstanceCreationExpression(n);
  }

  @override
  void visitMethodInvocation(MethodInvocation n) {
    final name = n.methodName.name;
    final t = n.target;
    if (t == null && RegExp(r'^_?[A-Z]').hasMatch(name)) {
      addCall(name, null, n.argumentList, n.offset);
    } else if (t is SimpleIdentifier && RegExp(r'^_?[A-Z]').hasMatch(t.name) && RegExp(r'^[a-z]').hasMatch(name)) {
      addCall(t.name, name, n.argumentList, n.offset); // named constructor or static factory
    } else if (t == null || t is ThisExpression) {
      calls.add({'callee': '#$name', 'ctor': null, 'line': line(n.offset), 'inClass': curClass, 'inMember': curMember, 'args': const {}, 'positional': 0});
    }
    super.visitMethodInvocation(n);
  }

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral n) {
    final v = n.value;
    if ((v.contains('node-id') || v.contains('nodeId') || RegExp(r'^\d{1,6}[:\-]\d{1,7}$').hasMatch(v)) && nodeIdRe.hasMatch(v)) {
      nodeRefs.add({'value': v.length > 120 ? v.substring(0, 120) : v, 'line': line(n.offset), 'inClass': curClass});
    } else if (RegExp(r'^[a-zA-Z0-9]{22}$').hasMatch(v)) {
      nodeRefs.add({'value': 'FILEKEY:$v', 'line': line(n.offset), 'inClass': curClass});
    }
    super.visitSimpleStringLiteral(n);
  }
}

void main(List<String> args) {
  final root = args[0];
  final out = <String, Object?>{};
  final files = <Map<String, Object?>>[];
  for (final dir in ['lib', 'packages/design_system/lib', 'apps/design_system_viewer/lib']) {
    final d = Directory('$root/$dir');
    for (final f in d.listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final rel = f.path.substring(root.length + 1).replaceAll('\\', '/');
      final src = f.readAsStringSync();
      final generated = rel.endsWith('.g.dart') || rel.contains('/generated/');
      final r = parseString(content: src, path: f.path, throwIfDiagnostics: false);
      final v = V(rel, r.unit, src);
      r.unit.accept(v);
      files.add({
        'file': rel, 'layer': layerOf(rel), 'generated': generated, 'lines': r.unit.lineInfo.lineCount,
        'classes': v.classes, 'helpers': v.helpers, 'calls': generated ? <Object>[] : v.calls,
        'elementIds': v.elementIds, 'nodeRefs': v.nodeRefs, 'parseErrors': r.errors.length,
      });
    }
  }
  out['files'] = files;
  File(args[1]).writeAsStringSync(jsonEncode(out));
  stdout.writeln('files=${files.length} classes=${files.fold<int>(0, (a, f) => a + (f['classes'] as List).length)} '
      'calls=${files.fold<int>(0, (a, f) => a + (f['calls'] as List).length)}');
}
