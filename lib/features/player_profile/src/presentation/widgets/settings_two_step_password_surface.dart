import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/widgets/reveal_focused_field.dart';

import 'settings_password_surfaces.dart';
import 'settings_password_text_link.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// Independent Two-step continuation under D-254, sharing source anatomy only.
class SettingsTwoStepPasswordSurface extends StatefulWidget {
  const SettingsTwoStepPasswordSurface({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fieldLabel,
    required this.fieldHint,
    required this.showPassword,
    required this.hidePassword,
    required this.cancel,
    required this.continueLabel,
    required this.forgot,
    required this.onCancel,
  });

  final String title,
      subtitle,
      fieldLabel,
      fieldHint,
      showPassword,
      hidePassword,
      cancel,
      continueLabel,
      forgot;
  final VoidCallback onCancel;

  @override
  State<SettingsTwoStepPasswordSurface> createState() =>
      _SettingsTwoStepPasswordSurfaceState();
}

class _SettingsTwoStepPasswordSurfaceState
    extends State<SettingsTwoStepPasswordSurface> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.clear();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return SettingsPasswordSheetSurface(
      kind: SettingsPasswordFlowKind.twoStep,
      sourceNode: keyboard ? '23168:228517' : '23168:228466',
      title: widget.title,
      subtitle: widget.subtitle,
      actions: SettingsPasswordActions(
        kind: SettingsPasswordFlowKind.twoStep,
        cancelLabel: widget.cancel,
        primaryLabel: widget.continueLabel,
        loadingLabel: widget.continueLabel,
        onCancel: widget.onCancel,
        // D-254: no sourced continuation; never send account-password requests.
      ),
      footer: Padding(
        padding: EdgeInsetsDirectional.only(
          top: keyboard
              ? SettingsProfileInstanceMetrics.passwordLinkSmallInset
              : 0,
          bottom: SettingsProfileInstanceMetrics.bioGap,
        ),
        child: SettingsPasswordTextLink(
          elementId: 'account.two-step.password.forgot',
          kind: SettingsPasswordLinkKind.twoStepForgot,
          label: widget.forgot,
          // D-254: independent recovery continuation remains deferred.
        ),
      ),
      child: AppPasswordField(
        elementId: 'account.two-step.password.current',
        label: widget.fieldLabel,
        showPasswordLabel: widget.showPassword,
        hidePasswordLabel: widget.hidePassword,
        options: FieldInputOptions(
          controller: _controller,
          hint: widget.fieldHint,

          keyboardType: TextInputType.visiblePassword,
          textInputAction: TextInputAction.done,
          // PHYSICAL: passwords retain LTR editing regardless of UI locale.
          textDirection: TextDirection.ltr,
        ),
      ).keepVisibleAboveKeyboard(),
    );
  }
}
