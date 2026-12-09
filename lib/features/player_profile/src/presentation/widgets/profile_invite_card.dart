import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

enum InviteQrUsage { card, sheet }

class ProfileInviteQr extends StatelessWidget {
  const ProfileInviteQr({
    super.key,
    required this.usage,
    required this.image,
    required this.label,
  });

  final InviteQrUsage usage;
  final ImageProvider<Object>? image;
  final String label;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final inSheet = usage == InviteQrUsage.sheet;
    return accountInstanceIdentity(
      context,
      elementId: inSheet
          ? 'account.invite.qr.image'
          : 'account.invite.card.image',
      componentId: 'account.invite-qr-image',
      sourceNode: inSheet ? '23168:225629' : '23168:225001',
      rawName: 'QR Code',
      variants: {'usage': usage.name, 'hasMedia': (image != null).toString()},
      child: SizedBox.square(
        dimension: inSheet ? _M.inviteQrSheet : _M.inviteQrCard,
        child: ClipRRect(
          borderRadius: BorderRadiusDirectional.circular(_M.inviteQrRadius),
          child: ColoredBox(
            color: image == null
                ? roles.surfaceContainerHigh
                : roles.color('Alpha/White'),
            child: image == null
                ? Center(child: Text(label))
                : Image(
                    image: image!,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.none,
                    semanticLabel: label,
                    errorBuilder: (_, _, _) => Center(child: Text(label)),
                  ),
          ),
        ),
      ),
    );
  }
}

class ProfileInviteCard extends StatelessWidget {
  const ProfileInviteCard({
    super.key,
    required this.image,
    required this.qrLabel,
    required this.link,
    required this.copyLabel,
    required this.shareLabel,
    required this.showLabel,
    required this.onCopy,
    required this.onShare,
    required this.onShow,
  });

  final ImageProvider<Object>? image;
  final String qrLabel, link, copyLabel, shareLabel, showLabel;
  final VoidCallback? onCopy, onShow;
  final ValueChanged<BuildContext>? onShare;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.invite.card',
      componentId: 'account.invite-card',
      sourceNode: '23168:225000',
      rawName: 'Your Invite',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerBase,
          borderRadius: BorderRadiusDirectional.circular(_M.inviteCardPadding),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(_M.inviteCardPadding),
          child: Column(
            spacing: _M.sectionPadding,
            children: [
              ProfileInviteQr(
                usage: InviteQrUsage.card,
                image: image,
                label: qrLabel,
              ),
              Semantics(
                button: true,
                enabled: onCopy != null,
                label: copyLabel,
                value: link,
                onTap: onCopy,
                child: ExcludeSemantics(
                  child: PressAction(
                    key: const ValueKey('account.invite.copy-link'),
                    onPressed: onCopy,
                    pressedScale: ButtonMotion.rowPressedScale,
                    style: const ButtonStyle(
                      padding: WidgetStatePropertyAll(EdgeInsets.zero),
                      minimumSize: WidgetStatePropertyAll(Size.zero),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: roles.surfaceContainerHigh,
                        borderRadius: BorderRadiusDirectional.circular(
                          _M.inviteLinkRadius,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: _M.inviteLinkInline,
                          vertical: _M.inviteLinkBlock,
                        ),
                        child: Row(
                          spacing: _M.inviteLinkGap,
                          children: [
                            AssetAppIcon(
                              AppIconId.link,
                              style: AppIconStyle.outline,
                              size: _M.inviteLinkIcon,
                              color: roles.onSurfaceMuted,
                              decorative: true,
                            ),
                            Expanded(
                              child: Text(
                                link,
                                textDirection: TextDirection.ltr,
                                style: _T
                                    .inviteLink(persian: persian)
                                    .copyWith(color: roles.onSurfaceBase),
                              ),
                            ),
                            const AccountSourceArtwork(
                              SettingsAccountArtwork.inviteClipboard,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                spacing: _M.inviteStatsGap,
                children: [
                  Expanded(
                    child: Builder(
                      builder: (buttonContext) => ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: _M.inviteCardActionHeight,
                        ),
                        child: AppButton(
                          elementId: 'account.invite.share-link',
                          label: shareLabel,
                          family: AppButtonFamily.fill,
                          backgroundColor:
                              SettingsAccountInstanceColors.primary,
                          foregroundColor:
                              SettingsAccountInstanceColors.onPrimary,
                          onPressed: onShare == null
                              ? null
                              : () => onShare!(buttonContext),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: _M.inviteCardActionHeight,
                      ),
                      child: AppButton(
                        elementId: 'account.invite.show-qr',
                        label: showLabel,
                        family: AppButtonFamily.fill,
                        type: AppButtonType.text,
                        onPressed: onShow,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileInviteQrSheet extends StatelessWidget {
  const ProfileInviteQrSheet({
    super.key,
    required this.image,
    required this.title,
    required this.description,
    required this.shareLabel,
    required this.saveLabel,
    required this.onShare,
    required this.onSave,
    this.feedback,
  });

  final ImageProvider<Object> image;
  final String title, description, shareLabel, saveLabel;
  final ValueChanged<BuildContext>? onShare;
  final VoidCallback? onSave;
  final Widget? feedback;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.invite.qr.content',
      componentId: 'account.invite-qr-sheet',
      sourceNode: '23168:225622',
      rawName: 'Sheet',
      child: Material(
        color: roles.surfaceContainerBase,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              _M.pageHeadingPaddingInline,
              _M.inviteSheetTop,
              _M.pageHeadingPaddingInline,
              _M.inviteSheetBottom + _M.sectionPadding,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: _M.sectionPadding,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: roles.onSurfaceMuted,
                    borderRadius: BorderRadiusDirectional.circular(
                      _M.inviteSheetGrabberRadius,
                    ),
                  ),
                  child: const SizedBox(
                    width: _M.inviteSheetGrabberWidth,
                    height: _M.inviteSheetGrabberHeight,
                  ),
                ),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: _T
                      .inviteSheetTitle(persian: persian)
                      .copyWith(color: roles.onSurfaceEmphasis),
                ),
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    description,
                    textAlign: TextAlign.center,
                    style: _T
                        .inviteSection(persian: persian)
                        .copyWith(color: roles.onSurfaceVariant),
                  ),
                ),
                ProfileInviteQr(
                  usage: InviteQrUsage.sheet,
                  image: image,
                  label: title,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _M.inviteSheetButtonGap,
                  children: [
                    Builder(
                      builder: (buttonContext) => AppButton(
                        elementId: 'account.invite.qr.share',
                        label: shareLabel,
                        family: AppButtonFamily.fill,
                        backgroundColor: SettingsAccountInstanceColors.primary,
                        foregroundColor:
                            SettingsAccountInstanceColors.onPrimary,
                        onPressed: onShare == null
                            ? null
                            : () => onShare!(buttonContext),
                      ),
                    ),
                    AppButton(
                      elementId: 'account.invite.qr.save',
                      label: saveLabel,
                      family: AppButtonFamily.fill,
                      type: AppButtonType.text,
                      onPressed: onSave,
                    ),
                  ],
                ),
                ?feedback,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
