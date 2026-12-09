import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

enum _ProfileArtworkPaint { base, muted }

/// Fixed source-instance artwork, following the existing SourceShopIcon pattern.
/// It does not pretend to introduce master Fill/Outline variants. The consuming
/// control owns interaction identity; generated metadata owns source identity.
class AccountSourceArtwork extends AppIcon {
  const AccountSourceArtwork(this.artwork, {super.key}) : _profilePaint = null;

  /// The same Figma Outline glyph in Profile uses On Surface/Base paint.
  const AccountSourceArtwork.profileWallet({super.key})
    : artwork = SettingsAccountArtwork.wallet,
      _profilePaint = _ProfileArtworkPaint.base;

  const AccountSourceArtwork.profileAchievementLock({super.key})
    : artwork = SettingsAccountArtwork.profileAchievementLock,
      _profilePaint = _ProfileArtworkPaint.muted;

  final SettingsAccountArtwork artwork;
  final _ProfileArtworkPaint? _profilePaint;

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
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final paint = switch (_profilePaint) {
      _ProfileArtworkPaint.base => roles.onSurfaceBase,
      _ProfileArtworkPaint.muted => roles.onSurfaceMuted,
      null => null,
    };
    // D-283/D-321: exact source PNG exports preserve filtered markers/KYC card.
    // Original SVG bytes, source identity, geometry and paint remain canonical.
    if (artwork.rasterAssetPath case final asset?) {
      assert(paint == null, 'Source-filtered markers retain original paint.');
      return Image.asset(
        asset,
        package: 'p2e_design_system',
        width: artwork.width,
        height: artwork.height,
        matchTextDirection: artwork.mirrorInRtl,
        excludeFromSemantics: true,
      );
    }
    return SvgPicture.asset(
      artwork.assetPath,
      package: 'p2e_design_system',
      width: artwork.width,
      height: artwork.height,
      colorFilter: paint == null
          ? null
          : ColorFilter.mode(paint, BlendMode.srcIn),
      fit: artwork == SettingsAccountArtwork.modalHandle
          ? BoxFit.none
          : BoxFit.contain,
      matchTextDirection: artwork.mirrorInRtl,
      excludeFromSemantics: true,
    );
  }
}
