import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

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
  });

  /// The Master trailing bell; the 48px source export carries the dot.
  PageBackAppBar.notifications({
    super.key,
    required this.elementId,
    required String backLabel,
    required String notificationsLabel,
    required VoidCallback? onBack,
    required bool hasUnread,
  }) : configuration = BackAppBar.notifications(
         back: AppBarAction(label: backLabel, onPressed: onBack),
         // D-245: notifications stay disabled until their destination exists.
         notifications: AppBarAction(
           label: notificationsLabel,
           onPressed: null,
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

  @override
  Size get preferredSize => Size.fromHeight(AppBarSpec.all.first.contentHeight);

  @override
  Widget build(BuildContext context) {
    if (AppBarSpec.lookup(AppBarCategory.back, Theme.of(context).brightness) ==
        null) {
      return const SizedBox.shrink();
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
          child: AppBarContent(
            elementId: elementId,
            configuration: configuration,
          ),
        ),
      ),
    );
  }
}
