import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/navigation/push_once.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/preferences/home_balance_visibility.dart';
import 'package:mygame_p2e/shared/widgets/player_avatar.dart';
import 'package:p2e_design_system/design_system.dart';

/// Home App Bar content over the hero. The avatar opens Account (D-202).
class HomeAppBarContent extends ConsumerWidget {
  const HomeAppBarContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final balance = ref.watch(balanceProvider).value;
    final showBalance = ref.watch(homeBalanceVisibleProvider).value == true;
    final profile = ref.watch(profileProvider).value;
    final name = profile?.displayName.trim() ?? '';
    final avatar = profile?.avatar;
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
          text: name.isEmpty ? unknown : name.characters.first.toUpperCase(),
          content: avatar?.mode == PlayerAvatarMode.character
              ? PlayerAvatar(
                  letter: name.isEmpty
                      ? 'A'
                      : name.characters.first.toUpperCase(),
                  theme: avatar!.theme,
                  character: avatar.character,
                  size: PlayerAvatarSize.compact,
                )
              : null,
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
        profile: AppBarAction(
          label: strings.homeProfile,
          onPressed: () => pushOnce<void>(context, AppLocations.accountMenu),
        ),
        help: AppBarAction(
          label: strings.homeHelp,
          onPressed: _pressWithoutRoute,
        ),
        addCoins: AppBarAction(
          label: strings.homeAddCoins,
          onPressed: _pressWithoutRoute,
        ),
      ),
    );
  }
}

/// D-133: the control is pressable before a destination exists.
void _pressWithoutRoute() {}
