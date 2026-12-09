import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _Metrics = SettingsProfileInstanceMetrics;

enum SettingsConfirmationKind {
  device('account.devices.sign-out-session', '23168:228337'),
  twoStep('account.two-step.confirm-off', '23168:228421');

  const SettingsConfirmationKind(this.elementId, this.sourceNode);
  final String elementId, sourceNode;
}

class SettingsConfirmationSurface extends StatelessWidget {
  const SettingsConfirmationSurface({
    super.key,
    required this.title,
    required this.subtitle,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.loadingLabel,
    required this.busy,
    this.failureMessage,
    this.onConfirm,
    this.onCancel,
    this.kind = SettingsConfirmationKind.device,
  });

  final String title, subtitle, confirmLabel, cancelLabel, loadingLabel;
  final bool busy;
  final String? failureMessage;
  final VoidCallback? onConfirm, onCancel;
  final SettingsConfirmationKind kind;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: kind.elementId,
      componentId: kind == SettingsConfirmationKind.device
          ? 'account.device-sign-out-sheet'
          : 'account.two-step-turn-off-sheet',
      sourceNode: kind.sourceNode,
      rawName: 'Sheet',
      child: Material(
        color: roles.surfaceContainerBase,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            _Metrics.pageHeadingPaddingInline,
            _Metrics.inviteSheetTop,
            _Metrics.pageHeadingPaddingInline,
            _Metrics.inviteSheetBottom +
                _Metrics.sectionPadding +
                MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _Metrics.sectionPadding,
            children: [
              Center(
                child: Container(
                  width: _Metrics.inviteSheetGrabberWidth,
                  height: _Metrics.inviteSheetGrabberHeight,
                  decoration: BoxDecoration(
                    color: roles.color('On Surface/Muted'),
                    borderRadius: BorderRadiusDirectional.circular(
                      _Metrics.inviteSheetGrabberRadius,
                    ),
                  ),
                ),
              ),
              Text(
                title,
                style: SettingsProfileInstanceText.inviteSheetTitle(
                  persian: persian,
                ).copyWith(color: roles.onSurfaceEmphasis),
              ),
              Text(
                subtitle,
                style: SettingsProfileInstanceText.inviteSection(
                  persian: persian,
                ).copyWith(color: roles.color('On Surface/Variant')),
              ),
              if (failureMessage case final message?)
                Semantics(liveRegion: true, child: Text(message)),
              ButtonHitRegion(
                child: Column(
                  spacing: _Metrics.inviteSheetButtonGap,
                  children: [
                    AppButton(
                      elementId: '${kind.elementId}.confirm',
                      label: confirmLabel,
                      family: AppButtonFamily.fill,
                      backgroundColor: kind == SettingsConfirmationKind.device
                          ? roles.rose500
                          : SettingsAccountInstanceColors.primary,
                      foregroundColor: roles.onSurfaceEmphasis,
                      loading: busy,
                      loadingSemanticsLabel: loadingLabel,
                      onPressed: onConfirm,
                    ),
                    AppButton(
                      elementId: '${kind.elementId}.cancel',
                      label: cancelLabel,
                      family: AppButtonFamily.fill,
                      type: AppButtonType.text,
                      foregroundColor: roles.onSurfaceEmphasis,
                      onPressed: onCancel,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
