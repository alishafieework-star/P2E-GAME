import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'address_map_attribution.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// Layer2 preview slot. No wireframe image pretends to be a working map.
/// A real rendering adapter supplies [preview] and its edit callback together.
class AddressMapPreview extends StatelessWidget {
  const AddressMapPreview({
    super.key,
    required this.unavailableLabel,
    required this.editLabel,
    this.preview,
    this.onEdit,
    this.ready = false,
    this.onRetry,
    this.retryLabel,
    this.attribution,
  });
  final String unavailableLabel, editLabel;
  final Widget? preview;
  final VoidCallback? onEdit;
  final bool ready;
  final VoidCallback? onRetry;
  final String? retryLabel;
  final String? attribution;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.address.details.map-preview',
      componentId: 'account.address-map-preview',
      sourceNode: '23168:227366',
      rawName: 'Map Preview',
      variants: {'providerRendererAvailable': (preview != null).toString()},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadiusDirectional.circular(
              SettingsProfileInstanceMetrics.preferenceRadius,
            ),
            child: SizedBox(
              height: SettingsProfileInstanceMetrics.playChartExtent,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (preview != null)
                    IgnorePointer(
                      child: Opacity(opacity: ready ? 1 : 0, child: preview),
                    ),
                  if (preview == null || !ready)
                    ColoredBox(
                      color: roles.surfaceContainerBase,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(
                            SettingsProfileInstanceMetrics.sectionPadding,
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  unavailableLabel,
                                  textAlign: TextAlign.center,
                                  style:
                                      SettingsProfileInstanceText.bioOptional(
                                        persian: persian,
                                      ).copyWith(color: roles.onSurfaceVariant),
                                ),
                                if (onRetry != null && retryLabel != null)
                                  AppButton(
                                    elementId: 'account.address.preview.retry',
                                    label: retryLabel!,
                                    onPressed: onRetry,
                                    family: AppButtonFamily.hug,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (ready && preview != null) ...[
                    const Align(
                      alignment: AlignmentDirectional.topCenter,
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          top:
                              SettingsProfileInstanceMetrics.mapPreviewPinTop -
                              SettingsProfileInstanceMetrics.mapPinOverhangTop,
                        ),
                        child: AccountSourceArtwork(
                          SettingsAccountArtwork.mapPreviewPin,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      end: SettingsProfileInstanceMetrics.mapPreviewEditInset,
                      bottom:
                          SettingsProfileInstanceMetrics.mapPreviewEditInset,
                      child: accountInstanceIdentity(
                        context,
                        elementId: 'account.address.details.edit-map',
                        componentId: 'account.address-map-edit',
                        sourceNode: '23168:227369',
                        rawName: 'Edit on map',
                        child: PressAction(
                          key: const ValueKey(
                            'account.address.details.edit-map',
                          ),
                          onPressed: onEdit,
                          style: const ButtonStyle(
                            minimumSize: WidgetStatePropertyAll(Size.zero),
                            padding: WidgetStatePropertyAll(
                              EdgeInsetsDirectional.zero,
                            ),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: SettingsProfileInstanceColors.mapControl,
                              borderRadius: BorderRadiusDirectional.circular(
                                SettingsProfileInstanceMetrics.gameActionRadius,
                              ),
                            ),
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: SettingsProfileInstanceMetrics
                                  .mapPreviewEditInline,
                              vertical: SettingsProfileInstanceMetrics
                                  .mapPreviewEditBlock,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing:
                                  SettingsProfileInstanceMetrics.bioLabelGap,
                              children: [
                                const AccountSourceArtwork(
                                  SettingsAccountArtwork.mapPreviewEdit,
                                ),
                                Text(
                                  editLabel,
                                  style:
                                      SettingsProfileInstanceText.mapCalloutTitle(
                                        persian: persian,
                                      ).copyWith(
                                        color: roles.onSurfaceEmphasis,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (ready && attribution != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: SettingsProfileInstanceMetrics.bioLabelPadding,
              ),
              child: AddressMapAttribution(
                text: attribution!,
                elementId: 'account.address.details.attribution',
              ),
            ),
        ],
      ),
    );
  }
}
