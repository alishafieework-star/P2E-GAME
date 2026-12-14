import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../l10n/generated/app_localizations.dart';
import '../balance/balance.dart';
import '../formatting/numbers.dart';
import '../navigation/app_locations.dart';
import '../navigation/push_once.dart';
import '../profile/profile.dart';
import '../tokens/generated/settings_account_artwork.g.dart';
import '../notifications/notification_bell_scope.dart';
import '../widgets/player_avatar.dart';
import '../widgets/settings_source_artwork.dart';
import '../widgets/account_avatar.dart';
import '../profile/avatar_image.dart';
import '../widgets/player_page_frame.dart';
import '../widgets/player_header_artwork.dart';

/// The same wallet chrome on Mission and its child pages. No feature imports
/// Shop to open History; navigation stays on the public location contract.
class AuthenticatedPlayerPage extends ConsumerWidget {
  const AuthenticatedPlayerPage({
    super.key,
    required this.elementId,
    required this.child,
    this.root = false,
    this.walletVisible = true,
    this.terminal = false,
    this.onBack,
    this.notifications,
  });
  final String elementId;
  final Widget child;
  final bool root;
  final bool walletVisible;
  final bool terminal;
  final VoidCallback? onBack;
  final AppBarAction? notifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final wallet = ref.watch(balanceProvider).value;
    final profile = ref.watch(profileProvider).value;
    final name = profile?.displayName ?? '';
    final initial =
        ref.watch(profileAvatarInitialProvider) ??
        (name.isEmpty ? '' : name.characters.first);
    final points = wallet == null
        ? strings.homeValueUnknown
        : formatCount(wallet.points, languageCode: language);
    final coins = wallet == null
        ? strings.homeValueUnknown
        : formatCount(wallet.coins, languageCode: language);
    final router = GoRouter.maybeOf(context);
    void back() {
      if (onBack != null) {
        onBack!();
      } else if (router?.canPop() ?? false) {
        router!.pop();
      } else {
        router?.go(AppLocations.missions);
      }
    }

    final avatar = AppBarAvatar(
      content: root
          ? ref.watch(profileAvatarImageProvider) != null ||
                    profile?.avatar.mode != PlayerAvatarMode.character
                ? AccountAvatar(
                    initial: initial,
                    usage: AccountAvatarUsage.chrome,
                    image: ref.watch(profileAvatarImageProvider),
                  )
                : PlayerAvatar(
                    letter: name.isEmpty ? '' : name.characters.first,
                    theme: profile?.avatar.theme ?? 0,
                    character:
                        profile?.avatar.mode == PlayerAvatarMode.character
                        ? profile!.avatar.character
                        : null,
                    size: PlayerAvatarSize.compact,
                  )
          : const AssetAppIcon(AppIconId.arrowLeft, decorative: true),
    );
    final walletDisplay = AppBarWallet(
      points: points,
      unit: strings.homePointsUnit,
      coins: coins,
      pointsSemanticLabel: strings.homePointsLabel(points),
      coinsSemanticLabel: strings.homeCoinsLabel(coins),
    );
    final profileAction = AppBarAction(
      label: root ? strings.homeProfile : strings.shellBack,
      onPressed: root
          ? () => pushOnce<void>(context, AppLocations.accountMenu)
          : back,
    );
    final history = AppBarAction(
      label: strings.shopHistory,
      onPressed: () {
        if (router != null &&
            router.state.uri.path != AppLocations.shopHistory) {
          router.push(AppLocations.shopHistory);
        }
      },
    );
    final addCoins = AppBarAction(
      label: strings.homeAddCoins,
      onPressed: () => router?.push(AppLocations.shopCoins),
    );
    return PlayerPageFrame(
      elementId: elementId,
      root: root,
      terminal: terminal,
      configuration: terminal
          ? null
          : (!walletVisible
                ? BackAppBar(
                    back: AppBarAction(
                      label: strings.shellBack,
                      onPressed: back,
                    ),
                    help: AppBarAction(
                      label: strings.missionHelp,
                      onPressed: () => router?.push(
                        AppLocations.helpFor(department: 'missions'),
                      ),
                    ),
                  )
                : root && notifications != null
                ? MissionAppBar(
                    avatar: avatar,
                    wallet: walletDisplay,
                    profile: profileAction,
                    addCoins: addCoins,
                    history: history,
                    notifications: notifications!,
                    historyArtwork: const PlayerHistoryArtwork(),
                    notificationArtwork:
                        (NotificationBellScope.maybeOf(context)?.hasUnread ??
                            false)
                        ? const AccountSourceArtwork(
                            SettingsAccountArtwork.profileUnread,
                          )
                        : const AssetAppIcon(
                            AppIconId.notifications,
                            style: AppIconStyle.outline,
                          ),
                  )
                : HomeAppBar(
                    avatar: avatar,
                    leadingArtwork: root ? null : const PlayerBackArtwork(),
                    trailingArtwork: const PlayerHistoryArtwork(),
                    wallet: walletDisplay,
                    profile: profileAction,
                    help: history,
                    addCoins: addCoins,
                  )),
      child: child,
    );
  }
}
