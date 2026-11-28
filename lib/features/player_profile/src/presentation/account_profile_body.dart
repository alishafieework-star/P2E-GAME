import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/balance/balance.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/profile/profile.dart';
import '../../../../shared/widgets/player_avatar.dart';
import '../domain/account_destination_models.dart';
import '../domain/account_menu_data.dart';
import 'account_destinations.dart';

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
  });

  final AccountMenuData data;
  final Profile? profile;
  final Balance? balance;
  final ValueChanged<AccountDestination> open;
  final ValueChanged<String> onGame;
  final RecentProfileGameBuilder? buildGame;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
    final earned = data['achievementCount'] as int?;
    final target = data['achievementTotal'] as int?;
    final installed = data.containsKey('installed')
        ? data.library('installed').length
        : null;
    final inviteReward = data['inviteRewardCoins'] as int?;
    final sections = <String, Widget>{
      'identity': Column(
        spacing: _Tokens.sectionGap,
        children: [
          PlayerAvatar(
            letter: identity,
            theme: profile?.avatar.theme ?? data['avatarTheme'] as int? ?? 0,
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
      'stats': _surface(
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
      'recent': Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _Tokens.sectionGap,
        children: [
          Text(s.accountFlowRecentlyPlayed, style: theme.textTheme.titleMedium),
          if (recent.isEmpty) Text(s.accountFlowEmpty),
          if (recent.isNotEmpty && buildGame != null)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _Tokens.sectionGap,
                children: [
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
                        when title.isNotEmpty && creator.isNotEmpty)
                      buildGame!((
                        id: id,
                        image: artwork.startsWith('assets/')
                            ? AssetImage(artwork)
                            : NetworkImage(artwork),
                        title: title,
                        creator: creator,
                        rating: formatRating(
                          rating.toDouble(),
                          languageCode: language,
                        ),
                        ratingLabel: s.homeRating(
                          formatRating(
                            rating.toDouble(),
                            languageCode: language,
                          ),
                        ),
                        reward: formatGain(reward, languageCode: language),
                        rewardUnit: s.homePointsUnit,
                        open: () => onGame(id),
                      )),
                ],
              ),
            ),
        ],
      ),
      'achievements': _surface(
        roles.surfaceContainerBase,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _Tokens.sectionGap,
          children: [
            Text(s.accountFlowAchievements, style: theme.textTheme.titleMedium),
            _action(
              context,
              earned != null && target != null && target > 0
                  ? s.accountFlowAchievementCount(count(earned), count(target))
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
      'account': _surface(
        roles.surfaceContainerBase,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _Tokens.sectionGap,
          children: [
            Text(s.accountDetailAccount, style: theme.textTheme.titleMedium),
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
      spacing: _Tokens.detailGap,
      children: [
        for (final name in order.toSet())
          if (sections[name] case final Widget section) section,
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
