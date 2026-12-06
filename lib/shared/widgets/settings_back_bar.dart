import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'settings_source_identity.dart';
import 'settings_source_artwork.dart';

enum ProfileBackBarActions { backAndNotifications, backOnly }

/// Source Back chrome. Its caller owns D-245 availability and server state.
class ProfileBackBar extends StatelessWidget implements PreferredSizeWidget {
  const ProfileBackBar({
    super.key,
    required this.elementId,
    required this.backLabel,
    required this.notificationsLabel,
    required this.onBack,
    required this.onNotifications,
    required this.hasUnread,
    this.actions = ProfileBackBarActions.backAndNotifications,
    this.sourceNode = '23168:224890',
    this.backArtwork,
    this.unreadArtwork = const AccountSourceArtwork(
      SettingsAccountArtwork.profileUnread,
    ),
  });
  final String elementId, backLabel, notificationsLabel;
  final String sourceNode;
  final VoidCallback? onBack, onNotifications;
  final bool hasUnread;
  final ProfileBackBarActions actions;
  final AppIcon? backArtwork, unreadArtwork;

  @override
  Size get preferredSize =>
      const Size.fromHeight(SettingsProfileInstanceMetrics.backBarHeight);

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    const buttonStyle = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size.zero),
      padding: WidgetStatePropertyAll(EdgeInsets.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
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
          child: accountInstanceIdentity(
            context,
            elementId: elementId,
            componentId: 'account.profile-back-bar',
            sourceNode: sourceNode,
            rawName: 'App Bar Container',
            variants: {'page': 'Back', 'actions': actions.name},
            child: SizedBox(
              height: SettingsProfileInstanceMetrics.backBarHeight,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal:
                      SettingsProfileInstanceMetrics.backBarPaddingInline,
                ),
                child: Row(
                  children: [
                    accountInstanceIdentity(
                      context,
                      elementId: '$elementId.back',
                      componentId: 'account.profile-back-action',
                      sourceNode: sourceNode,
                      sourcePath: 'I$sourceNode;18618:13170',
                      rawName: 'Trailing Icon',
                      child: Semantics(
                        label: backLabel,
                        enabled: onBack != null,
                        child: PressAction(
                          key: ValueKey('$elementId.back'),
                          onPressed: onBack,
                          style: buttonStyle,
                          child: SizedBox.square(
                            dimension:
                                SettingsProfileInstanceMetrics.backBarTarget,
                            child: Center(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: roles.surfaceContainerBase,
                                  borderRadius:
                                      BorderRadiusDirectional.circular(
                                        SettingsProfileInstanceMetrics
                                            .backBarRadius,
                                      ),
                                ),
                                child: SizedBox.square(
                                  dimension: SettingsProfileInstanceMetrics
                                      .backBarPlate,
                                  child: Center(
                                    child:
                                        backArtwork ??
                                        AssetAppIcon(
                                          AppIconId.arrowLeft,
                                          size: SettingsProfileInstanceMetrics
                                              .backBarIcon,
                                          color: roles.onSurfaceEmphasis,
                                          decorative: true,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (actions == ProfileBackBarActions.backAndNotifications)
                      accountInstanceIdentity(
                        context,
                        elementId: '$elementId.notifications',
                        componentId: 'account.profile-notifications-action',
                        sourceNode: sourceNode,
                        sourcePath: 'I$sourceNode;18618:13178',
                        rawName: 'Trailing Icon · Notifications',
                        variants: {
                          'enabled': (onNotifications != null).toString(),
                          'hasUnreadFromServer': hasUnread.toString(),
                          'hasOriginalUnreadArtwork': (unreadArtwork != null)
                              .toString(),
                        },
                        child: Semantics(
                          label: notificationsLabel,
                          enabled: onNotifications != null,
                          child: PressAction(
                            key: ValueKey('$elementId.notifications'),
                            onPressed: onNotifications,
                            style: buttonStyle,
                            child: SizedBox.square(
                              dimension:
                                  SettingsProfileInstanceMetrics.backBarTarget,
                              child: Center(
                                child: hasUnread && unreadArtwork != null
                                    ? unreadArtwork
                                    : AssetAppIcon(
                                        AppIconId.notifications,
                                        style: AppIconStyle.outline,
                                        size: SettingsProfileInstanceMetrics
                                            .backBarNotificationIcon,
                                        color: roles.onSurfaceEmphasis,
                                        decorative: true,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
