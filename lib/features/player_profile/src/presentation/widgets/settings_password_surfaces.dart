import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _S = SettingsAccountInstanceMetrics;

enum SettingsPasswordFlowKind { account, twoStep }

class SettingsPasswordSheetSurface extends StatelessWidget {
  const SettingsPasswordSheetSurface({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.actions,
    required this.sourceNode,
    this.footer,
    this.kind = SettingsPasswordFlowKind.account,
  });
  final String title, subtitle, sourceNode;
  final Widget child, actions;
  final Widget? footer;
  final SettingsPasswordFlowKind kind;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final BorderRadiusGeometry radius = keyboard
        ? BorderRadiusDirectional.circular(_S.sheetTopRadius)
        : const BorderRadiusDirectional.vertical(
            top: Radius.circular(_S.sheetTopRadius),
          );
    final body = Material(
      color: roles.surfaceContainerBase,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _S.sheetHandleHeight,
            child: AccountSourceArtwork(
              keyboard
                  ? SettingsAccountArtwork.passwordKeyboardHandle
                  : SettingsAccountArtwork.modalHandle,
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _S.sheetHeaderPaddingInline,
              vertical: _S.sheetHeaderPaddingBlock,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _S.sheetHeaderGap,
              children: [
                Text(
                  title,
                  style: SettingsAccountInstanceText.sheetTitle(
                    persian: persian,
                  ).copyWith(color: roles.onSurfaceEmphasis),
                ),
                Text(
                  subtitle,
                  style:
                      SettingsAccountInstanceText.sheetSubtitle(
                        persian: persian,
                      ).copyWith(
                        color: kind == SettingsPasswordFlowKind.twoStep
                            ? roles.onSurfaceEmphasis
                            : roles.onSurfaceBase,
                      ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              _S.switchBodyPaddingInline,
              0,
              _S.switchBodyPaddingInline,
              _S.switchBodyPaddingBottom,
            ),
            child: child,
          ),
          ButtonHitRegion(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(_S.sheetActionPadding),
              child: actions,
            ),
          ),
          ?footer,
        ],
      ),
    );
    return accountInstanceIdentity(
      context,
      elementId: kind == SettingsPasswordFlowKind.twoStep
          ? 'account.two-step.password'
          : 'account.password.sheet.surface',
      componentId: kind == SettingsPasswordFlowKind.twoStep
          ? 'account.two-step-password-sheet'
          : 'account.password-sheet',
      sourceNode: sourceNode,
      rawName: 'Modal Frame',
      child: Padding(
        padding: keyboard
            ? const EdgeInsetsDirectional.all(_M.passwordSheetKeyboardInset)
            : EdgeInsetsDirectional.zero,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: keyboard
                ? Border.all(
                    width: _M.passwordKeyboardStroke,
                    color:
                        SettingsProfileInstanceColors.passwordKeyboardOutline,
                  )
                : null,
            boxShadow: keyboard
                ? [SettingsProfileInstanceShadows.passwordKeyboard]
                : null,
          ),
          child: Padding(
            padding: keyboard
                ? const EdgeInsetsDirectional.all(_M.passwordKeyboardStroke)
                : EdgeInsetsDirectional.zero,
            child: ClipRRect(borderRadius: radius, child: body),
          ),
        ),
      ),
    );
  }
}

class SettingsPasswordActions extends StatelessWidget {
  const SettingsPasswordActions({
    super.key,
    required this.cancelLabel,
    required this.primaryLabel,
    required this.loadingLabel,
    required this.onCancel,
    this.onPrimary,
    this.busy = false,
    this.kind = SettingsPasswordFlowKind.account,
  });
  final String cancelLabel, primaryLabel, loadingLabel;
  final VoidCallback onCancel;
  final VoidCallback? onPrimary;
  final bool busy;
  final SettingsPasswordFlowKind kind;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final cancel = AppButton(
      elementId: kind == SettingsPasswordFlowKind.twoStep
          ? 'account.two-step.password.cancel'
          : 'account.password.cancel',
      label: cancelLabel,
      type: AppButtonType.tonal,
      backgroundColor: roles.surfaceContainerHigh,
      foregroundColor: roles.onSurfaceEmphasis,
      onPressed: onCancel,
    );
    return Row(
      spacing: _S.sheetActionGap,
      children: [
        if (MediaQuery.textScalerOf(context).scale(1) > 1)
          Flexible(child: cancel)
        else
          cancel,
        Expanded(
          child: AppButton(
            elementId: kind == SettingsPasswordFlowKind.twoStep
                ? 'account.two-step.password.continue'
                : 'account.password.continue',
            label: primaryLabel,
            family: AppButtonFamily.fill,
            backgroundColor: SettingsAccountInstanceColors.primary,
            foregroundColor: SettingsAccountInstanceColors.onPrimary,
            loading: busy,
            loadingSemanticsLabel: loadingLabel,
            onPressed: onPrimary,
          ),
        ),
      ],
    );
  }
}

class SettingsRecoveryOption extends StatelessWidget {
  const SettingsRecoveryOption({
    super.key,
    required this.elementId,
    required this.label,
    required this.destination,
    required this.email,
    required this.selected,
    this.onPressed,
  });
  final String elementId, label, destination;
  final bool email, selected;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.password-recovery-option',
      sourceNode: email ? '23168:229653' : '23168:229654',
      rawName: email ? 'Option · Email' : 'Option · Phone',
      child: Semantics(
        label: '$label, $destination',
        checked: selected,
        inMutuallyExclusiveGroup: true,
        child: TextButton(
          onPressed: onPressed,
          style: ButtonStyle(
            padding: const WidgetStatePropertyAll(
              EdgeInsetsDirectional.all(_M.passwordOptionPadding),
            ),
            minimumSize: const WidgetStatePropertyAll(
              Size(0, _M.passwordOptionMinimumHeight),
            ),
            backgroundColor: WidgetStatePropertyAll(roles.surfaceContainerHigh),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadiusDirectional.circular(
                  _M.passwordOptionRadius,
                ),
                side: BorderSide(
                  width: _M.passwordOptionStroke,
                  color: selected
                      ? SettingsAccountInstanceColors.primary
                      : roles.surfaceContainerHigh,
                ),
              ),
            ),
          ),
          child: ExcludeSemantics(
            child: Row(
              spacing: _M.passwordOptionGap,
              children: [
                Container(
                  width: _M.passwordOptionIconTile,
                  height: _M.passwordOptionIconTile,
                  alignment: AlignmentDirectional.center,
                  decoration: BoxDecoration(
                    color: roles.surfaceContainerHighest,
                    borderRadius: BorderRadiusDirectional.circular(
                      _M.passwordOptionIconRadius,
                    ),
                  ),
                  child: AccountSourceArtwork(
                    email
                        ? SettingsAccountArtwork.passwordRecoveryEmail
                        : SettingsAccountArtwork.passwordRecoveryPhone,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: SettingsProfileInstanceText.gameTitle(
                          persian: persian,
                        ).copyWith(color: roles.onSurfaceEmphasis),
                      ),
                      Text(
                        destination,
                        style: SettingsProfileInstanceText.bioOptional(
                          persian: persian,
                        ).copyWith(color: roles.onSurfaceMuted),
                      ),
                    ],
                  ),
                ),
                // Same source radio indicator as Language; the whole option owns focus.
                AppRadioMark(
                  elementId:
                      'account.password.recovery.${email ? 'email' : 'phone'}.mark',
                  selected: selected,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsPasswordStrength extends StatelessWidget {
  const SettingsPasswordStrength({
    super.key,
    required this.score,
    required this.met,
    required this.labels,
    required this.title,
    required this.level,
  });
  final int score;
  final List<bool> met;
  final List<String> labels;
  final String title, level;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final style = SettingsProfileInstanceText.passwordFloatingLabel(
      persian: persian,
    );
    Widget rule(int i) => Expanded(
      child: Row(
        spacing: _M.passwordRuleGap,
        children: [
          if (met[i])
            const AccountSourceArtwork(SettingsAccountArtwork.passwordRuleMet)
          else
            SizedBox.square(
              dimension: _M.passwordRuleIcon,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: roles.color('Outline/Base'),
                    width: _M.settingsChoiceBorder,
                  ),
                ),
              ),
            ),
          Expanded(
            child: Text(
              labels[i],
              style: style.copyWith(color: roles.onSurfaceBase),
            ),
          ),
        ],
      ),
    );
    return accountInstanceIdentity(
      context,
      elementId: 'account.password.strength',
      componentId: 'account.password-strength',
      sourceNode: '23168:229747',
      rawName: 'Password Power',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _M.passwordPowerPaddingInline,
              vertical: _M.passwordPowerPaddingBlock,
            ),
            child: Column(
              spacing: _M.passwordPowerGap,
              children: [
                Row(
                  spacing: _M.passwordRulesGap,
                  children: [
                    for (var i = 0; i < 4; i++)
                      Expanded(
                        child: SizedBox(
                          height: SettingsAccountArtwork
                              .passwordStrengthSegment
                              .height,
                          child: LayoutBuilder(
                            builder: (context, bounds) => OverflowBox(
                              minWidth:
                                  bounds.maxWidth + _M.passwordFieldStroke * 2,
                              maxWidth:
                                  bounds.maxWidth + _M.passwordFieldStroke * 2,
                              minHeight: SettingsAccountArtwork
                                  .passwordStrengthSegment
                                  .height,
                              maxHeight: SettingsAccountArtwork
                                  .passwordStrengthSegment
                                  .height,
                              child: Opacity(
                                opacity: i < score
                                    ? 1
                                    : GamesComponentMetrics
                                          .switchDisabledOpacity,
                                child: FittedBox(
                                  fit: BoxFit.fill,
                                  child: const AccountSourceArtwork(
                                    SettingsAccountArtwork
                                        .passwordStrengthSegment,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: SettingsProfileInstanceText.bioOptional(
                          persian: persian,
                        ).copyWith(color: roles.onSurfaceVariant),
                      ),
                    ),
                    Text(
                      level,
                      style:
                          SettingsProfileInstanceText.passwordStrengthLevel(
                            persian: persian,
                          ).copyWith(
                            color: score == 4
                                ? SettingsProfileInstanceColors.passwordStrong
                                : roles.onSurfaceBase,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _M.passwordRulesPadding,
              vertical: _M.passwordRulesPaddingBlock,
            ),
            decoration: BoxDecoration(
              color: roles.surfaceContainerBase,
              borderRadius: BorderRadiusDirectional.circular(
                _M.passwordOptionRadius,
              ),
            ),
            child: Column(
              spacing: _M.passwordRulesGap,
              children: [
                Row(spacing: _M.passwordRulesGap, children: [rule(0), rule(1)]),
                Row(spacing: _M.passwordRulesGap, children: [rule(2), rule(3)]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
