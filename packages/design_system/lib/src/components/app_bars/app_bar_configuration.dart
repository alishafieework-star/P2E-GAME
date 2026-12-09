import 'package:flutter/widgets.dart';

import '../../tokens/app_bar_spec.dart';
import '../../icons/app_icon.dart';

/// Consumer-localized action metadata; null callback is honestly unavailable.
@immutable
class AppBarAction {
  const AppBarAction({required this.label, required this.onPressed})
    : assert(label != '');
  final String label;
  final VoidCallback? onPressed;
}

/// Caller supplies localized initials (1–2 graphemes), not a full name.
/// Text/custom content is clipped to the circular avatar at every chrome scale.
@immutable
class AppBarAvatar {
  const AppBarAvatar({this.text = '', this.content})
    : assert(content != null || text != '');
  final String text;
  final Widget? content;
}

@immutable
class CompactAppBarWallet {
  const CompactAppBarWallet({
    required this.points,
    required this.coins,
    this.showUnit = true,
  });
  final String points, coins;
  final bool showUnit;
}

/// Caller-localized wallet strings; the bar never invents number formatting.
/// D-044: all chrome text caps at 1.3. Six-digit values plus units exceed a
/// 402 viewport (489 en / 474 fa); provide [compact] for simultaneous visibility.
/// Otherwise the existing horizontal canvas scrolls, without extra shrinking or
/// silent ellipsis. Semantic labels must always include the full value + unit,
/// even when the visual [compact] strings abbreviate them, like Badge counts.
@immutable
class AppBarWallet {
  const AppBarWallet({
    required this.points,
    required this.unit,
    required this.coins,
    required this.pointsSemanticLabel,
    required this.coinsSemanticLabel,
    this.compact,
  });
  final String points, unit, coins, pointsSemanticLabel, coinsSemanticLabel;
  final CompactAppBarWallet? compact;
}

sealed class AppBarConfiguration {
  const AppBarConfiguration();
  AppBarCategory get category;
  Map<String, AppBarAction> get actions;
}

sealed class WalletAppBarConfiguration extends AppBarConfiguration {
  const WalletAppBarConfiguration();

  AppBarAvatar get avatar;
  AppBarWallet get wallet;
  AppBarAction get profile;
  AppBarAction get addCoins;
}

class HomeAppBar extends WalletAppBarConfiguration {
  const HomeAppBar({
    required this.avatar,
    required this.wallet,
    required this.profile,
    required this.help,
    required this.addCoins,
    this.leadingArtwork,
    this.trailingArtwork,
    this.coinArtwork,
  });
  @override
  final AppBarAvatar avatar;
  @override
  final AppBarWallet wallet;
  @override
  final AppBarAction profile, addCoins;
  final AppBarAction help;

  /// Detached Figma instances may replace source artwork in the existing slots.
  final AppIcon? leadingArtwork, trailingArtwork, coinArtwork;
  @override
  AppBarCategory get category => AppBarCategory.home;
  @override
  Map<String, AppBarAction> get actions => {
    'profile': profile,
    'addCoins': addCoins,
    'help': help,
  };
}

class GamesAppBar extends WalletAppBarConfiguration {
  const GamesAppBar({
    required this.avatar,
    required this.wallet,
    required this.profile,
    required this.addCoins,
    required this.bookmark,
    required this.search,
    required this.searchArtwork,
    this.bookmarkCount,
  });

  @override
  final AppBarAvatar avatar;
  @override
  final AppBarWallet wallet;
  @override
  final AppBarAction profile, addCoins;
  final AppBarAction bookmark, search;
  final AppIcon? searchArtwork;
  final String? bookmarkCount;

  @override
  AppBarCategory get category => AppBarCategory.games;

  @override
  Map<String, AppBarAction> get actions => {
    'profile': profile,
    'addCoins': addCoins,
    'bookmark': bookmark,
    'search': search,
  };
}

/// Detached Page=Store composition used by Mission (23115:58752).
/// Artwork and actions belong to the consumer; this widget requests no permission.
class MissionAppBar extends WalletAppBarConfiguration {
  const MissionAppBar({
    required this.avatar,
    required this.wallet,
    required this.profile,
    required this.addCoins,
    required this.history,
    required this.notifications,
    required this.historyArtwork,
    required this.notificationArtwork,
  });

  @override
  final AppBarAvatar avatar;
  @override
  final AppBarWallet wallet;
  @override
  final AppBarAction profile, addCoins;
  final AppBarAction history, notifications;
  final AppIcon historyArtwork, notificationArtwork;

  @override
  AppBarCategory get category => AppBarCategory.mission;
  @override
  Map<String, AppBarAction> get actions => {
    'profile': profile,
    'addCoins': addCoins,
    'history': history,
    'notifications': notifications,
  };
}

class DownloadableGameAppBar extends AppBarConfiguration {
  const DownloadableGameAppBar({
    required this.avatar,
    required this.back,
    required this.downloads,
    required this.bookmark,
    required this.profile,
    this.showNotification = false,
    this.notificationLabel,
  }) : assert(
         !showNotification ||
             (notificationLabel != null && notificationLabel != ''),
       );
  final AppBarAvatar avatar;
  final AppBarAction back, downloads, bookmark, profile;
  final bool showNotification;
  final String? notificationLabel;
  @override
  AppBarCategory get category => AppBarCategory.downloadableGame;
  @override
  Map<String, AppBarAction> get actions => {
    'back': back,
    'downloads': downloads,
    'bookmark': bookmark,
    'profile': profile,
  };
}

/// Trailing slot of Master Page=Back (18618:13169). Master shows
/// "Trailing Icon · Notifications"; [help] is the earlier source swap and
/// [none] hides the slot (D-409).
enum BackAppBarTrailing { help, notifications, none }

class BackAppBar extends AppBarConfiguration {
  const BackAppBar({
    required this.back,
    required AppBarAction this.help,
    this.trailingArtwork,
  }) : trailing = BackAppBarTrailing.help;

  /// Master trailing slot. [artwork] carries the unread state, e.g. the
  /// 48px source export with its dot, or the 24px Outline bell.
  const BackAppBar.notifications({
    required this.back,
    required AppBarAction notifications,
    required AppIcon artwork,
  }) : help = notifications,
       trailingArtwork = artwork,
       trailing = BackAppBarTrailing.notifications;

  const BackAppBar.backOnly({required this.back})
    : help = null,
      trailingArtwork = null,
      trailing = BackAppBarTrailing.none;

  final AppBarAction back;

  /// The trailing action; its role follows [trailing].
  final AppBarAction? help;
  final AppIcon? trailingArtwork;
  final BackAppBarTrailing trailing;
  @override
  AppBarCategory get category => AppBarCategory.back;
  @override
  Map<String, AppBarAction> get actions => {
    'back': back,
    if (help case final AppBarAction action) trailing.name: action,
  };
}
