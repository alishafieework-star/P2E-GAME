import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/tokens/price_tag_tokens.dart';
import 'package:p2e_design_system/design_system.dart';

export 'package:mygame_p2e/shared/tokens/price_tag_tokens.dart'
    show PriceTagIconSize, PriceTagIconType;

/// Master "Price Tag / Icon" (`20078:314`, D-407): the currency and reward
/// icon chip. A Container plate holds a Fill glyph in its On Container role.
///
/// It is artwork (D-023): the consuming control owns identity and semantics.
/// Points and Coins use the registry `crown` and `poker_chip` Fill glyphs;
/// Token, Level and Rial use the original Master exports in
/// `assets/images/price_tag/`, tinted because they are monochrome.
class PriceTagIcon extends AppIcon {
  const PriceTagIcon(
    this.type, {
    super.key,
    this.size = PriceTagIconSize.small,
  });

  final PriceTagIconType type;
  final PriceTagIconSize size;

  /// The Master symbol this instance renders.
  String get sourceNodeId => PriceTagIconTokens.nodeId(type, size);

  @override
  String get iconId => 'price-tag.icon.${type.name}';

  @override
  AppIcon withStyle(AppIconStyle style) => this;

  @override
  AppIcon forControl(AppIconStyle style) => this;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final ink = roles.color(PriceTagIconTokens.glyphRole(type));
    final glyph = PriceTagIconTokens.glyph(size);
    final art = switch (type) {
      PriceTagIconType.points => AssetAppIcon(
        AppIconId.crown,
        style: AppIconStyle.fill,
        size: glyph,
        color: ink,
      ),
      PriceTagIconType.coins => AssetAppIcon(
        AppIconId.pokerChip,
        style: AppIconStyle.fill,
        size: glyph,
        color: ink,
      ),
      PriceTagIconType.token ||
      PriceTagIconType.level ||
      PriceTagIconType.rial => SvgPicture.asset(
        'assets/images/price_tag/${type.name}.svg',
        width: glyph,
        height: glyph,
        colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
        excludeFromSemantics: true,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.color(PriceTagIconTokens.plateRole(type)),
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: PriceTagIconTokens.plate(size),
        child: Center(child: art),
      ),
    );
  }
}
