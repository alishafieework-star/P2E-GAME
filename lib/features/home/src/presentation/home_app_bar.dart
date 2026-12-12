import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/navigation/push_once.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/profile/avatar_image.dart';
import 'package:mygame_p2e/shared/preferences/home_balance_visibility.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/notifications/notification_bell_scope.dart';
import 'package:mygame_p2e/shared/widgets/player_avatar.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:mygame_p2e/shared/widgets/account_avatar.dart';
import 'package:p2e_design_system/design_system.dart';

/// Home App Bar content over the hero. The avatar opens Account (D-202).
class HomeAppBarContent extends ConsumerWidget {
  const HomeAppBarContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final bell = NotificationBellScope.maybeOf(context);
    final balance = ref.watch(balanceProvider).value;
    final showBalance = ref.watch(homeBalanceVisibleProvider).value == true;
    final profile = ref.watch(profileProvider).value;
    final name = profile?.displayName.trim() ?? '';
    final avatar = profile?.avatar;
    final photo = ref.watch(profileAvatarImageProvider);
    final initial =
        ref.watch(profileAvatarInitialProvider) ??
        (name.isEmpty ? '' : name.characters.first);
    final unknown = strings.homeValueUnknown;
    final points = !showBalance
        ? strings.homeBalanceMasked
        : balance == null
        ? unknown
        : formatCount(balance.points, languageCode: language);
    final coins = !showBalance
        ? strings.homeBalanceMasked
        : balance == null
        ? unknown
        : formatCount(balance.coins, languageCode: language);
    return AppBarContent(
      elementId: 'home.app-bar',
      configuration: HomeAppBar(
        avatar: AppBarAvatar(
          text: initial.isEmpty ? unknown : initial.toUpperCase(),
          content: photo != null
              ? AccountAvatar(
                  initial: initial,
                  usage: AccountAvatarUsage.chrome,
                  image: photo,
                )
              : avatar?.mode == PlayerAvatarMode.character
              ? PlayerAvatar(
                  letter: name.isEmpty
                      ? 'A'
                      : name.characters.first.toUpperCase(),
                  theme: avatar!.theme,
                  character: avatar.character,
                  size: PlayerAvatarSize.compact,
                )
              : AccountAvatar(
                  initial: initial,
                  usage: AccountAvatarUsage.chrome,
                ),
        ),
        wallet: AppBarWallet(
          points: points,
          unit: strings.homePointsUnit,
          coins: coins,
          pointsSemanticLabel: showBalance
              ? strings.homePointsLabel(points)
              : strings.homeBalanceHidden,
          coinsSemanticLabel: showBalance
              ? strings.homeCoinsLabel(coins)
              : strings.homeBalanceHidden,
        ),
        coinArtwork: const _HeaderCoinArtwork(),
        trailingArtwork: (bell?.hasUnread ?? false)
            ? const AccountSourceArtwork(SettingsAccountArtwork.profileUnread)
            : const AssetAppIcon(
                AppIconId.notifications,
                style: AppIconStyle.outline,
              ),
        profile: AppBarAction(
          label: strings.homeProfile,
          onPressed: () => pushOnce<void>(context, AppLocations.accountMenu),
        ),
        help: AppBarAction(
          label: strings.accountDetailNotifications,
          // D-457 supersedes D-240: the bell opens the inbox.
          onPressed: bell?.onOpen == null ? null : () => bell!.onOpen!(context),
        ),
        addCoins: AppBarAction(
          label: strings.homeAddCoins,
          onPressed: _pressWithoutRoute,
        ),
      ),
    );
  }
}

/// D-240: the bell stays pressable and has no destination yet.
void _pressWithoutRoute() {}

/// Frame `23168:184705` coin. The registry glyph is still the older chip.
class _HeaderCoinArtwork extends AppIcon {
  const _HeaderCoinArtwork();

  @override
  String get iconId => 'source.home-header-coin';

  @override
  AppIcon withStyle(AppIconStyle style) => this;

  @override
  AppIcon forControl(AppIconStyle style) => this;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/home/header_coin.svg',
    excludeFromSemantics: true,
  );
}
