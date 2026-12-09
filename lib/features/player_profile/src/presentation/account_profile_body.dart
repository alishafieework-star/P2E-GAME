import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/balance/balance.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/formatting/initials.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/profile/profile.dart';
import '../../../../shared/widgets/player_avatar.dart';
import '../domain/account_destination_models.dart';
import '../domain/account_menu_data.dart';
import '../domain/account_profile_summary_data.dart';
import 'account_destinations.dart';
import 'account_profile_play_stats_body.dart';
import 'widgets/account_menu_avatar.dart';
import 'widgets/profile_identity_block.dart';
import 'widgets/profile_recent_games.dart';
import 'widgets/profile_stats_card.dart';
import 'widgets/profile_summary_group.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _Tokens = AccountMenuTokens;

class AccountProfileBody extends StatelessWidget {
  const AccountProfileBody({
    super.key,
    required this.data,
    required this.profile,
    required this.balance,
    required this.open,
    required this.onGame,
    required this.buildGame,
    required this.summary,
    this.avatarImage,
  });

  final AccountMenuData data;
  final Profile? profile;
  final Balance? balance;
  final ValueChanged<AccountDestination> open;
  final ValueChanged<String> onGame;
  final RecentProfileGameBuilder? buildGame;
  final AccountProfileSummaryData? summary;
  final ImageProvider<Object>? avatarImage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sourceDark = theme.brightness == Brightness.dark;
    final roles = SkinTheme.of(context).valuesFor(theme.brightness);
    final s = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final identity = (profile?.username.isNotEmpty ?? false)
        ? profile!.username
        : data['username'] as String? ??
              profile?.displayName ??
              s.homeValueUnknown;
    String count(int? value) => value == null
        ? s.homeValueUnknown
        : formatCount(value, languageCode: language);
    final member = DateTime.tryParse(data['memberSince'] as String? ?? '');
    final recent =
        (data['recentlyPlayed'] as List?)?.whereType<Map<String, Object?>>() ??
        const <Map<String, Object?>>[];
    final builder = buildGame;
    final recentCards = <Widget>[
      if (builder != null)
        for (final game in recent)
          if ((
                game['id'],
                game['title'],
                game['artwork'],
                game['creator'],
                game['rating'],
                game['rewardPoints'],
              )
              case (
                final String id,
                final String title,
                final String artwork,
                final String creator,
                final num rating,
                final int reward,
              )
              when id.isNotEmpty &&
                  title.isNotEmpty &&
                  creator.isNotEmpty &&
                  rating.isFinite)
            builder((
              id: id,
              image: artwork.startsWith('assets/')
                  ? AssetImage(artwork)
                  : NetworkImage(artwork),
              title: title,
              creator: creator,
              rating: formatRating(rating.toDouble(), languageCode: language),
              ratingLabel: s.homeRating(
                formatRating(rating.toDouble(), languageCode: language),
              ),
              reward: formatGain(reward, languageCode: language),
              rewardUnit: s.homePointsUnit,
              rewardOverlay: sourceDark
                  ? ProfileRecentReward(
                      amount: formatGain(reward, languageCode: language),
                      unit: s.homePointsUnit,
                    )
                  : null,
              open: () => onGame(id),
            )),
    ];
    final earned = data['achievementCount'] as int?;
    final target = data['achievementTotal'] as int?;
    final installed = data.containsKey('installed')
        ? data.library('installed').length
        : null;
    final inviteReward = data['inviteRewardCoins'] as int?;
    String display(String value) =>
        localizedDigits(value, languageCode: language);
    final summaryData = summary;
    final achievementRows = <String, ProfileSummaryEntry>{
      'earned': (
        kind: ProfileSummaryKind.earned,
        label: earned != null && target != null
            ? s.accountFlowAchievementCount(count(earned), count(target))
            : s.accountFlowAchievements,
        detail: summaryData?.progress == null
            ? null
            : display(
                NumberFormat.percentPattern(s.localeName)
                    .format(summaryData!.progress),
              ),
        icon: const AssetAppIcon(AppIconId.trophy),
        onPressed: () => open(AccountDestination.achievements),
      ),
      'next': (
        kind: ProfileSummaryKind.next,
        label: summaryData?.next == null
            ? s.homeValueUnknown
            : s.accountProfileNextV2(display(summaryData!.next!)),
        detail: null,
        icon: const AssetAppIcon(AppIconId.workspacePremium_1),
        onPressed: () => open(AccountDestination.achievements),
      ),
    };
    final minor = data['walletMinor'];
    final currency = data['walletCurrency'];
    final walletSummary = minor is int && currency is String
        ? s.accountProfileWalletV2(
            display(
              NumberFormat.currency(
                locale: s.localeName,
                name: currency,
                symbol: '',
              ).format(minor / 100).trim(),
            ),
            currency,
          )
        : null;
    final accountRows = <String, ProfileSummaryEntry>{
      'games': (
        kind: ProfileSummaryKind.games,
        label: s.accountMenuGames,
        detail: summaryData?.installed == null
            ? null
            : s.accountFlowInstalledSummary(count(summaryData!.installed)),
        icon: const AssetAppIcon(AppIconId.download),
        onPressed: () => open(AccountDestination.games),
      ),
      'wallet': (
        kind: ProfileSummaryKind.wallet,
        label: s.accountMenuWallet,
        detail: walletSummary,
        icon: const AccountSourceArtwork.profileWallet(),
        onPressed: () => open(AccountDestination.wallet),
      ),
      'privacy': (
        kind: ProfileSummaryKind.privacy,
        label: s.accountProfilePrivacyV2,
        detail: s.accountProfilePrivacyDetailV2,
        icon: const AccountSourceArtwork(SettingsAccountArtwork.profilePrivacy),
        onPressed: () => open(AccountDestination.privacy),
      ),
      'settings': (
        kind: ProfileSummaryKind.settings,
        label: s.accountMenuSettings,
        detail: null,
        icon: const AssetAppIcon(AppIconId.menu),
        onPressed: () => open(AccountDestination.settings),
      ),
    };
    final sections = <String, Widget>{
      'identity': sourceDark
          ? ProfileIdentityBlock(
              elementId: 'profile.identity',
              avatar:
                  avatarImage == null &&
                      profile?.avatar.mode == PlayerAvatarMode.character
                  ? PlayerAvatar(
                      letter: identity,
                      theme: profile!.avatar.theme,
                      character: profile!.avatar.character,
                      size: PlayerAvatarSize.accountProfile,
                    )
                  : AccountMenuAvatar(
                      elementId: 'profile.avatar',
                      initial: identity == s.homeValueUnknown
                          ? ''
                          : profileInitial(identity),
                      usage: AccountMenuAvatarUsage.profile,
                      image: avatarImage,
                    ),
              username: '@$identity',
              memberSince: member == null
                  ? null
                  : s.accountFlowMemberSince(
                      localizedDigits(
                        DateFormat.yMMM(s.localeName).format(member),
                        languageCode: language,
                      ),
                    ),
            )
          : Column(
              spacing: _Tokens.sectionGap,
              children: [
                PlayerAvatar(
                  letter: identity,
                  theme:
                      profile?.avatar.theme ?? data['avatarTheme'] as int? ?? 0,
                  character: profile?.avatar.mode == PlayerAvatarMode.character
                      ? profile?.avatar.character
                      : null,
                  size: PlayerAvatarSize.accountProfile,
                ),
                Text(
                  '@$identity',
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.headlineSmall,
                ),
                if (member != null)
                  Text(
                    s.accountFlowMemberSince(
                      localizedDigits(
                        DateFormat.yMMM(s.localeName).format(member),
                        languageCode: language,
                      ),
                    ),
                  ),
                AppButton(
                  elementId: 'profile.edit',
                  label: s.accountFlowEditProfile,
                  family: AppButtonFamily.fill,
                  type: AppButtonType.tonal,
                  onPressed: () => open(AccountDestination.edit),
                ),
              ],
            ),
      'stats': sourceDark
          ? ProfileStatsCard(
              elementId: 'profile.stats',
              level: (
                label: s.accountMenuLevel,
                value: count(data['level'] as int?),
              ),
              points: (
                label: s.accountMenuPoints,
                value: count(balance?.points),
              ),
              coins: (label: s.accountMenuCoins, value: count(balance?.coins)),
            )
          : _surface(
              roles.surfaceContainerBase,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _Tokens.sectionGap,
                children: [
                  for (final (index, (label, value)) in [
                    (s.accountMenuLevel, count(data['level'] as int?)),
                    (s.accountMenuPoints, count(balance?.points)),
                    (s.accountMenuCoins, count(balance?.coins)),
                  ].indexed)
                    Expanded(
                      child: Container(
                        decoration: index == 0
                            ? null
                            : BoxDecoration(
                                border: BorderDirectional(
                                  start: BorderSide(
                                    color: roles.color('Outline/Variant'),
                                    width: _Tokens.divider,
                                  ),
                                ),
                              ),
                        child: Column(
                          spacing: _Tokens.statGap,
                          children: [
                            Text(
                              value,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(label, textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
      if (sourceDark)
        'edit': AppButton(
          elementId: 'profile.edit',
          label: s.accountProfileEditV2,
          family: AppButtonFamily.fill,
          type: AppButtonType.tonal,
          backgroundColor: roles.surfaceContainerHigh,
          onPressed: () => open(AccountDestination.edit),
        ),
      'recent': sourceDark
          ? ProfileRecentGames(
              title: s.accountFlowRecentlyPlayed,
              emptyLabel: s.accountFlowEmpty,
              cards: recentCards,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _Tokens.sectionGap,
              children: [
                Text(
                  s.accountFlowRecentlyPlayed,
                  style: theme.textTheme.titleMedium,
                ),
                if (recentCards.isEmpty) Text(s.accountFlowEmpty),
                if (recentCards.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: _Tokens.sectionGap,
                      children: recentCards,
                    ),
                  ),
              ],
            ),
      if (sourceDark && summaryData?.playStats != null)
        'playStats': AccountProfilePlayStatsBody(
          stats: summaryData!.playStats!,
        ),
      'achievements': sourceDark
          ? ProfileSummaryGroup(
              elementId: 'profile.achievements',
              heading: s.accountFlowAchievements,
              emptyLabel: s.accountFlowEmpty,
              achievements: true,
              rows: [
                for (final key in summaryData!.achievementRows)
                  achievementRows[key]!,
              ],
            )
          : _surface(
              roles.surfaceContainerBase,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _Tokens.sectionGap,
                children: [
                  Text(
                    s.accountFlowAchievements,
                    style: theme.textTheme.titleMedium,
                  ),
                  _action(
                    context,
                    earned != null && target != null && target > 0
                        ? s.accountFlowAchievementCount(
                            count(earned),
                            count(target),
                          )
                        : s.accountFlowAchievements,
                    AppIconId.trophy,
                    () => open(AccountDestination.achievements),
                    key: const ValueKey('profile.achievements.open'),
                  ),
                  if (data['nextAchievement'] case final String next)
                    _action(
                      context,
                      next,
                      AppIconId.workspacePremium_1,
                      () => open(AccountDestination.achievements),
                    ),
                ],
              ),
            ),
      'account': sourceDark
          ? ProfileSummaryGroup(
              elementId: 'profile.account',
              heading: s.accountDetailAccount,
              emptyLabel: s.accountFlowEmpty,
              achievements: false,
              rows: [
                for (final key in summaryData!.accountRows) accountRows[key]!,
              ],
            )
          : _surface(
              roles.surfaceContainerBase,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _Tokens.sectionGap,
                children: [
                  Text(
                    s.accountDetailAccount,
                    style: theme.textTheme.titleMedium,
                  ),
                  for (final (page, label, caption, icon) in [
                    (
                      AccountDestination.games,
                      s.accountMenuGames,
                      installed == null
                          ? null
                          : s.accountFlowInstalledSummary(count(installed)),
                      AppIconId.download,
                    ),
                    (
                      AccountDestination.wallet,
                      s.accountMenuWallet,
                      data['walletMinor'] == null
                          ? null
                          : accountWalletLabel(context, data),
                      AppIconId.idCard,
                    ),
                    (
                      AccountDestination.invite,
                      s.accountMenuInvite,
                      inviteReward == null
                          ? null
                          : s.accountFlowInviteSummary(count(inviteReward)),
                      AppIconId.share,
                    ),
                    (
                      AccountDestination.settings,
                      s.accountMenuSettings,
                      null,
                      AppIconId.menu,
                    ),
                  ])
                    _action(
                      context,
                      caption == null ? label : '$label · $caption',
                      icon,
                      () => open(page),
                    ),
                ],
              ),
            ),
    };
    final order =
        (data['profileSections'] as List?)?.whereType<String>() ??
        sections.keys.where((key) => key == 'identity' || key == 'account');
    return Column(
      key: const PageStorageKey('profile.figma'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: sourceDark ? 0 : _Tokens.detailGap,
      children: [
        for (final name in order.toSet())
          if (sections[name] case final Widget section)
            if (sourceDark && name != 'identity' && name != 'recent')
              Padding(
                padding: const EdgeInsetsDirectional.all(
                  SettingsProfileInstanceMetrics.sectionPadding,
                ),
                child: section,
              )
            else
              section,
      ],
    );
  }

  Widget _surface(Color color, Widget child) => Container(
    padding: const EdgeInsetsDirectional.all(_Tokens.sectionGap),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadiusDirectional.circular(_Tokens.detailPanelRadius),
    ),
    child: child,
  );

  Widget _action(
    BuildContext context,
    String label,
    AppIconId icon,
    VoidCallback onTap, {
    Key? key,
  }) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return PressAction(
      key: key,
      onPressed: onTap,
      style: const ButtonStyle(),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(_Tokens.sectionGap),
        child: Row(
          spacing: _Tokens.rowGap,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: roles.color('Countainer/Purple'),
                borderRadius: BorderRadiusDirectional.circular(
                  _Tokens.badgeRadius,
                ),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(_Tokens.topInset),
                child: AssetAppIcon(
                  icon,
                  color: roles.color('Primary/Purple'),
                  size: _Tokens.detailGlyph,
                  decorative: true,
                ),
              ),
            ),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.titleSmall),
            ),
            const AssetAppIcon(
              AppIconId.chevronRight,
              size: _Tokens.detailGlyph,
              decorative: true,
            ),
          ],
        ),
      ),
    );
  }
}
