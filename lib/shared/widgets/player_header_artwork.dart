import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

/// Original source artwork already exported from the shared wallet header.
class PlayerHistoryArtwork extends AppIcon {
  const PlayerHistoryArtwork({super.key});
  @override
  String get iconId => 'source.history';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/shop/figma/history.svg',
    excludeFromSemantics: true,
  );
}

class PlayerBackArtwork extends AppIcon {
  const PlayerBackArtwork({super.key});
  @override
  String get iconId => 'source.back';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) => Transform.flip(
    flipX: Directionality.of(context) == TextDirection.rtl,
    child: SvgPicture.asset(
      'assets/images/shop/figma/back.svg',
      excludeFromSemantics: true,
    ),
  );
}
