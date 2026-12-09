import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

enum SettingsSourceToastKind { password, linked }

class SettingsPasswordToast extends StatefulWidget {
  const SettingsPasswordToast({
    super.key,
    required this.message,
    required this.closeLabel,
    required this.onDismiss,
    this.kind = SettingsSourceToastKind.password,
  });
  final String message, closeLabel;
  final VoidCallback onDismiss;
  final SettingsSourceToastKind kind;
  @override
  State<SettingsPasswordToast> createState() => _SettingsPasswordToastState();
}

class _SettingsPasswordToastState extends State<SettingsPasswordToast>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: MissionMotion.toastRise,
  );
  Timer? _hold;
  @override
  void initState() {
    super.initState();
    _hold = Timer(MissionMotion.toastHold, _dismiss);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.value = 1;
    } else if (_motion.value == 0 && !_motion.isAnimating) {
      _motion.forward();
    }
  }

  Future<void> _dismiss() async {
    if (!mounted) return;
    _hold?.cancel();
    if (!MediaQuery.disableAnimationsOf(context)) {
      try {
        await _motion
            .animateBack(0, duration: MissionMotion.toastFade)
            .orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (mounted) widget.onDismiss();
  }

  @override
  void dispose() {
    _hold?.cancel();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final radius = BorderRadiusDirectional.circular(
      SettingsProfileInstanceMetrics.gameIconRadius,
    );
    final card = Material(
      color: roles.surfaceContainerHigh,
      borderRadius: radius,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          SettingsProfileInstanceMetrics.invitePageInline,
          SettingsProfileInstanceMetrics.passwordRulesPadding,
          SettingsProfileInstanceMetrics.passwordRulesPadding,
          SettingsProfileInstanceMetrics.passwordRulesPadding,
        ),
        child: Row(
          spacing: SettingsProfileInstanceMetrics.themeOptionGap,
          children: [
            const AccountSourceArtwork(
              SettingsAccountArtwork.passwordToastCheck,
            ),
            Expanded(
              child: Text(
                widget.message,
                style: SettingsProfileInstanceText.gameTitle(persian: persian)
                    .copyWith(color: roles.onSurfaceEmphasis),
              ),
            ),
            Semantics(
              label: widget.closeLabel,
              button: true,
              child: TextButton(
                onPressed: _dismiss,
                style: const ButtonStyle(
                  padding: WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
                  minimumSize: WidgetStatePropertyAll(Size.zero),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const ExcludeSemantics(
                  child: AccountSourceArtwork(
                    SettingsAccountArtwork.passwordToastClose,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final content = accountInstanceIdentity(
      context,
      elementId: widget.kind == SettingsSourceToastKind.password
          ? 'account.password.changed-toast'
          : 'account.linked.success-toast',
      componentId: widget.kind == SettingsSourceToastKind.password
          ? 'account.password-toast'
          : 'account.linked-toast',
      sourceNode: widget.kind == SettingsSourceToastKind.password
          ? '23168:229792'
          : '23168:226336',
      rawName: 'Toast',
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [SettingsProfileInstanceShadows.passwordToast],
          ),
          child: card,
        ),
      ),
    );
    return PositionedDirectional(
      start: widget.kind == SettingsSourceToastKind.password
          ? 0
          : SettingsProfileInstanceMetrics.sectionPadding,
      end: widget.kind == SettingsSourceToastKind.password
          ? null
          : SettingsProfileInstanceMetrics.sectionPadding,
      bottom:
          (widget.kind == SettingsSourceToastKind.password
              ? SettingsProfileInstanceMetrics.passwordToastBottom
              : SettingsProfileInstanceMetrics.invitePageInline) +
          MediaQuery.viewPaddingOf(context).bottom,
      child: SizedBox(
        width:
            (MediaQuery.sizeOf(context).width -
                    SettingsProfileInstanceMetrics.sectionPadding)
                .clamp(0, SettingsProfileInstanceMetrics.passwordToastWidth)
                .toDouble(),
        child: FadeTransition(opacity: _motion, child: content),
      ),
    );
  }
}
