import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

/// Magnifier supplied for the games search boxes. Not the image-search glyph.
class GamesSearchIcon extends AppIcon {
  const GamesSearchIcon({super.key, this.color});

  final Color? color;

  @override
  String get iconId => 'source.games-search';

  @override
  AppIcon withStyle(AppIconStyle style) => this;

  @override
  AppIcon forControl(AppIconStyle style) => this;

  @override
  Widget build(BuildContext context) {
    final tint =
        color ??
        const ThemedRole(
          dark: 'Alpha/White',
          light: 'On Surface/Emphasis',
        ).resolve(context);
    // The slot is the 24 Master icon box; Material's glyph is 18 inside it, so
    // Center loosens the slot's tight constraints (D-452).
    return Center(
      child: SvgPicture.asset(
        'assets/images/games/search.svg',
        width: GamesComponentMetrics.searchGlyph,
        height: GamesComponentMetrics.searchGlyph,
        fit: BoxFit.contain,
        colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
        excludeFromSemantics: true,
      ),
    );
  }
}
