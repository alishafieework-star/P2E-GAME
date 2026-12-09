import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// Reveals the field's whole plate after the keyboard resizes its scroll view.
/// The native editor continues to reveal the caret when the plate is taller
/// than the viewport.
extension KeyboardFieldVisibility on Widget {
  Widget keepVisibleAboveKeyboard() => _RevealFocusedField(child: this);
}

class _RevealFocusedField extends StatefulWidget {
  const _RevealFocusedField({required this.child});

  final Widget child;

  @override
  State<_RevealFocusedField> createState() => _RevealFocusedFieldState();
}

class _RevealFocusedFieldState extends State<_RevealFocusedField>
    with WidgetsBindingObserver {
  bool _focused = false;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _scheduleReveal();

  void _scheduleReveal() {
    if (!_focused || _scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted || !_focused || View.of(context).viewInsets.bottom <= 0) {
        return;
      }
      final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
      final target = context.findRenderObject();
      if (scrollable == null || target is! RenderBox || !target.hasSize) return;
      final position = scrollable.position;
      if (!position.hasContentDimensions ||
          position.axisDirection != AxisDirection.down ||
          target.size.height > position.viewportDimension) {
        return;
      }
      final viewport = RenderAbstractViewport.maybeOf(target);
      if (viewport == null) return;
      final top = viewport.getOffsetToReveal(target, 0).offset;
      final bottom = viewport.getOffsetToReveal(target, 1).offset;
      final clearance = (position.viewportDimension - target.size.height).clamp(
        0.0,
        SettingsProfileInstanceMetrics.bioGap,
      );
      final needed = position.pixels.clamp(bottom + clearance, top);
      final offset = needed.clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if (offset != position.pixels) position.jumpTo(offset);
    });
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: (focused) {
      _focused = focused;
      _scheduleReveal();
    },
    child: widget.child,
  );
}
