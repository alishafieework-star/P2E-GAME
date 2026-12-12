import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

/// Help Center glyphs exported from Figma Master (read-only) that have no
/// registry twin. Original paint is kept; no Fill/Outline pair is invented.
enum HelpArtworkId {
  /// Help Island FAQ tab and Quick Card, `20444:150`.
  quiz('20444:150'),

  /// Help Island Tickets tab and Quick Card, `20444:167`.
  forum('20444:167'),

  /// Search glyph, `20444:140`.
  search('20444:140');

  const HelpArtworkId(this.figmaNode);
  final String figmaNode;
  String get assetPath => 'assets/icons/system/help/$name.svg';
}

class HelpArtwork extends AppIcon {
  const HelpArtwork(this.artwork, {super.key});

  final HelpArtworkId artwork;

  @override
  String get iconId => 'help.source.${artwork.name}';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    artwork.assetPath,
    package: 'p2e_design_system',
    excludeFromSemantics: true,
  );
}
