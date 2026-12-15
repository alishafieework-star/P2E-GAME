import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/price_tag_tokens.dart';
import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';
import 'package:p2e_design_system/design_system.dart';

export 'package:mygame_p2e/shared/tokens/price_tag_tokens.dart'
    show PriceTagSize, PriceTagStyle, PriceTagType;

/// Master Price Tag (`20078:366`): icon + amount + unit.
///
/// Presentational (L2): amount and unit arrive localized (D-049). Additive:
/// existing `RewardPill` / `RewardBadge` are unchanged until their call sites
/// migrate (OD-03 Before/After PRs).
class PriceTag extends StatelessWidget {
  const PriceTag({
    super.key,
    required this.elementId,
    required this.amount,
    required this.unit,
    this.type = PriceTagType.points,
    this.size = PriceTagSize.medium,
    this.style = PriceTagStyle.pill,
    this.runtimeLocator,
  }) : assert(amount != '' && unit != '');

  final String elementId, amount, unit;
  final PriceTagType type;
  final PriceTagSize size;
  final PriceTagStyle style;
  final UiRuntimeLocator? runtimeLocator;

  bool get _hasIcon => type != PriceTagType.rial;

  @override
  Widget build(BuildContext context) {
    final persian = AppLocaleProfile.of(context).usesArabicScript;
    final theme = Theme.of(context);
    final roles = SkinTheme.of(context).valuesFor(theme.brightness);
    final font = PriceTagTokens.fontSize(size, persian: persian);
    final family = BundledTypography.family(persian: persian);
    TextStyle text(FontWeight weight, Color color) => BundledTypography.resolve(
      TextStyle(
        fontFamily: family,
        fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
        fontSize: font,
        height: PriceTagTokens.lineHeight(size) / font,
        fontWeight: weight,
        letterSpacing: 0,
        color: color,
        decoration: TextDecoration.none,
      ),
    );
    final amountStyle = text(
      FontWeight.w600,
      roles.color('On Surface/Emphasis'),
    );
    final unitStyle = text(
      style == PriceTagStyle.plain ? FontWeight.w400 : FontWeight.w500,
      roles.color('On Surface/Base'),
    );
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_hasIcon) ...[
          _icon(),
          const SizedBox(width: PriceTagTokens.iconGap),
        ],
        // Flexible so a narrow host at 2.0x wraps the amount instead of
        // overflowing; at 1.0x it hugs, matching Master.
        Flexible(
          child: Text(
            amount,
            key: const ValueKey('price-tag-amount'),
            // R9: the sign keeps its logical place; a forced LTR run would
            // put the plus on the wrong side in RTL (Figma 21039:158683).
            style: amountStyle,
          ),
        ),
        const SizedBox(width: PriceTagTokens.amountUnitGap),
        Text(unit, key: const ValueKey('price-tag-unit'), style: unitStyle),
      ],
    );
    final pad = _hasIcon
        ? EdgeInsetsDirectional.only(
            start: PriceTagTokens.pillNearPad,
            end: PriceTagTokens.iconFarPad(size),
            top: PriceTagTokens.pillVerticalPad,
            bottom: PriceTagTokens.pillVerticalPad,
          )
        : const EdgeInsetsDirectional.symmetric(
            horizontal: PriceTagTokens.pillFarPad,
            vertical: PriceTagTokens.pillVerticalPad,
          );
    final radius = BorderRadius.all(
      Radius.circular(PriceTagTokens.radius(size)),
    );
    final Widget body = switch (style) {
      PriceTagStyle.plain => content,
      PriceTagStyle.pill => DecoratedBox(
        decoration: BoxDecoration(
          color: roles.color('Surface Container/Highest'),
          borderRadius: radius,
        ),
        child: Padding(padding: pad, child: content),
      ),
      PriceTagStyle.overlay => DecoratedBox(
        decoration: BoxDecoration(
          color: roles
              .color('Surface Container/Highest')
              .withValues(alpha: PriceTagTokens.overlayAlpha),
          borderRadius: radius,
        ),
        child: Padding(padding: pad, child: content),
      ),
      // Master Glass: scrim + 1px White-14 border. The live backdrop blur
      // (Master 5) is omitted: on-card rewards repaint it under every card
      // while Home and Games scroll (D-129, E-120).
      PriceTagStyle.glass => DecoratedBox(
        decoration: BoxDecoration(
          color: HomePaints.overlayScrim.resolve(context),
          borderRadius: radius,
          border: Border.all(
            width: PriceTagTokens.glassBorder,
            color: roles
                .color('Alpha/White')
                .withValues(alpha: PriceTagTokens.glassBorderAlpha),
          ),
        ),
        // Master Glass frames include the 1px border in their height.
        child: Padding(
          padding: pad.add(
            const EdgeInsetsDirectional.all(PriceTagTokens.glassBorder),
          ),
          child: content,
        ),
      ),
    };
    final ids = _ids(persian);
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'price.tag',
      structureRef: 'price.tag',
      fileKey: DesignSource.masterFileKey,
      variantId: ids,
      componentSetId: '20078:366',
      rawSetName: 'Price Tag / Points',
      rawVariantName:
          'Type=${_t(type)}, Size=${_s(size)}, Style=${_st(style)}, '
          'Language=${persian ? 'FA' : 'EN'}',
      variants: {'type': type.name, 'size': size.name, 'style': style.name},
      resolved: const {},
      declared: const {},
      child: Semantics(
        container: true,
        excludeSemantics: true,
        label: '$amount $unit',
        child: body,
      ),
    );
  }

  /// Master "Price Tag / Icon" at the matching size (D-407).
  Widget _icon() => PriceTagIcon(
    switch (type) {
      PriceTagType.points => PriceTagIconType.points,
      PriceTagType.coins => PriceTagIconType.coins,
      PriceTagType.token => PriceTagIconType.token,
      PriceTagType.rial => PriceTagIconType.rial,
    },
    size: switch (size) {
      PriceTagSize.small => PriceTagIconSize.small,
      PriceTagSize.medium => PriceTagIconSize.medium,
      PriceTagSize.large => PriceTagIconSize.large,
    },
  );

  /// Master variant ids read so far (Medium); others stay null, never guessed.
  String? _ids(bool persian) {
    if (style == PriceTagStyle.overlay) return null;
    if (type == PriceTagType.token && style == PriceTagStyle.pill) {
      return switch ((size, persian)) {
        (PriceTagSize.small, false) => '19859:37704',
        (PriceTagSize.small, true) => '21033:88',
        (PriceTagSize.medium, false) => '20288:91956',
        (PriceTagSize.medium, true) => '21033:93',
        (PriceTagSize.large, false) => '20288:91974',
        (PriceTagSize.large, true) => '21033:98',
      };
    }
    if (size != PriceTagSize.medium) return null;
    return switch ((type, style, persian)) {
      (PriceTagType.points, PriceTagStyle.pill, false) => '20288:91870',
      (PriceTagType.points, PriceTagStyle.pill, true) => '21033:63',
      (PriceTagType.points, PriceTagStyle.plain, false) => '20288:91879',
      (PriceTagType.points, PriceTagStyle.glass, false) => '21050:101',
      (PriceTagType.rial, PriceTagStyle.pill, false) => '20288:91999',
      _ => null,
    };
  }

  static String _t(PriceTagType t) => switch (t) {
    PriceTagType.points => 'Points',
    PriceTagType.coins => 'Coins',
    PriceTagType.token => 'Token',
    PriceTagType.rial => 'Rial',
  };
  static String _s(PriceTagSize s) => switch (s) {
    PriceTagSize.small => 'Small',
    PriceTagSize.medium => 'Medium',
    PriceTagSize.large => 'Large',
  };
  static String _st(PriceTagStyle s) => switch (s) {
    PriceTagStyle.pill => 'Pill',
    PriceTagStyle.plain => 'Plain',
    PriceTagStyle.glass => 'Glass',
    PriceTagStyle.overlay => 'Pill',
  };
}
