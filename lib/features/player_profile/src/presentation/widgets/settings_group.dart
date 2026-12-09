import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/widgets/list_row.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import '../../../../../shared/widgets/settings_text_tone.dart';

import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _Metrics = SettingsProfileInstanceMetrics;
typedef _Text = SettingsProfileInstanceText;

class SettingsGroupsLayout extends StatelessWidget {
  const SettingsGroupsLayout({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      _Metrics.invitePageInline,
      0,
      _Metrics.invitePageInline,
      _Metrics.invitePageBottom,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _Metrics.bioGap,
      children: children,
    ),
  );
}

class SettingsGroupNote extends StatelessWidget {
  const SettingsGroupNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: _Metrics.inviteLabelInset,
      ),
      child: Text(
        text,
        style: _Text.inviteNote(
          persian: Directionality.of(context) == TextDirection.rtl,
        ).copyWith(color: roles.color('On Surface/Muted')),
      ),
    );
  }
}

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    super.key,
    required this.elementId,
    required this.sourceNode,
    this.title,
    this.emphasizeText = false,
    this.tone = SettingsTextTone.source,
    required this.rows,
  });

  final String elementId, sourceNode;
  final String? title;
  final List<Widget> rows;
  final bool emphasizeText;
  final SettingsTextTone tone;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.settings-group',
      sourceNode: sourceNode,
      rawName: 'Group',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _Metrics.bioGap,
        children: [
          if (title case final heading?)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: _Metrics.inviteLabelInset,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  heading,
                  style: _Text.inviteSection(persian: persian).copyWith(
                    color: tone == SettingsTextTone.uniformGray
                        ? HtmlJourneyTokens.obGray
                        : emphasizeText
                        ? roles.onSurfaceEmphasis
                        : roles.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          Material(
            color: roles.surfaceContainerBase,
            borderRadius: BorderRadiusDirectional.circular(
              _Metrics.inviteGroupRadius,
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0)
                    Divider(
                      height: SettingsAccountInstanceMetrics.dividerExtent,
                      thickness: SettingsAccountInstanceMetrics.dividerExtent,
                      color: roles.color('Outline/Variant'),
                    ),
                  row,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum SettingsValueLayout { flexible, sourceIntrinsic }

/// Settings source row, rendered by the L2 Master [ListRow] (D-429). The
/// parameters keep the Settings call sites unchanged; the appearance and the
/// Master identity come from [ListRow].
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.elementId,
    required this.sourceNode,
    required this.label,
    this.icon,
    this.tone = SettingsTextTone.source,
    this.destructive = false,
    this.showChevron = true,
    this.selected,
    this.labelUsesPersian = false,
    this.extendedValue = false,
    this.valueLayout = SettingsValueLayout.flexible,
    this.detail,
    this.value,
    this.onPressed,
    this.hasSwitch = false,
    this.switchState,
    this.onChanged,
  });

  /// [sourceNode] names the Settings v2 source instance; the rendered identity
  /// is Master Settings Row (D-429).
  final String elementId, sourceNode, label;
  final AppIcon? icon;
  final SettingsTextTone tone;
  final bool hasSwitch,
      destructive,
      showChevron,
      labelUsesPersian,
      extendedValue;
  final bool? selected;
  final SettingsValueLayout valueLayout;
  final String? detail, value;
  final VoidCallback? onPressed;
  final AppSwitchState? switchState;
  final ValueChanged<AppSwitchState>? onChanged;

  @override
  Widget build(BuildContext context) {
    final trailing = hasSwitch
        ? ListRowTrailing.toggle
        : selected != null
        ? ListRowTrailing.radio
        : showChevron
        ? ListRowTrailing.chevron
        : ListRowTrailing.value;
    return ListRow(
      elementId: elementId,
      label: label,
      detail: detail,
      artwork: icon,
      reserveIcon: true,
      trailing: trailing,
      tone: tone == SettingsTextTone.uniformGray
          ? ListRowTone.muted
          : destructive
          ? ListRowTone.destructive
          : ListRowTone.standard,
      valueLayout: valueLayout == SettingsValueLayout.sourceIntrinsic
          ? ListRowValueLayout.intrinsic
          : extendedValue
          ? ListRowValueLayout.extended
          : ListRowValueLayout.flexible,
      value: hasSwitch || selected != null ? null : value,
      toggled: switchState == AppSwitchState.on,
      togglePending: hasSwitch && switchState == null,
      selected: selected ?? false,
      labelPersian: labelUsesPersian,
      onPressed: hasSwitch ? null : onPressed,
      onToggle: onChanged == null
          ? null
          : (on) => onChanged!(on ? AppSwitchState.on : AppSwitchState.off),
    );
  }
}
