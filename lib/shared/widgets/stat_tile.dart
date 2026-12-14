import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/stat_verify_tokens.dart';
import 'package:p2e_design_system/design_system.dart';

/// Master Stat Tile (`21058:74563`): icon plate, value and label (points,
/// coins, level, invites).
///
/// Presentational (L2): value and label arrive display-ready (D-049). The
/// tile fills the width its parent gives it (Master is 118 wide). [tone]
/// selects the instance plate/glyph roles. [artwork] replaces the registry
/// [icon] with another AppIcon source (for example an exact Figma export that
/// is not in the registry yet); it is tinted with the tone glyph role.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.elementId,
    required this.value,
    required this.label,
    this.icon = AppIconId.crown,
    this.tone = StatTileTone.source,
    this.artwork,
    this.runtimeLocator,
  }) : assert(value != '' && label != '');

  final String elementId, value, label;
  final AppIconId icon;
  final StatTileTone tone;
  final AppIcon? artwork;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final persian = AppLocaleProfile.of(context).usesArabicScript;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final family = BundledTypography.family(persian: persian);
    TextStyle text(
      double size,
      FontWeight weight,
      double line,
      double tracking,
      Color color,
    ) => BundledTypography.resolve(
      TextStyle(
        fontFamily: family,
        fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
        fontSize: size,
        fontWeight: weight,
        height: line / size,
        letterSpacing: tracking,
        color: color,
        decoration: TextDecoration.none,
      ),
    );
    final toneRoles = tone.roles;
    final plate = toneRoles == null
        ? HomeRoles.totalPlate.resolve(context)
        : roles.color(toneRoles.$1);
    final ink = toneRoles == null
        ? HomeRoles.totalArtwork.resolve(context)
        : roles.color(toneRoles.$2);
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'stat.tile',
      structureRef: 'stat.tile',
      fileKey: DesignSource.masterFileKey,
      variantId: persian ? '21058:74554' : '19866:53972',
      componentSetId: '21058:74563',
      rawSetName: 'Stat Tile',
      rawVariantName: 'Language=${persian ? 'FA' : 'EN'}',
      variants: {'tone': tone.name},
      resolved: const {},
      declared: const {},
      child: MergeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: roles.color('Surface Container/Base'),
            borderRadius: const BorderRadius.all(
              Radius.circular(StatTileTokens.radius),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              vertical: StatTileTokens.paddingVertical,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: StatTileTokens.gap,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: plate,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: StatTileTokens.plate,
                    child: Center(
                      child: SizedBox.square(
                        dimension: StatTileTokens.glyph,
                        child: IconTheme.merge(
                          data: IconThemeData(
                            color: ink,
                            size: StatTileTokens.glyph,
                          ),
                          child:
                              artwork?.forControl(AppIconStyle.fill) ??
                              AssetAppIcon(
                                icon,
                                size: StatTileTokens.glyph,
                                color: ink,
                                decorative: true,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  value,
                  key: const ValueKey('stat-value'),
                  textAlign: TextAlign.center,
                  style: text(
                    16,
                    FontWeight.w600,
                    StatTileTokens.valueLine(persian: persian),
                    StatTileTokens.valueTracking(persian: persian),
                    roles.color('On Surface/Emphasis'),
                  ),
                ),
                Text(
                  label,
                  key: const ValueKey('stat-label'),
                  textAlign: TextAlign.center,
                  style: text(
                    12,
                    FontWeight.w400,
                    StatTileTokens.labelLine(persian: persian),
                    StatTileTokens.labelTracking(persian: persian),
                    roles.color('On Surface/Variant'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
