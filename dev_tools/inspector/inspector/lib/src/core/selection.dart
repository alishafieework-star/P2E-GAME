import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:p2e_design_system/design_system.dart';

import 'inspection.dart';

class InspectionSession extends ChangeNotifier {
  InspectionSession(this.rootKey, {this.requestedScale});
  final GlobalKey rootKey;
  double? requestedScale;
  bool selecting = false, disposedSelection = false;
  int traversals = 0, buildSignals = 0, refreshes = 0;
  List<InspectionNode> tree = [], candidates = [];
  InspectionNode? selected;
  Map<String, Object?>? snapshot;
  String? retainedKey, rawType, notice;
  VoidCallback? _previousBuildScheduled, _buildListener;
  bool _pending = false, _disposed = false;

  void watchBuilds() {
    final owner = WidgetsBinding.instance.buildOwner!;
    _previousBuildScheduled = owner.onBuildScheduled;
    _buildListener = () {
      buildSignals++;
      _previousBuildScheduled?.call();
      if (_pending || retainedKey == null || _disposed) return;
      _pending = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pending = false;
        if (!_disposed) refresh();
      });
    };
    owner.onBuildScheduled = _buildListener;
  }

  void setSelecting(bool value) {
    selecting = value;
    if (value) {
      scan();
    } else {
      // Leaving Select drops the highlight. The click layer is already gone.
      selected = null;
      snapshot = null;
      candidates = [];
      retainedKey = null;
      disposedSelection = false;
      notice = null;
    }
    notifyListeners();
  }

  void refreshTree() {
    scan();
    notifyListeners();
  }

  void scan() {
    tree = [];
    final context = rootKey.currentContext;
    final root = context?.findRenderObject();
    if (context == null || root is! RenderBox || !root.hasSize) return;
    traversals++;
    final nodes = <InspectionNode>[];
    void visit(Element e, InspectionNode? owner, int depth) {
      var next = owner;
      if (e.widget is ElementIdentity) {
        final r = e.findRenderObject();
        Rect bounds = Rect.zero, clipped = Rect.zero;
        var visible = r is RenderBox && r.hasSize && r.attached;
        if (r is RenderBox && r.hasSize && r.attached) {
          bounds = MatrixUtils.transformRect(
            r.getTransformTo(root),
            Offset.zero & r.size,
          );
          clipped = bounds.intersect(Offset.zero & root.size);
          RenderObject child = r;
          while (true) {
            if (child is RenderOffstage && child.offstage ||
                child is RenderOpacity && child.opacity == 0 ||
                child is RenderAnimatedOpacity && child.opacity.value == 0) {
              visible = false;
            }
            final parent = child.parent;
            if (parent == null) break;
            final clip = parent.describeApproximatePaintClip(child);
            if (clip != null) {
              clipped = clipped.intersect(
                MatrixUtils.transformRect(parent.getTransformTo(root), clip),
              );
            }
            if (parent == root) break;
            child = parent;
          }
          visible = visible && !clipped.isEmpty;
          if (clipped.isEmpty) clipped = Rect.zero;
        }
        next = InspectionNode(e, owner, depth, bounds, clipped, visible, root);
        nodes.add(next);
      }
      e.visitChildren((child) => visit(child, next, depth + 1));
    }

    visit(context as Element, null, 0);
    tree = nodes;
  }

  /// Selects the deepest identity actually painted at [globalPoint].
  ///
  /// [globalPoint] is in global coordinates. An identity qualifies only when
  /// its paint bounds contain the point and a hit test from the app root
  /// reaches that render object. A sheet, an offstage route, or a child
  /// scrolled out of view cannot win over the widget under the pointer.
  /// A fully transparent layer is not painted, so the hit continues through it.
  void pick(Offset globalPoint) {
    scan();
    rawType = null;
    final rootElement = rootKey.currentContext;
    final root = rootElement?.findRenderObject();
    if (rootElement is! Element ||
        root is! RenderBox ||
        !root.attached ||
        !root.hasSize) {
      candidates = [];
      notice = 'No independent identity or owner at this point. Raw type: unavailable';
      notifyListeners();
      return;
    }
    final result = BoxHitTestResult();
    root.hitTest(result, position: root.globalToLocal(globalPoint));
    // Children are added before their parents, so the first entry is deepest.
    final hits = <RenderObject>[
      for (final entry in result.path)
        if (entry.target is RenderObject) entry.target as RenderObject,
    ];
    final leaf = _visibleLeaf(hits.isEmpty ? null : hits.first, globalPoint);
    if (leaf != null) rawType = _rawLabel(rootElement, leaf);
    bool reached(RenderBox box) {
      RenderObject? current = leaf;
      while (current != null) {
        if (identical(current, box)) return true;
        current = current.parent;
      }
      return false;
    }

    candidates = [
      for (final node in tree)
        if (_paintedHit(node, globalPoint, reached)) node,
    ]..sort((a, b) => b.depth.compareTo(a.depth));
    if (candidates.isEmpty) {
      notice =
          'No independent identity or owner at this point. Raw type: ${rawType ?? 'unavailable'}';
      notifyListeners();
    } else {
      choose(candidates.first);
      notice =
          'Nearest identity owner; raw widget/render: ${rawType ?? 'unavailable'}';
      notifyListeners();
    }
  }

  bool _paintedHit(
    InspectionNode node,
    Offset globalPoint,
    bool Function(RenderBox box) reached,
  ) {
    if (!node.element.mounted) return false;
    final box = node.element.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    if (_hiddenPaint(box)) return false;
    if (!box.paintBounds.contains(box.globalToLocal(globalPoint))) return false;
    return reached(box);
  }

  /// The painted object under the pointer. Fully transparent and offstage
  /// targets are skipped so the identity behind them can be reached.
  RenderObject? _visibleLeaf(RenderObject? leaf, Offset globalPoint) {
    final seen = <RenderObject>{};
    while (leaf != null && _hiddenPaint(leaf)) {
      if (!seen.add(leaf)) return null;
      final parent = leaf.parent;
      if (parent == null) return null;
      leaf = _hitBehind(parent, leaf, globalPoint) ?? parent;
    }
    return leaf;
  }

  RenderObject? _hitBehind(
    RenderObject parent,
    RenderObject hidden,
    Offset globalPoint,
  ) {
    final children = <RenderObject>[];
    parent.visitChildren(children.add);
    final direct = _directChild(parent, hidden);
    final frontFirst = children.reversed;
    var passed = false;
    for (final child in frontFirst) {
      if (!passed) {
        if (identical(child, direct)) passed = true;
        continue;
      }
      final found = _hitFirst(child, globalPoint);
      if (found != null) return found;
    }
    return null;
  }

  RenderObject _directChild(RenderObject parent, RenderObject node) {
    var current = node;
    while (current.parent != null && !identical(current.parent, parent)) {
      current = current.parent!;
    }
    return current;
  }

  RenderObject? _hitFirst(RenderObject object, Offset globalPoint) {
    if (object is! RenderBox || !object.attached || !object.hasSize) {
      return null;
    }
    final result = BoxHitTestResult();
    final hit = object.hitTest(
      result,
      position: object.globalToLocal(globalPoint),
    );
    if (!hit || result.path.isEmpty) return null;
    final target = result.path.first.target;
    return target is RenderObject ? target : null;
  }

  bool _hiddenPaint(RenderObject start) {
    RenderObject? current = start;
    while (current != null) {
      if (current is RenderOffstage && current.offstage) return true;
      if (current is RenderOpacity && current.opacity == 0) return true;
      if (current is RenderAnimatedOpacity && current.opacity.value == 0) {
        return true;
      }
      current = current.parent;
    }
    return false;
  }

  String _rawLabel(Element root, RenderObject target) {
    String? label;
    void visit(Element element) {
      if (element is RenderObjectElement &&
          identical(element.renderObject, target)) {
        label = '${element.widget.runtimeType} / ${target.runtimeType}';
      }
      element.visitChildren(visit);
    }

    visit(root);
    return label ?? target.runtimeType.toString();
  }

  void choose(InspectionNode node) {
    if (!node.element.mounted) {
      retainedKey = node.key;
      selected = null;
      snapshot = null;
      disposedSelection = true;
      notice = 'Selected element is no longer mounted';
      notifyListeners();
      return;
    }
    selected = node;
    retainedKey = node.key;
    disposedSelection = false;
    snapshot = node.capture(requestedScale: requestedScale);
    // Catch a rebuild already scheduled before this selection was established.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) refresh();
    });
    notice = null;
    notifyListeners();
  }

  void refresh() {
    refreshes++;
    if (retainedKey == null) return;
    scan();
    final found = tree.where((n) => n.key == retainedKey).toList();
    if (found.isEmpty) {
      if (!disposedSelection) {
        disposedSelection = true;
        selected = null;
        snapshot = null;
        notice = 'Selected element is no longer mounted';
        notifyListeners();
      }
      return;
    }
    final next = found.first.capture(requestedScale: requestedScale);
    selected = found.first;
    if (disposedSelection || jsonEncode(snapshot) != jsonEncode(next)) {
      snapshot = next;
      disposedSelection = false;
      notice = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    final owner = WidgetsBinding.instance.buildOwner;
    if (owner?.onBuildScheduled == _buildListener) {
      owner!.onBuildScheduled = _previousBuildScheduled;
    }
    tree = [];
    candidates = [];
    selected = null;
    snapshot = null;
    super.dispose();
  }
}

/// [target]'s paint bounds in [overlay] local coordinates.
///
/// Scroll, scale and insets are included because both boxes convert through
/// the global transform. Ancestor paint clips are not applied.
Rect? overlayPaintRect(RenderBox overlay, RenderBox target) {
  if (!overlay.attached || !target.attached || !target.hasSize) return null;
  final paint = target.paintBounds;
  if (paint.isEmpty) return null;
  final start = overlay.globalToLocal(target.localToGlobal(paint.topLeft));
  final end = overlay.globalToLocal(target.localToGlobal(paint.bottomRight));
  return Rect.fromPoints(start, end);
}
