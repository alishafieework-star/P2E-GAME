import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'account_avatar.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/player_profile.g.dart';

/// Shared player picture. Sizes follow the HTML avatar scale (D-140).
enum PlayerAvatarSize {
  compact(
    HtmlJourneyTokens.avatarExtentCompact,
    HtmlJourneyTokens.avatarLetterCompact,
  ),
  small(
    HtmlJourneyTokens.avatarExtentSmall,
    HtmlJourneyTokens.avatarLetterSmall,
  ),
  medium(
    HtmlJourneyTokens.avatarExtentMedium,
    HtmlJourneyTokens.avatarLetterMedium,
  ),
  large(
    HtmlJourneyTokens.avatarExtentLarge,
    HtmlJourneyTokens.avatarLetterLarge,
  ),
  hero(HtmlJourneyTokens.avatarExtentHero, HtmlJourneyTokens.avatarLetterHero),
  accountProfile(
    HtmlJourneyTokens.avatarExtentHero,
    AccountMenuTokens.headingTitleSize,
  ),
  profile(PlayerProfileMetrics.avatar, PlayerProfileMetrics.avatarLetter);

  const PlayerAvatarSize(this.extent, this.letterSize);
  final double extent;
  final double letterSize;
}

const playerAvatarNames = [
  'bolt',
  'mossy',
  'byte',
  'ember',
  'boo',
  'pip',
  'rook',
  'fizz',
  'grim',
  'nova',
  'chomp',
  'glitch',
];

class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    required this.letter,
    required this.theme,
    this.character,
    this.size = PlayerAvatarSize.medium,
  });

  final String letter;
  final int theme;

  /// Null shows the letter. Otherwise an index into [playerAvatarNames].
  final int? character;
  final PlayerAvatarSize size;

  @override
  Widget build(BuildContext context) {
    final index = character;
    if (index == null) {
      return AccountAvatar(
        initial: letter.trim().isEmpty ? 'A' : letter,
        theme: theme,
        usage: switch (size) {
          PlayerAvatarSize.compact => AccountAvatarUsage.chrome,
          PlayerAvatarSize.small => AccountAvatarUsage.initialSmall,
          PlayerAvatarSize.medium => AccountAvatarUsage.initialMedium,
          PlayerAvatarSize.large => AccountAvatarUsage.initialLarge,
          PlayerAvatarSize.hero => AccountAvatarUsage.initialHero,
          PlayerAvatarSize.accountProfile =>
            AccountAvatarUsage.initialAccountProfile,
          PlayerAvatarSize.profile => AccountAvatarUsage.initialProfile,
        },
      );
    }
    final themes = HtmlJourneyTokens.avatarThemes;
    final paint = themes[theme.clamp(0, themes.length - 1)];
    return SizedBox.square(
      dimension: size.extent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: paint.container,
          shape: BoxShape.circle,
        ),
        child: ClipOval(
          child: SvgPicture.asset(
            'assets/images/avatars/${playerAvatarNames[index.clamp(0, playerAvatarNames.length - 1)]}.svg',
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
