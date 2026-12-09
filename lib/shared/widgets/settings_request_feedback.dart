import 'package:flutter/material.dart';

import 'confirmation_toast.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

enum SettingsRequestLayout { body, page }

/// D-369: shared Settings request feedback. Page layout excludes the app bar so Back
/// remains interactive. The route continues to own system Back and cancellation.
class SettingsRequestFeedback extends StatefulWidget {
  const SettingsRequestFeedback({
    super.key,
    required this.child,
    required this.busy,
    required this.loadingLabel,
    required this.failureMessage,
    this.failed = false,
    this.blockInteraction = true,
    this.layout = SettingsRequestLayout.body,
  });
  final Widget child;
  final bool busy, failed, blockInteraction;
  final String loadingLabel, failureMessage;
  final SettingsRequestLayout layout;
  @override
  State<SettingsRequestFeedback> createState() =>
      _SettingsRequestFeedbackState();
}

class _SettingsRequestFeedbackState extends State<SettingsRequestFeedback> {
  bool _showFailure = false;
  int _failureSerial = 0;
  void _notifyFailure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.failed) {
        setState(() {
          _showFailure = true;
          _failureSerial++;
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.failed) _notifyFailure();
  }

  @override
  void didUpdateWidget(SettingsRequestFeedback oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.busy && !oldWidget.busy) _showFailure = false;
    if (widget.failed && !oldWidget.failed) _notifyFailure();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      if (_showFailure)
        ConfirmationToast(
          key: ValueKey(_failureSerial),
          serial: _failureSerial,
          message: widget.failureMessage,
          showCheck: false,
          onDismiss: () {
            if (mounted) setState(() => _showFailure = false);
          },
        ),
      if (widget.busy)
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          top: widget.layout == SettingsRequestLayout.page
              ? MediaQuery.paddingOf(context).top +
                    SettingsProfileInstanceMetrics.backBarHeight
              : 0,
          child: IgnorePointer(
            ignoring: !widget.blockInteraction,
            child: ColoredBox(
              color: SettingsProfileInstanceColors.passwordSheetScrim,
              child: Center(
                child: Semantics(
                  label: widget.loadingLabel,
                  liveRegion: true,
                  child: const CircularProgressIndicator(),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
