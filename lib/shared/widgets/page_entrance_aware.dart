import 'package:flutter/widgets.dart';

/// D-366: defers content entrance until the enclosing page has finished entering.
/// Returning from a child route leaves the existing content animation settled.
mixin PageEntranceAware<T extends StatefulWidget> on State<T> {
  Animation<double>? _pageEntrance;
  bool _checkedEntrance = false;
  bool _checkScheduled = false;
  bool get pageIsVisible =>
      _checkedEntrance && (_pageEntrance?.isCompleted ?? true);
  void onPageEntered();

  void _statusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) onPageEntered();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final entrance = ModalRoute.of(context)?.animation;
    if (entrance != _pageEntrance) {
      _pageEntrance?.removeStatusListener(_statusChanged);
      _pageEntrance = entrance;
      entrance?.addStatusListener(_statusChanged);
    }
    if (!_checkedEntrance && !_checkScheduled) {
      _checkScheduled = true;
      // Navigator first exposes an AlwaysComplete proxy while mounting a page,
      // then attaches its actual transition controller in the same frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _checkedEntrance = true;
        if (pageIsVisible) onPageEntered();
      });
    }
  }

  @override
  void dispose() {
    _pageEntrance?.removeStatusListener(_statusChanged);
    super.dispose();
  }
}
