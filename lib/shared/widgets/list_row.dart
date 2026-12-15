import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/list_row_tokens.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

export 'package:mygame_p2e/shared/tokens/list_row_tokens.dart'
    show ListRowTrailing, ListRowTone, ListRowValueLayout;

/// Master Settings Row (`20686:198749`): icon, label, optional detail and a
/// trailing value+chevron / value / switch / radio / reward. Trailing=badge is
/// Master Menu Item (`21058:74580`, D-430): the account menu row.
///
/// Presentational (L2): all text arrives localized. D-429 adds the Settings
/// product needs: caller [artwork], [tone], [valueLayout], [togglePending]
/// and [labelPersian]; `SettingsRow` renders through this widget.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.elementId,
    required this.label,
    this.detail,
    this.icon,
    this.artwork,
    this.trailing = ListRowTrailing.chevron,
    this.tone = ListRowTone.standard,
    this.valueLayout = ListRowValueLayout.hug,
    this.value,
    this.toggled = false,
    this.togglePending = false,
    this.selected = false,
    this.rewardAmount,
    this.rewardUnit,
    this.labelPersian = false,
    this.reserveIcon = false,
    this.onPressed,
    this.onToggle,
    this.runtimeLocator,
  }) : assert(
         icon == null || artwork == null,
         'Pass the registry icon or caller artwork, not both',
       ),
       assert(
         trailing != ListRowTrailing.reward ||
             (rewardAmount != null && rewardUnit != null),
         'Master Trailing=Reward needs rewardAmount and rewardUnit',
       );

  final String elementId, label;
  final String? detail, value, rewardAmount, rewardUnit;

  /// Registry glyph, drawn Outline 24.
  final AppIconId? icon;

  /// Caller artwork in the same 24 slot (Settings source SVGs).
  final AppIcon? artwork;
  final ListRowTrailing trailing;
  final ListRowTone tone;
  final ListRowValueLayout valueLayout;

  /// Toggle: [toggled] is the state; [togglePending] keeps the switch slot
  /// empty while the value loads.
  final bool toggled, togglePending, selected;

  /// The label is Persian text inside an English page (a language name).
  final bool labelPersian;

  /// Keep the 24 icon slot when there is no icon (Settings rows align their
  /// labels even while an artwork SVG is pending).
  final bool reserveIcon;
  final VoidCallback? onPressed;
  final ValueChanged<bool>? onToggle;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final persian = AppLocaleProfile.of(context).usesArabicScript;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    TextStyle text(
      double size,
      double line,
      FontWeight weight,
      Color color, {
      bool persianText = false,
      double tracking = 0,
    }) => BundledTypography.resolve(
      TextStyle(
        fontFamily: BundledTypography.family(persian: persian || persianText),
        fontFamilyFallback: BundledTypography.fallbackFor(
          persian: persian || persianText,
        ),
        fontSize: size,
        height: line / size,
        fontWeight: weight,
        letterSpacing: persian || persianText ? null : tracking,
        color: color,
        decoration: TextDecoration.none,
      ),
    );
    final muted = tone == ListRowTone.muted;
    final menu = trailing == ListRowTrailing.badge;
    final ink = switch (tone) {
      ListRowTone.standard => roles.color(
        menu ? 'On Surface/Emphasis' : 'On Surface/Base',
      ),
      ListRowTone.destructive => roles.rose500,
      ListRowTone.muted => HtmlJourneyTokens.obGray,
    };
    final chevron = AssetAppIcon(
      AppIconId.chevronRight,
      style: AppIconStyle.outline,
      size: ListRowTokens.chevron,
      color: muted ? ink : roles.color('On Surface/Variant'),
      decorative: true,
    );
    final showValue = value != null && value != '';
    Widget valueText() => Text(
      value!,
      key: const ValueKey('list-row-value'),
      textAlign: TextAlign.end,
      style: text(
        ListRowTokens.valueSize,
        persian ? ListRowTokens.valueLineFa : ListRowTokens.valueLine,
        FontWeight.w400,
        muted ? ink : roles.color('Action/Accent'),
      ),
    );
    Widget valueAndChevron({required bool fill}) => Row(
      mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: ListRowTokens.trailingGap,
      children: [
        if (showValue) fill ? Flexible(child: valueText()) : valueText(),
        if (trailing == ListRowTrailing.chevron) chevron,
      ],
    );
    Widget? glyph;
    if (icon case final icon?) {
      glyph = AssetAppIcon(
        icon,
        style: AppIconStyle.outline,
        size: ListRowTokens.icon,
        color: ink,
        decorative: true,
      );
    } else if (artwork case final artwork?) {
      final drawn = artwork.forControl(AppIconStyle.outline);
      glyph = IconTheme.merge(
        data: IconThemeData(size: ListRowTokens.icon, color: ink),
        child: muted
            ? ColorFiltered(
                colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
                child: drawn,
              )
            : drawn,
      );
    }
    final valueTrailing =
        trailing == ListRowTrailing.value ||
        trailing == ListRowTrailing.chevron;
    final shared =
        valueTrailing &&
        showValue &&
        (valueLayout == ListRowValueLayout.flexible ||
            valueLayout == ListRowValueLayout.extended);
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ListRowTokens.minHeight),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: ListRowTokens.paddingInline,
          vertical: ListRowTokens.paddingBlock,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            spacing: ListRowTokens.gap,
            children: [
              if (glyph != null || reserveIcon)
                SizedBox.square(dimension: ListRowTokens.icon, child: glyph),
              Expanded(
                flex: shared ? 2 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: ListRowTokens.metaGap(persian: persian),
                  children: [
                    Text(
                      label,
                      key: const ValueKey('list-row-label'),
                      style: text(
                        ListRowTokens.labelSize,
                        menu && persian
                            ? ListRowTokens.menuLabelLineFa
                            : persian
                            ? ListRowTokens.labelLineFa
                            : ListRowTokens.labelLine,
                        FontWeight.w500,
                        ink,
                        persianText: labelPersian,
                        tracking: menu ? ListRowTokens.menuLabelTracking : 0,
                      ),
                    ),
                    if (detail case final detail?)
                      Text(
                        detail,
                        key: const ValueKey('list-row-detail'),
                        style: text(
                          ListRowTokens.detailSize,
                          persian
                              ? ListRowTokens.detailLineFa
                              : ListRowTokens.detailLine,
                          FontWeight.w400,
                          muted ? ink : roles.color('On Surface/Muted'),
                        ),
                      ),
                  ],
                ),
              ),
              if (menu)
                // A long badge wraps inside its share instead of overflowing.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth / 2,
                  ),
                  child: _control(roles, showValue: showValue),
                )
              else if (!valueTrailing)
                _control(roles, showValue: showValue)
              else if (shared)
                Flexible(
                  flex: valueLayout == ListRowValueLayout.extended ? 2 : 1,
                  child: valueAndChevron(fill: true),
                )
              else if (showValue && valueLayout == ListRowValueLayout.intrinsic)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth / 2,
                  ),
                  child: IntrinsicWidth(child: valueAndChevron(fill: true)),
                )
              else if (showValue || trailing == ListRowTrailing.chevron)
                valueAndChevron(fill: false),
            ],
          ),
        ),
      ),
    );
    final ids = _ids(persian);
    final radio = trailing == ListRowTrailing.radio;
    final toggle = trailing == ListRowTrailing.toggle;
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'list.row',
      structureRef: 'list.row',
      fileKey: DesignSource.masterFileKey,
      variantId: ids,
      componentSetId: menu ? '21058:74580' : '20686:198749',
      rawSetName: menu ? 'Menu Item' : 'Settings Row',
      rawVariantName: menu
          ? 'Language=${persian ? 'FA' : 'EN'}'
          : 'Trailing=${_name(trailing)}, Language=${persian ? 'FA' : 'EN'}',
      variants: {
        'trailing': trailing.name,
        if (menu) 'showBadge': showValue.toString(),
        if (tone != ListRowTone.standard) 'tone': tone.name,
      },
      resolved: const {},
      declared: const {},
      child: toggle
          ? _toggleRow(row)
          : Semantics(
              container: true,
              // A Menu Item stays a (disabled) button without an action.
              button: menu || (!radio && onPressed != null),
              checked: radio ? selected : null,
              inMutuallyExclusiveGroup: radio ? true : null,
              enabled: menu || radio || onPressed != null
                  ? onPressed != null
                  : null,
              label: [
                label,
                detail,
                if (showValue) value,
              ].whereType<String>().join(', '),
              onTap: onPressed,
              child: ExcludeSemantics(
                child: onPressed == null && !menu
                    ? row
                    : PressAction(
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

  /// Trailing=Toggle: the switch is laid over the reserved slot so its 48
  /// touch target does not grow the 56 row. With [onPressed] the whole row
  /// toggles and the switch only shows the state.
  Widget _toggleRow(Widget row) {
    final whole = onPressed != null;
    Widget control = AppSwitch(
      elementId: '$elementId.switch',
      label: label,
      state: toggled ? AppSwitchState.on : AppSwitchState.off,
      onChanged: onToggle == null
          ? null
          : (state) => onToggle!(state == AppSwitchState.on),
    );
    if (whole) control = IgnorePointer(child: ExcludeFocus(child: control));
    final stack = Stack(
      children: [
        row,
        if (!togglePending)
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: ListRowTokens.paddingInline,
            child: Center(child: control),
          ),
      ],
    );
    if (!whole) return Semantics(container: true, child: stack);
    return Semantics(
      container: true,
      label: label,
      toggled: toggled,
      enabled: true,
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
          child: stack,
        ),
      ),
    );
  }

  Widget _control(dynamic roles, {required bool showValue}) {
    switch (trailing) {
      case ListRowTrailing.badge:
        // Master Menu Item: Large Badge, Palette/Primary on Primary Container.
        return showValue
            ? AppBadge(
                elementId: '$elementId.badge',
                label: value!,
                size: BadgeSize.large,
                appearance: BadgeAppearance.tonal,
                tone: BadgeTone.primary,
              )
            : const SizedBox.shrink();
      case ListRowTrailing.toggle:
        // The switch is laid over this slot (see build) so its 48 touch
        // target does not grow the 56 row.
        return const SizedBox(
          width: ListRowTokens.switchWidth,
          height: ListRowTokens.switchHeight,
        );
      case ListRowTrailing.radio:
        return AppRadioMark(elementId: '$elementId.mark', selected: selected);
      case ListRowTrailing.reward:
        return PriceTag(
          elementId: '$elementId.reward',
          amount: rewardAmount!,
          unit: rewardUnit!,
          size: PriceTagSize.small,
        );
      case ListRowTrailing.value:
      case ListRowTrailing.chevron:
        return const SizedBox.shrink();
    }
  }

  /// Master variant ids (EN / FA); Toggle and Radio resolve On/Off.
  String? _ids(bool persian) {
    final ids = switch (trailing) {
      ListRowTrailing.chevron => ('20686:198681', '21059:334'),
      ListRowTrailing.value => ('20686:198694', '21059:345'),
      ListRowTrailing.toggle =>
        toggled ? ('20686:198705', '21059:355') : ('20686:198718', '21059:364'),
      ListRowTrailing.radio =>
        selected
            ? ('20686:198729', '21059:373')
            : ('20686:198739', '21059:382'),
      ListRowTrailing.reward => ('20737:205736', '21059:391'),
      ListRowTrailing.badge => ('19859:43453', '21058:74564'),
    };
    return persian ? ids.$2 : ids.$1;
  }

  static String _name(ListRowTrailing t) => switch (t) {
    ListRowTrailing.chevron => 'Chevron',
    ListRowTrailing.value => 'Value',
    ListRowTrailing.toggle => 'Toggle',
    ListRowTrailing.radio => 'Radio',
    ListRowTrailing.reward => 'Reward',
    ListRowTrailing.badge => 'Badge',
  };
}
