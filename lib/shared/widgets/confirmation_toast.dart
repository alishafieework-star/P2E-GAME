import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

/// Bottom confirmation shared by Mission rewards (D-195, D-198).
///
/// This is not the Auth toast. A new event replaces the one on screen.
class ConfirmationToast extends StatefulWidget {
  const ConfirmationToast({
    super.key,
    required this.message,
    required this.serial,
    required this.onDismiss,
    this.showCheck = true,
    this.actionLabel,
    this.onAction,
    this.closeLabel,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'An action needs both its label and its callback',
       );

  final String message;
  final int serial;
  final VoidCallback onDismiss;
  final bool showCheck;

  /// Optional inline action such as Undo (Master `20433:181817`). A toast with
  /// an action or a [closeLabel] close control accepts touches; otherwise it
  /// stays pass-through like the Mission toast.
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? closeLabel;

  static final _serial = ValueNotifier<int>(0);
  static OverlayEntry? _entry;
  static VoidCallback? _previousDismiss;

  static void show(
    BuildContext context, {
    required String message,
    required VoidCallback onDismiss,
    bool showCheck = true,
    String? actionLabel,
    VoidCallback? onAction,
    String? closeLabel,
  }) {
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    final serial = _serial.value + 1;
    _serial.value = serial;
    _previousDismiss?.call();
    _entry?.remove();
    _previousDismiss = onDismiss;
    final entry = OverlayEntry(
      builder: (context) => ConfirmationToast(
        message: message,
        serial: serial,
        showCheck: showCheck,
        actionLabel: actionLabel,
        onAction: onAction,
        closeLabel: closeLabel,
        onDismiss: () {
          if (_serial.value != serial) return;
          onDismiss();
          _entry?.remove();
          _entry = null;
          _previousDismiss = null;
        },
      ),
    );
    _entry = entry;
    overlay.insert(entry);
  }

  @override
  State<ConfirmationToast> createState() => _ConfirmationToastState();
}

class _ConfirmationToastState extends State<ConfirmationToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;
  Timer? _hold;
  var _leaving = false;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: MissionMotion.toastRise,
    );
    _hold = Timer(MissionMotion.toastHold, _leave);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
    } else if (!_enter.isAnimating && _enter.value == 0) {
      _enter.forward();
    }
  }

  bool get _interactive => widget.onAction != null || widget.closeLabel != null;

  Future<void> _leave() async {
    if (_leaving || !mounted) return;
    _leaving = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      widget.onDismiss();
      return;
    }
    await _enter.animateBack(
      0,
      duration: MissionMotion.toastFade,
      curve: Curves.easeIn,
    );
    if (mounted) widget.onDismiss();
  }

  @override
  void dispose() {
    _hold?.cancel();
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final motion = MediaQuery.disableAnimationsOf(context)
        ? const AlwaysStoppedAnimation<double>(1)
        : CurvedAnimation(parent: _enter, curve: HtmlJourneyTokens.ease);
    return PositionedDirectional(
      start: MissionMotion.toastHorizontalInset,
      end: MissionMotion.toastHorizontalInset,
      bottom:
          MediaQuery.paddingOf(context).bottom + MissionMotion.toastBottomInset,
      child: UiIdentityScope(
        routeName: 'toast',
        child: IgnorePointer(
          ignoring: !_interactive,
          child: AnimatedBuilder(
            animation: motion,
            builder: (_, child) => Opacity(
              opacity: motion.value,
              child: Transform.translate(
                // PHYSICAL: the HTML toast rises on the vertical axis.
                offset: Offset(
                  0,
                  MissionMotion.toastRisePixels * (1 - motion.value),
                ),
                child: child,
              ),
            ),
            child: Semantics(
              liveRegion: true,
              child: Material(
                color: roles.color('On Surface/Emphasis'),
                borderRadius: BorderRadius.circular(MissionMotion.toastRadius),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: roles.surfaceBase),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: MissionMotion.toastPaddingHorizontal,
                      vertical: MissionMotion.toastPaddingVertical,
                    ),
                    child: Row(
                      children: [
                        if (widget.showCheck) ...[
                          AssetAppIcon(
                            AppIconId.check,
                            decorative: true,
                            color: roles.surfaceBase,
                          ),
                          const SizedBox(width: MissionMotion.toastGap),
                        ],
                        Expanded(child: Text(widget.message)),
                        if (widget.onAction != null)
                          AppButton(
                            elementId: 'toast.action',
                            label: widget.actionLabel!,
                            size: AppButtonSize.small,
                            type: AppButtonType.text,
                            foregroundColor: roles.surfaceBase,
                            onPressed: () {
                              widget.onAction!();
                              _leave();
                            },
                          ),
                        if (widget.closeLabel != null)
                          AppButton(
                            elementId: 'toast.close',
                            label: widget.closeLabel!,
                            family: AppButtonFamily.icon,
                            icon: const AssetAppIcon(
                              AppIconId.closeSmall,
                              decorative: true,
                            ),
                            iconMode: ButtonIconMode.outline,
                            size: AppButtonSize.small,
                            type: AppButtonType.text,
                            foregroundColor: roles.surfaceBase,
                            onPressed: _leave,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
