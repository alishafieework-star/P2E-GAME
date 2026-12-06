import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';
import '../../../../../shared/widgets/settings_choice_mark.dart';
export '../../../../../shared/widgets/settings_choice_mark.dart';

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
    required this.rows,
  });

  final String elementId, sourceNode;
  final String? title;
  final List<Widget> rows;
  final bool emphasizeText;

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
                    color: emphasizeText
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

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.elementId,
    required this.sourceNode,
    required this.label,
    this.icon,
    this.emphasizeIcon = false,
    this.emphasizeText = false,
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

  final String elementId, sourceNode, label;
  final AppIcon? icon;
  final bool emphasizeIcon,
      emphasizeText,
      hasSwitch,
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
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final labelPaint = destructive ? roles.rose500 : roles.onSurfaceBase;
    final chevron = AssetAppIcon(
      AppIconId.chevronRight,
      style: AppIconStyle.outline,
      size: _Metrics.summaryChevron,
      color: roles.color('On Surface/Variant'),
      decorative: true,
    );
    Widget trailingValue(String text) => Row(
      mainAxisSize: valueLayout == SettingsValueLayout.sourceIntrinsic
          ? MainAxisSize.min
          : MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: _Metrics.settingsRowValueGap,
      children: [
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.end,
            style: _Text.settingsRowValue(persian: persian)
                .copyWith(color: SettingsAccountInstanceColors.primary),
          ),
        ),
        if (showChevron) chevron,
      ],
    );
    final row = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: _Metrics.summaryMinimumHeight,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: _Metrics.preferencePaddingInline,
          vertical: _Metrics.preferencePaddingBlock,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            spacing: _Metrics.preferenceGap,
            children: [
              SizedBox.square(
                dimension: _Metrics.preferenceIcon,
                // The source artwork slot remains reserved when its SVG is pending.
                child: icon == null
                    ? null
                    : IconTheme.merge(
                        data: IconThemeData(
                          size: _Metrics.preferenceIcon,
                          color: emphasizeIcon
                              ? roles.onSurfaceEmphasis
                              : labelPaint,
                        ),
                        child: icon!.forControl(AppIconStyle.outline),
                      ),
              ),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _Metrics.statGap,
                  children: [
                    Text(
                      label,
                      style:
                          _Text.summaryLabel(
                            persian: persian || labelUsesPersian,
                          ).copyWith(
                            color: emphasizeText && !destructive
                                ? roles.onSurfaceEmphasis
                                : labelPaint,
                          ),
                    ),
                    if (detail case final detail?)
                      Text(
                        detail,
                        style: _Text.settingsRowDetail(persian: persian)
                            .copyWith(
                              color: emphasizeText
                                  ? roles.onSurfaceBase
                                  : roles.onSurfaceMuted,
                            ),
                      ),
                  ],
                ),
              ),
              if (hasSwitch)
                const SizedBox(
                  width: _Metrics.preferenceSwitchWidth,
                  height: _Metrics.preferenceSwitchHeight,
                )
              else if (selected case final selected?)
                SettingsChoiceMark(selected: selected)
              else if (value case final value?)
                if (valueLayout == SettingsValueLayout.sourceIntrinsic)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth / 2,
                    ),
                    child: IntrinsicWidth(child: trailingValue(value)),
                  )
                else
                  Flexible(
                    flex: extendedValue ? 2 : 1,
                    child: trailingValue(value),
                  )
              else if (showChevron)
                chevron,
            ],
          ),
        ),
      ),
    );
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.settings-row',
      sourceNode: sourceNode,
      rawName: 'Settings Row',
      variants: {
        'control': selected != null
            ? 'choice'
            : hasSwitch
            ? 'switch'
            : showChevron
            ? 'chevron'
            : 'none',
        'hasOriginalArtwork': (icon != null).toString(),
        'enabled': (onPressed != null || onChanged != null).toString(),
      },
      child: hasSwitch
          ? Stack(
              children: [
                row,
                if (switchState case final state?)
                  PositionedDirectional(
                    top: 0,
                    bottom: 0,
                    end: _Metrics.preferencePaddingInline,
                    child: Center(
                      child: AppSwitch(
                        elementId: '$elementId.switch',
                        label: label,
                        state: state,
                        onChanged: onChanged,
                      ),
                    ),
                  ),
              ],
            )
          : Semantics(
              button: selected == null && (showChevron || onPressed != null),
              checked: selected,
              inMutuallyExclusiveGroup: selected == null ? null : true,
              enabled: selected != null || showChevron || onPressed != null
                  ? onPressed != null
                  : null,
              label: [label, detail, value].whereType<String>().join(', '),
              onTap: onPressed,
              child: ExcludeSemantics(
                child: PressAction(
                  onPressed: onPressed,
                  pressedScale: ButtonMotion.rowPressedScale,
                  style: const ButtonStyle(
                    padding: WidgetStatePropertyAll(EdgeInsets.zero),
                    minimumSize: WidgetStatePropertyAll(Size.zero),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: row,
                ),
              ),
            ),
    );
  }
}
