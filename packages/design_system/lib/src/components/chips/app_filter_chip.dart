import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../identity/element_identity.dart';
import '../../interaction/press_action.dart';
import '../../theme/bundled_typography.dart';
import '../../theme/themed_role.dart';
import '../../tokens/button_motion.dart';
import '../../tokens/generated/games_components.g.dart';

/// Size variants for [AppFilterChip].
enum AppFilterChipSize { small, medium }

enum AppFilterChipDismissPlacement { adjacent, inline }

enum AppFilterChipPresentation { standard, gamesChart, gamesRecent }

/// Roles for [AppFilterChip] per brightness.
abstract final class _FilterChipRoles {
  static const selectedBackground = ThemedRole(
    dark: 'On Surface/Emphasis',
    light: 'On Surface/Emphasis',
  );

  static const selectedForeground = ThemedRole(
    dark: 'Alpha/Black',
    light: 'Alpha/White',
  );

  static const unselectedBackground = ThemedRole(
    dark: 'Surface Container/Base',
    light: 'Surface Container/Base',
  );

  static const unselectedBorder = ThemedRole(
    dark: 'Outline/Variant',
    light: 'Outline/Variant',
  );

  static const unselectedForeground = ThemedRole(
    dark: 'On Surface/Base',
    light: 'On Surface/Base',
  );

  static const disabledForeground = ThemedRole(
    dark: 'On Surface/Disabled',
    light: 'On Surface/Disabled',
  );
}

/// Typography for [AppFilterChip].
abstract final class _FilterChipText {
  static final mediumSelected = BundledTypography.resolve(
    const TextStyle(
      fontFamily: 'Outfit',
      package: 'p2e_design_system',
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 18 / 14,
      letterSpacing: -0.56,
    ),
  );

  static final mediumUnselected = BundledTypography.resolve(
    const TextStyle(
      fontFamily: 'Outfit',
      package: 'p2e_design_system',
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 18 / 14,
      letterSpacing: -0.56,
    ),
  );

  static final smallSelected = BundledTypography.resolve(
    const TextStyle(
      fontFamily: 'Outfit',
      package: 'p2e_design_system',
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 16 / 12,
      letterSpacing: -0.4,
    ),
  );

  static final smallUnselected = BundledTypography.resolve(
    const TextStyle(
      fontFamily: 'Outfit',
      package: 'p2e_design_system',
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 16 / 12,
      letterSpacing: -0.4,
    ),
  );
}

/// A compact pill chip for filtering content, categories, tabs, or periods.
///
/// Implements Layer 1 Design System specifications from wireframes
/// (Figma nodes `1:4363`, `1:4364`, `1:4366`).
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.leadingIcon,
    this.count,
    this.onDismiss,
    this.dismissLabel,
    this.dismissEnabled = true,
    this.dismissPlacement = AppFilterChipDismissPlacement.adjacent,
    this.enabled = true,
    this.size = AppFilterChipSize.medium,
    this.presentation = AppFilterChipPresentation.standard,
  }) : assert(
         onDismiss == null || (dismissLabel != null && dismissLabel.length > 0),
         'A dismissible chip needs a dismiss label',
       ),
       assert(
         presentation != AppFilterChipPresentation.gamesRecent ||
             (!selected &&
                 size == AppFilterChipSize.medium &&
                 leadingIcon == null &&
                 count == null &&
                 onDismiss == null),
         'Games Recent Search 23115:70291 only has a medium unselected label without icon, count or dismiss.',
       );

  /// Identity contract v1.1 identifier.
  final String elementId;

  /// Optional route identity scope override.
  final UiRuntimeLocator? runtimeLocator;

  /// The text label displayed inside the chip.
  final String label;

  /// Whether this chip is currently selected (highlighted).
  final bool selected;

  /// Called when the chip is tapped with the new selection value.
  final ValueChanged<bool>? onSelected;

  /// Optional leading icon in start position.
  final AppIcon? leadingIcon;

  /// Optional count / badge number displayed after the label, e.g. "All (12)".
  final int? count;

  /// Removes the chip. Null keeps the existing selected/unselected chip.
  final VoidCallback? onDismiss;

  /// Spoken name for [onDismiss]. Required when [onDismiss] is set.
  final String? dismissLabel;

  final bool dismissEnabled;

  final AppFilterChipDismissPlacement dismissPlacement;

  /// Whether the chip is interactive.
  final bool enabled;

  /// Size variant determining height, padding, and text metrics.
  final AppFilterChipSize size;
  final AppFilterChipPresentation presentation;

  @override
  Widget build(BuildContext context) {
    final isInteractive = enabled && onSelected != null;
    final isSmall = size == AppFilterChipSize.small;
    final chart = presentation == AppFilterChipPresentation.gamesChart;
    final recent = presentation == AppFilterChipPresentation.gamesRecent;
    final sourcePill = chart || recent;
    final inlineDismiss =
        onDismiss != null &&
        dismissPlacement == AppFilterChipDismissPlacement.inline;
    const target = 48.0;

    // Tokens resolution
    final Color backgroundColor;
    final Color foregroundColor;
    final BorderSide borderSide;

    if (recent) {
      backgroundColor = const ThemedRole(
        dark: 'Surface Container/High',
        light: 'Surface Container/High',
      ).resolve(context);
      foregroundColor = _FilterChipRoles.unselectedForeground.resolve(context);
      borderSide = BorderSide.none;
    } else if (chart) {
      final inactiveFill = _FilterChipRoles.unselectedBackground.resolve(
        context,
      );
      backgroundColor = enabled && selected
          ? GamesComponentPaints.chartSelected.resolve(context)
          : enabled && Theme.of(context).brightness == Brightness.dark
          ? const ThemedRole(
              dark: 'Surface Container/High',
              light: 'Surface Container/Base',
            ).resolve(context)
          : inactiveFill.withValues(alpha: 0);
      foregroundColor = enabled && selected
          ? GamesComponentPaints.chartSelectedLabel.resolve(context)
          : const ThemedRole(
              dark: 'On Surface/Base',
              light: 'On Surface/Base',
            ).resolve(context);
      borderSide =
          enabled &&
              (selected || Theme.of(context).brightness == Brightness.dark)
          ? BorderSide.none
          : BorderSide(
              color: _FilterChipRoles.unselectedBorder.resolve(context),
            );
    } else if (!enabled) {
      backgroundColor = _FilterChipRoles.unselectedBackground.resolve(context);
      foregroundColor = _FilterChipRoles.disabledForeground.resolve(context);
      borderSide = BorderSide(
        color: _FilterChipRoles.unselectedBorder
            .resolve(context)
            .withValues(alpha: 0.38),
        width: 1.0,
      );
    } else if (selected) {
      backgroundColor = _FilterChipRoles.selectedBackground.resolve(context);
      foregroundColor = _FilterChipRoles.selectedForeground.resolve(context);
      borderSide = BorderSide.none;
    } else {
      backgroundColor = _FilterChipRoles.unselectedBackground.resolve(context);
      foregroundColor = _FilterChipRoles.unselectedForeground.resolve(context);
      borderSide = BorderSide(
        color: _FilterChipRoles.unselectedBorder.resolve(context),
        width: 1.0,
      );
    }

    final TextStyle textStyle;
    if (recent) {
      textStyle = GamesComponentText.recentChipLabel.copyWith(
        color: foregroundColor,
      );
    } else if (chart) {
      textStyle =
          (selected
                  ? GamesComponentText.chartChipSelected
                  : GamesComponentText.chartChipUnselected)
              .copyWith(color: foregroundColor);
    } else if (isSmall) {
      textStyle =
          (selected
                  ? _FilterChipText.smallSelected
                  : _FilterChipText.smallUnselected)
              .copyWith(color: foregroundColor);
    } else {
      textStyle =
          (selected
                  ? _FilterChipText.mediumSelected
                  : _FilterChipText.mediumUnselected)
              .copyWith(color: foregroundColor);
    }

    final hPadding = sourcePill
        ? GamesComponentMetrics.chartChipInset
        : (isSmall ? 10.0 : 14.0);
    final vPadding = chart && leadingIcon != null
        ? GamesComponentMetrics.chartChipIconVertical
        : sourcePill
        ? GamesComponentMetrics.chartChipVertical
        : (isSmall ? 4.0 : 7.0);
    final internalGap = isSmall ? 4.0 : 6.0;
    final iconSize = chart
        ? GamesComponentMetrics.chartChipIcon
        : isSmall
        ? 14.0
        : 16.0;

    final chipContent = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leadingIcon != null) ...[
          IconTheme.merge(
            data: IconThemeData(size: iconSize, color: foregroundColor),
            child: leadingIcon!.forControl(
              selected ? AppIconStyle.fill : AppIconStyle.outline,
            ),
          ),
          SizedBox(width: internalGap),
        ],
        _ChipLabel(
          expand: !chart,
          label: label,
          style: textStyle,
          inset: sourcePill ? GamesComponentMetrics.recentChipLabelInset : 0,
        ),
        if (count != null) ...[
          SizedBox(width: internalGap),
          () {
            final countLabel = '($count)';
            return Text(
              countLabel,
              style: textStyle.copyWith(
                fontWeight: FontWeight.w400,
                color: foregroundColor.withValues(alpha: 0.75),
              ),
              textAlign: TextAlign.start,
            );
          }(),
        ],
      ],
    );

    final decoration = BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadiusDirectional.all(
        Radius.circular(
          sourcePill ? GamesComponentMetrics.chartChipRadius : 100,
        ),
      ),
      border: borderSide != BorderSide.none
          ? Border.fromBorderSide(borderSide)
          : null,
    );
    final visualPill = DecoratedBox(
      decoration: decoration,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          hPadding,
          vPadding,
          sourcePill ? GamesComponentMetrics.chartChipEndInset : hPadding,
          vPadding,
        ),
        child: chipContent,
      ),
    );

    final touchBoundary = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: target, minWidth: target),
      child: Center(
        widthFactor: inlineDismiss ? 1 : null,
        heightFactor: inlineDismiss ? 1 : null,
        child: inlineDismiss
            ? Padding(
                padding: EdgeInsetsDirectional.only(
                  start: hPadding,
                  top: vPadding,
                  bottom: vPadding,
                ),
                child: chipContent,
              )
            : visualPill,
      ),
    );

    final Widget interactiveWidget;
    if (isInteractive) {
      interactiveWidget = PressAction(
        onPressed: () => onSelected!(!selected),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const StadiumBorder(),
        ),
        pressedScale: ButtonMotion.pressedScale,
        child: touchBoundary,
      );
    } else {
      interactiveWidget = Opacity(
        opacity: enabled ? 1.0 : 0.38,
        child: touchBoundary,
      );
    }

    final Widget? dismiss = onDismiss == null
        ? null
        : PressAction(
            onPressed: enabled && dismissEnabled ? onDismiss : null,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: const StadiumBorder(),
            ),
            pressedScale: ButtonMotion.pressedScale,
            child: Semantics(
              button: true,
              label: dismissLabel,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: target,
                  minWidth: target,
                ),
                child: Center(
                  widthFactor: inlineDismiss ? 1 : null,
                  heightFactor: inlineDismiss ? 1 : null,
                  child: AssetAppIcon(
                    AppIconId.closeSmall,
                    style: AppIconStyle.outline,
                    size: iconSize,
                    color: foregroundColor,
                    decorative: true,
                  ),
                ),
              ),
            ),
          );
    final controls = dismiss == null
        ? interactiveWidget
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (inlineDismiss)
                Flexible(child: interactiveWidget)
              else
                interactiveWidget,
              if (!inlineDismiss) SizedBox(width: internalGap),
              dismiss,
            ],
          );
    const inlineInset =
        (target - GamesComponentMetrics.searchRecentChipHeight) / 2;
    final source = recent
        ? '23115:70291'
        : chart
        ? (selected ? '23115:71639' : '23115:71640')
        : inlineDismiss
        ? '19191:22241'
        : (selected ? '1:4364' : '1:4366');
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'chip.filter-chip',
      structureRef: 'chip.filter-chip',
      fileKey: inlineDismiss || sourcePill
          ? 'fIJ70UuEUkL93YMFsNeket'
          : '7BurKbCwclcabEGJ7cLcKz',
      variantId: source,
      componentSetId: null,
      rawSetName: 'Filter Chips',
      rawVariantName: selected ? 'selected' : 'unselected',
      variants: {
        'size': size.name,
        'selected': selected.toString(),
        'enabled': enabled.toString(),
        'hasIcon': (leadingIcon != null).toString(),
        'hasCount': (count != null).toString(),
        if (onDismiss != null) 'hasDismiss': 'true',
        if (inlineDismiss) 'dismissPlacement': dismissPlacement.name,
        if (sourcePill) 'presentation': presentation.name,
      },
      declared: {'label': label, 'count': count},
      resolved: {'source': source, 'selected': selected},
      status: 'provisional',
      child: inlineDismiss
          ? Stack(
              children: [
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  top: inlineInset,
                  bottom: inlineInset,
                  child: DecoratedBox(decoration: decoration),
                ),
                controls,
              ],
            )
          : controls,
    );
  }
}

/// A horizontal scrollable or fixed container for a sequence of [AppFilterChip]s.
///
/// Implements Layer 1 Design System specifications from wireframes
/// (Figma node `1:4363`).
class AppFilterBar extends StatelessWidget {
  const AppFilterBar({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.chips,
    this.padding = const EdgeInsetsDirectional.symmetric(horizontal: 16),
    this.gap = 8.0,
    this.isScrollable = true,
    this.wrap = false,
  });

  /// Identity contract v1.1 identifier.
  final String elementId;

  /// Optional route identity scope override.
  final UiRuntimeLocator? runtimeLocator;

  /// The list of [AppFilterChip] widgets to layout.
  final List<Widget> chips;

  /// Outer padding around the chips list.
  final EdgeInsetsDirectional padding;

  /// Horizontal gap between consecutive chips.
  final double gap;

  /// Whether the bar scrolls horizontally when content overflows.
  final bool isScrollable;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final List<Widget> items = [];
    for (int i = 0; i < chips.length; i++) {
      if (i > 0) {
        items.add(SizedBox(width: gap));
      }
      items.add(chips[i]);
    }

    final row = Row(
      mainAxisSize: isScrollable ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: items,
    );

    final Widget barContent;
    if (wrap) {
      barContent = Padding(
        padding: padding,
        child: Wrap(spacing: gap, children: chips),
      );
    } else if (isScrollable) {
      barContent = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: padding,
        child: row,
      );
    } else {
      barContent = Padding(padding: padding, child: row);
    }

    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'chip.filter-bar',
      structureRef: 'chip.filter-bar',
      fileKey: '7BurKbCwclcabEGJ7cLcKz',
      variantId: '1:4363',
      componentSetId: null,
      rawSetName: 'Filter Chips',
      rawVariantName: 'row',
      variants: {
        'scrollable': (isScrollable && !wrap).toString(),
        if (wrap) 'wrap': 'true',
        'chipCount': chips.length.toString(),
      },
      declared: const {},
      resolved: const {'source': '1:4363'},
      status: 'provisional',
      child: barContent,
    );
  }
}

class _ChipLabel extends StatelessWidget {
  const _ChipLabel({
    required this.expand,
    required this.label,
    required this.style,
    required this.inset,
  });

  final bool expand;
  final String label;
  final TextStyle style;
  final double inset;

  @override
  Widget build(BuildContext context) {
    final text = Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: inset),
      child: Text(
        label,
        style: style,
        textAlign: TextAlign.start,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    return expand ? Flexible(child: text) : text;
  }
}
