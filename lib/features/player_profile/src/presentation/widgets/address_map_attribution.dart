import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// R-124/D-288: provisional backend caption; no invented Figma node or branding.
class AddressMapAttribution extends StatelessWidget {
  const AddressMapAttribution({
    super.key,
    required this.text,
    required this.elementId,
  });
  final String text, elementId;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(context),
      componentId: 'account.map-attribution',
      structureRef: 'account.map-attribution',
      fileKey: DesignSource.legacyGamesFileKey,
      variantId: null,
      componentSetId: null,
      rawSetName: 'Provisional map attribution',
      rawVariantName: 'Backend text',
      variants: const {'presentation': 'text'},
      resolved: const {'designerRequest': 'R-124'},
      declared: const {},
      status: 'provisional',
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxHeight: SettingsProfileInstanceMetrics.mapControlFrame,
        ),
        child: ColoredBox(
          color: SettingsProfileInstanceColors.mapSearch,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(
                SettingsProfileInstanceMetrics.inviteLabelInset,
              ),
              child: Text(
                text,
                style: SettingsProfileInstanceText.mapDetail(
                  persian: Directionality.of(context) == TextDirection.rtl,
                ).copyWith(color: roles.onSurfaceBase),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
