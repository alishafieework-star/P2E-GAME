import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

/// Fixed source-instance artwork, following the existing SourceShopIcon pattern.
/// It does not pretend to introduce master Fill/Outline variants. The consuming
/// control owns interaction identity; generated metadata owns source identity.
class AccountSourceArtwork extends AppIcon {
  const AccountSourceArtwork(this.artwork, {super.key});
  final SettingsAccountArtwork artwork;

  @override
  String get iconId => 'account.source.${artwork.name}';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;

  @override
  Widget build(BuildContext context) {
    assert(
      Theme.of(context).brightness == Brightness.dark,
      'New Settings Light awaits its source design (D-231).',
    );
    return SvgPicture.asset(
      artwork.assetPath,
      package: 'p2e_design_system',
      width: artwork.width,
      height: artwork.height,
      fit: artwork == SettingsAccountArtwork.modalHandle
          ? BoxFit.none
          : BoxFit.contain,
      matchTextDirection: artwork.mirrorInRtl,
      excludeFromSemantics: true,
    );
  }
}
