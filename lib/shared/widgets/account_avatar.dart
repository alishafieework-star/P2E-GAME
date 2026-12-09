import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/player_profile.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

enum AccountAvatarUsage {
  identityCard,
  accountSwitcher,
  profile,
  editProfile,
  identityResult,
  chrome,
  initialSmall,
  initialMedium,
  initialLarge,
  initialHero,
  initialAccountProfile,
  initialProfile,
}

/// D-365: one account image/initial renderer. Consumers own data and identity.
class AccountAvatar extends StatelessWidget {
  const AccountAvatar({
    super.key,
    required this.initial,
    required this.usage,
    this.image,
    this.theme,
  });
  final String initial;
  final AccountAvatarUsage usage;
  final ImageProvider<Object>? image;
  final int? theme;

  @override
  Widget build(BuildContext context) {
    final persian = Directionality.of(context) == TextDirection.rtl;
    final (style, sourceExtent) = switch (usage) {
      AccountAvatarUsage.identityCard => (
        SettingsAccountInstanceText.menuAvatar(persian: persian),
        SettingsAccountInstanceMetrics.menuAvatarExtent,
      ),
      AccountAvatarUsage.accountSwitcher => (
        SettingsAccountInstanceText.switchAvatar(persian: persian),
        SettingsAccountInstanceMetrics.switchAvatarExtent,
      ),
      AccountAvatarUsage.profile || AccountAvatarUsage.editProfile => (
        SettingsProfileInstanceText.avatar(persian: persian),
        SettingsProfileInstanceMetrics.avatarExtent,
      ),
      AccountAvatarUsage.identityResult => (
        SettingsProfileInstanceText.kycResultInitial(persian: persian),
        SettingsProfileInstanceMetrics.avatarExtent,
      ),
      AccountAvatarUsage.chrome => (
        SettingsAccountInstanceText.menuAvatar(persian: persian)
            .copyWith(fontSize: HtmlJourneyTokens.avatarLetterCompact),
        HtmlJourneyTokens.avatarExtentCompact,
      ),
      AccountAvatarUsage.initialSmall => (
        SettingsAccountInstanceText.menuAvatar(persian: persian)
            .copyWith(fontSize: HtmlJourneyTokens.avatarLetterSmall),
        HtmlJourneyTokens.avatarExtentSmall,
      ),
      AccountAvatarUsage.initialMedium => (
        SettingsAccountInstanceText.menuAvatar(persian: persian)
            .copyWith(fontSize: HtmlJourneyTokens.avatarLetterMedium),
        HtmlJourneyTokens.avatarExtentMedium,
      ),
      AccountAvatarUsage.initialLarge => (
        SettingsAccountInstanceText.menuAvatar(persian: persian)
            .copyWith(fontSize: HtmlJourneyTokens.avatarLetterLarge),
        HtmlJourneyTokens.avatarExtentLarge,
      ),
      AccountAvatarUsage.initialHero => (
        SettingsAccountInstanceText.menuAvatar(persian: persian)
            .copyWith(fontSize: HtmlJourneyTokens.avatarLetterHero),
        HtmlJourneyTokens.avatarExtentHero,
      ),
      AccountAvatarUsage.initialAccountProfile => (
        SettingsAccountInstanceText.menuAvatar(persian: persian)
            .copyWith(fontSize: AccountMenuTokens.headingTitleSize),
        HtmlJourneyTokens.avatarExtentHero,
      ),
      AccountAvatarUsage.initialProfile => (
        SettingsAccountInstanceText.menuAvatar(persian: persian)
            .copyWith(fontSize: PlayerProfileMetrics.avatarLetter),
        PlayerProfileMetrics.avatar,
      ),
    };
    final extent = math.max(
      sourceExtent,
      MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!,
    );
    final themeIndex = theme;
    final paint = themeIndex == null
        ? null
        : HtmlJourneyTokens.avatarThemes[themeIndex.clamp(
            0,
            HtmlJourneyTokens.avatarThemes.length - 1,
          )];
    final fallback = Center(
      child: Text(
        initial.trim().characters.firstOrNull?.toUpperCase() ?? '',
        style: style.copyWith(
          color: paint?.onContainer ?? SettingsAccountInstanceColors.avatarInk,
        ),
      ),
    );
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: extent,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color:
                paint?.container ??
                SettingsAccountInstanceColors.avatarContainer,
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: image == null
                ? fallback
                : Image(
                    image: image!,
                    fit: BoxFit.cover,
                    gaplessPlayback: false,
                    frameBuilder: (_, child, frame, synchronous) =>
                        frame != null || synchronous ? child : fallback,
                    errorBuilder: (_, _, _) => fallback,
                  ),
          ),
        ),
      ),
    );
  }
}
