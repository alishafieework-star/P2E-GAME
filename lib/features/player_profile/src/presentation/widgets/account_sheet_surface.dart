import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

enum AccountSheetUsage {
  switchAccount('23168:224240', '23168:224264'),
  help('23168:224545', '23168:224553'),
  signOut('23168:224620', '23168:224628'),
  linkAccount('23168:226243', '23168:226256'),
  deleteAccount('23168:229351', '23168:229359'),
  disconnectAccount('23168:226366', '23168:226376');

  const AccountSheetUsage(this.surfaceNode, this.actionsNode);
  final String surfaceNode, actionsNode;
}

/// Source surface/content only. The screen owns the shared modal-motion host,
/// barrier, keyboard/height constraints, scrolling, requests and navigation.
class AccountSheetSurface extends StatelessWidget {
  const AccountSheetSurface({
    super.key,
    required this.elementId,
    required this.usage,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.body,
    this.loading = false,
    this.loadingLabel,
  }) : assert(
         usage == AccountSheetUsage.switchAccount
             ? body != null && secondaryLabel == null && onSecondary == null
             : secondaryLabel != null,
       );

  final String elementId, title, subtitle, primaryLabel;
  final String? secondaryLabel, loadingLabel;
  final AccountSheetUsage usage;
  final Widget? body;
  final VoidCallback? onPrimary, onSecondary;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final primaryPaint = switch (usage) {
      AccountSheetUsage.switchAccount => roles.surfaceContainerHigh,
      AccountSheetUsage.help ||
      AccountSheetUsage.deleteAccount ||
      AccountSheetUsage.linkAccount => SettingsAccountInstanceColors.primary,
      AccountSheetUsage.signOut ||
      AccountSheetUsage.disconnectAccount => roles.rose500,
    };
    Widget button({required bool primary}) => accountInstanceIdentity(
      context,
      elementId: '$elementId.${primary ? 'primary' : 'secondary'}.source',
      componentId: 'account.sheet-action',
      sourceNode: usage.actionsNode,
      rawName: 'CTA Section',
      variants: {'primary': primary.toString()},
      child: AppButton(
        elementId: '$elementId.${primary ? 'primary' : 'secondary'}',
        label: primary ? primaryLabel : secondaryLabel!,
        onPressed: primary ? onPrimary : onSecondary,
        family: primary ? AppButtonFamily.fill : AppButtonFamily.hug,
        backgroundColor: primary ? primaryPaint : roles.surfaceContainerHigh,
        foregroundColor: primary && usage != AccountSheetUsage.switchAccount
            ? SettingsAccountInstanceColors.onPrimary
            : roles.onSurfaceEmphasis,
        loading: primary && loading,
        loadingSemanticsLabel: loadingLabel,
      ),
    );
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.sheet-surface',
      sourceNode: usage.surfaceNode,
      rawName: 'Modal Frame',
      variants: {'usage': usage.name},
      child: Material(
        color: roles.surfaceContainerBase,
        borderRadius: const BorderRadiusDirectional.vertical(
          top: Radius.circular(SettingsAccountInstanceMetrics.sheetTopRadius),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(
              height: SettingsAccountInstanceMetrics.sheetHandleHeight,
              child: AccountSourceArtwork(SettingsAccountArtwork.modalHandle),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal:
                    SettingsAccountInstanceMetrics.sheetHeaderPaddingInline,
                vertical:
                    SettingsAccountInstanceMetrics.sheetHeaderPaddingBlock,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: SettingsAccountInstanceMetrics.sheetHeaderGap,
                children: [
                  Text(
                    title,
                    style: SettingsAccountInstanceText.sheetTitle(
                      persian: persian,
                    ).copyWith(color: roles.onSurfaceEmphasis),
                  ),
                  Text(
                    subtitle,
                    style: SettingsAccountInstanceText.sheetSubtitle(
                      persian: persian,
                    ).copyWith(color: roles.onSurfaceBase),
                  ),
                ],
              ),
            ),
            ?body,
            ButtonHitRegion(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: SettingsAccountInstanceMetrics.sheetActionPadding,
                  end: SettingsAccountInstanceMetrics.sheetActionPadding,
                  top: SettingsAccountInstanceMetrics.sheetActionPadding,
                  bottom: math.max(
                    SettingsAccountInstanceMetrics.sheetActionPadding,
                    MediaQuery.paddingOf(context).bottom,
                  ),
                ),
                child: Row(
                  spacing: SettingsAccountInstanceMetrics.sheetActionGap,
                  children: [
                    if (secondaryLabel != null)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: usage == AccountSheetUsage.signOut
                              ? SettingsAccountInstanceMetrics
                                    .sheetStayMinimumWidth
                              : SettingsAccountInstanceMetrics
                                    .sheetCloseMinimumWidth,
                        ),
                        child: button(primary: false),
                      ),
                    Expanded(child: button(primary: true)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
