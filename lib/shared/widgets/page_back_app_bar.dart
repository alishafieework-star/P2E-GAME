import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../notifications/notification_bell_scope.dart';
import 'settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

/// Master App Bar Page=Back (18618:13169) for pushed pages (D-409, D-418).
///
/// L2: player_profile, Shop and Legal share it. A thin composition of L1
/// `AppBarContent` + `BackAppBar`, inside one top SafeArea and centred in the
/// shared content column on Medium/Expanded. Back Light has no source
/// (D-175/R-010), so Light renders no bar.
class PageBackAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PageBackAppBar({
    super.key,
    required this.elementId,
    required this.configuration,
  }) : _bell = null;

  /// The Master trailing bell; the 48px source export carries the dot.
  PageBackAppBar.notifications({
    super.key,
    required this.elementId,
    required String backLabel,
    required String notificationsLabel,
    required VoidCallback? onBack,
    required bool hasUnread,
    VoidCallback? onNotifications,
  }) : _bell = (
         backLabel: backLabel,
         notificationsLabel: notificationsLabel,
         onBack: onBack,
         hasUnread: hasUnread,
         onNotifications: onNotifications,
       ),
       configuration = BackAppBar.notifications(
         back: AppBarAction(label: backLabel, onPressed: onBack),
         // D-457 supersedes D-245: the bell opens the inbox when the caller
         // passes its destination; callers not migrated yet stay disabled.
         notifications: AppBarAction(
           label: notificationsLabel,
           onPressed: onNotifications,
         ),
         artwork: hasUnread
             ? const AccountSourceArtwork(SettingsAccountArtwork.profileUnread)
             : const AssetAppIcon(
                 AppIconId.notifications,
                 style: AppIconStyle.outline,
                 decorative: true,
               ),
       );

  final String elementId;
  final BackAppBar configuration;
  final ({
    String backLabel,
    String notificationsLabel,
    VoidCallback? onBack,
    bool hasUnread,
    VoidCallback? onNotifications,
  })?
  _bell;

  @override
  Size get preferredSize => Size.fromHeight(AppBarSpec.all.first.contentHeight);

  @override
  Widget build(BuildContext context) {
    if (AppBarSpec.lookup(AppBarCategory.back, Theme.of(context).brightness) ==
        null) {
      return const SizedBox.shrink();
    }
    final bell = _bell;
    var content = configuration;
    if (bell != null) {
      final scope = NotificationBellScope.maybeOf(context);
      final open = scope?.onOpen;
      final onPressed =
          bell.onNotifications ?? (open == null ? null : () => open(context));
      final unread = scope?.hasUnread ?? bell.hasUnread;
      if (onPressed != bell.onNotifications || unread != bell.hasUnread) {
        content = PageBackAppBar.notifications(
          elementId: elementId,
          backLabel: bell.backLabel,
          notificationsLabel: bell.notificationsLabel,
          onBack: bell.onBack,
          hasUnread: unread,
          onNotifications: onPressed,
        ).configuration;
      }
    }
    // Same single SafeArea as AppBarScaffoldAdapter, centred in the
    // shared content column on Medium/Expanded.
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: AlignmentDirectional.topCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: SizeClass.of(context) == SizeClass.compact
                ? double.infinity
                : AdaptiveTokens.contentMaxWidth,
          ),
          child: AppBarContent(elementId: elementId, configuration: content),
        ),
      ),
    );
  }
}
