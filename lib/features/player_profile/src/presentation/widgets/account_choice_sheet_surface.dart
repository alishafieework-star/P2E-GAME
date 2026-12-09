import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

enum AccountChoiceSheetKind { privacyAudience, deviceInactivity }

/// Existing choice-sheet anatomy. Feature controllers own draft/API/localization.
class AccountChoiceSheetSurface extends StatelessWidget {
  const AccountChoiceSheetSurface({
    super.key,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.rows,
    required this.saveLabel,
    required this.cancelLabel,
    required this.loadingLabel,
    required this.busy,
    this.failureMessage,
    this.onSave,
    this.onCancel,
    this.provisional = false,
  });
  final AccountChoiceSheetKind kind;
  final String title, subtitle, saveLabel, cancelLabel, loadingLabel;
  final List<Widget> rows;
  final bool busy, provisional;
  final String? failureMessage;
  final VoidCallback? onSave, onCancel;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final privacy = kind == AccountChoiceSheetKind.privacyAudience;
    final base = privacy
        ? 'account.privacy.audience'
        : 'account.devices.inactivity';
    final content = Material(
      color: roles.surfaceContainerBase,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          _M.pageHeadingPaddingInline,
          _M.inviteSheetTop,
          _M.pageHeadingPaddingInline,
          _M.inviteSheetBottom +
              _M.sectionPadding +
              MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _M.sectionPadding,
          children: [
            Center(
              child: Container(
                width: _M.inviteSheetGrabberWidth,
                height: _M.inviteSheetGrabberHeight,
                decoration: BoxDecoration(
                  color: roles.onSurfaceMuted,
                  borderRadius: BorderRadiusDirectional.circular(
                    _M.inviteSheetGrabberRadius,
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
              style: SettingsProfileInstanceText.inviteSection(persian: persian)
                  .copyWith(color: roles.onSurfaceVariant),
            ),
            if (privacy)
              SettingsGroup(
                elementId: '$base.choices',
                sourceNode: '23168:228665',
                rows: rows,
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              ),
            if (failureMessage case final message?)
              Semantics(liveRegion: true, child: SettingsGroupNote(message)),
            ButtonHitRegion(
              child: Column(
                spacing: _M.inviteSheetButtonGap,
                children: [
                  AppButton(
                    elementId: '$base.save',
                    label: saveLabel,
                    family: AppButtonFamily.fill,
                    backgroundColor: SettingsAccountInstanceColors.primary,
                    foregroundColor: SettingsAccountInstanceColors.onPrimary,
                    onPressed: onSave,
                    loading: busy,
                    loadingSemanticsLabel: loadingLabel,
                  ),
                  AppButton(
                    elementId: '$base.cancel',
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
    );
    if (privacy) {
      return accountInstanceIdentity(
        context,
        elementId: '$base.surface',
        componentId: 'account.privacy-audience-sheet',
        sourceNode: '23168:228658',
        rawName: 'Sheet',
        variants: {'sourcePoints': (!provisional).toString()},
        child: content,
      );
    }
    // D-292/R-125: a reused provisional selector, not a supplied Figma frame.
    return ElementIdentity(
      elementId: '$base.surface',
      runtimeLocator: UiIdentityScope.resolve(context),
      componentId: 'account.device-inactivity-sheet',
      structureRef: 'account.device-inactivity-sheet',
      fileKey: DesignSource.legacyGamesFileKey,
      variantId: null,
      componentSetId: null,
      rawSetName: 'Provisional device inactivity selector',
      rawVariantName: 'Month options',
      variants: const {'presentation': 'monthOptions'},
      declared: const {},
      resolved: const {
        'designerRequest': 'R-125',
        'reusedAnatomy': '23168:228658',
      },
      status: 'provisional',
      child: content,
    );
  }
}
