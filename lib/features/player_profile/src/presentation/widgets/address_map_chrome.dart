import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

class AddressMapSearch extends StatelessWidget {
  const AddressMapSearch({
    super.key,
    required this.controller,
    required this.label,
    required this.backLabel,
    required this.onBack,
    this.onSubmitted,
  });
  final TextEditingController controller;
  final String label, backLabel;
  final VoidCallback onBack;
  final ValueChanged<String>? onSubmitted;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: _M.mapInline),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _M.mapBarExtent),
        child: Row(
          spacing: _M.mapGap,
          children: [
            AddressMapIconAction(
              id: 'back',
              label: backLabel,
              artwork: SettingsAccountArtwork.mapBack,
              onPressed: onBack,
              round: true,
            ),
            Expanded(
              child: accountInstanceIdentity(
                context,
                elementId: 'account.address-map.search',
                componentId: 'account.address-map-search',
                sourceNode: '23168:227336',
                rawName: 'Search',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: SettingsProfileInstanceColors.mapSearch,
                    borderRadius: BorderRadiusDirectional.circular(
                      _M.mapRoundRadius,
                    ),
                    border: Border.all(
                      color: SettingsProfileInstanceColors.mapStroke,
                      width: _M.mapStroke,
                    ),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: _M.mapSearchExtent,
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: _M.mapSearchInline,
                      ),
                      child: Row(
                        spacing: _M.mapGap,
                        children: [
                          const AccountSourceArtwork(
                            SettingsAccountArtwork.mapSearch,
                          ),
                          Expanded(
                            child: TextField(
                              controller: controller,
                              enabled: onSubmitted != null,
                              onSubmitted: onSubmitted,
                              maxLength: 200,
                              textInputAction: TextInputAction.search,
                              style: SettingsProfileInstanceText.mapBody(
                                persian: persian,
                              ).copyWith(color: roles.onSurfaceBase),
                              decoration: InputDecoration(
                                hintText: label,
                                hintStyle: SettingsProfileInstanceText.mapBody(
                                  persian: persian,
                                ).copyWith(color: roles.onSurfaceVariant),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsetsDirectional.zero,
                                counterText: '',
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
          ],
        ),
      ),
    );
  }
}

class AddressMapIconAction extends StatelessWidget {
  const AddressMapIconAction({
    super.key,
    required this.id,
    required this.label,
    required this.artwork,
    this.onPressed,
    this.round = false,
  });
  final String id, label;
  final SettingsAccountArtwork artwork;
  final VoidCallback? onPressed;
  final bool round;
  @override
  Widget build(BuildContext context) => accountInstanceIdentity(
    context,
    elementId: 'account.address-map.$id',
    componentId: 'account.address-map-control',
    sourceNode: round
        ? '23168:227334'
        : id == 'location'
        ? '23168:227344'
        : '23168:227343',
    rawName: 'Map Control',
    variants: {'action': id},
    child: Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      child: PressAction(
        onPressed: onPressed,
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size.zero),
          padding: WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: SizedBox(
          width: _M.mapControlExtent,
          height: _M.mapControlExtent,
          child: DecoratedBox(
            decoration: round
                ? BoxDecoration(
                    color: SettingsProfileInstanceColors.mapSearch,
                    borderRadius: BorderRadiusDirectional.circular(
                      _M.mapRoundRadius,
                    ),
                    border: Border.all(
                      color: SettingsProfileInstanceColors.mapStroke,
                      width: _M.mapStroke,
                    ),
                  )
                : const BoxDecoration(),
            child: Center(child: AccountSourceArtwork(artwork)),
          ),
        ),
      ),
    ),
  );
}

class AddressMapControls extends StatelessWidget {
  const AddressMapControls({
    super.key,
    required this.zoomInLabel,
    required this.zoomOutLabel,
    required this.locationLabel,
    this.onZoomIn,
    this.onZoomOut,
    this.onLocation,
  });
  final String zoomInLabel, zoomOutLabel, locationLabel;
  final VoidCallback? onZoomIn, onZoomOut, onLocation;
  Widget _plate(Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      color: SettingsProfileInstanceColors.mapControl,
      borderRadius: BorderRadiusDirectional.circular(
        _M.passwordOptionIconRadius,
      ),
      border: Border.all(
        color: SettingsProfileInstanceColors.mapStroke,
        width: _M.mapStroke,
      ),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.all(_M.mapStroke),
      child: child,
    ),
  );
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: _M.mapGap,
    children: [
      _plate(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AddressMapIconAction(
              id: 'zoom-in',
              label: zoomInLabel,
              artwork: SettingsAccountArtwork.mapZoomIn,
              onPressed: onZoomIn,
            ),
            SizedBox(
              height: _M.mapStroke,
              width: _M.mapControlExtent,
              child: ColoredBox(color: SettingsProfileInstanceColors.mapStroke),
            ),
            AddressMapIconAction(
              id: 'zoom-out',
              label: zoomOutLabel,
              artwork: SettingsAccountArtwork.mapZoomOut,
              onPressed: onZoomOut,
            ),
          ],
        ),
      ),
      _plate(
        AddressMapIconAction(
          id: 'location',
          label: locationLabel,
          artwork: SettingsAccountArtwork.mapMyLocation,
          onPressed: onLocation,
        ),
      ),
    ],
  );
}

class AddressMapPin extends StatelessWidget {
  const AddressMapPin({
    super.key,
    required this.title,
    required this.detail,
    this.showCallout = true,
  });
  final String title, detail;
  final bool showCallout;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return IgnorePointer(
      child: SizedBox(
        width: SettingsAccountArtwork.mapPin.width,
        height: SettingsAccountArtwork.mapPin.height,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: AlignmentDirectional.topCenter,
          children: [
            if (showCallout)
              PositionedDirectional(
                width: _M.mapCalloutWidth,
                bottom:
                    SettingsAccountArtwork.mapPin.height +
                    _M.mapCalloutTailGap -
                    _M.mapPinOverhangTop,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: SettingsProfileInstanceColors.mapSearch,
                    borderRadius: BorderRadiusDirectional.circular(
                      _M.preferenceRadius,
                    ),
                    border: Border.all(
                      color: SettingsProfileInstanceColors.mapStroke,
                      width: _M.mapStroke,
                    ),
                    boxShadow: [SettingsProfileInstanceShadows.mapCallout],
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(_M.bioGap),
                    child: Row(
                      spacing: _M.mapGap,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color:
                                SettingsAccountInstanceColors.primaryContainer,
                            borderRadius: BorderRadiusDirectional.circular(
                              _M.gameActionRadius,
                            ),
                          ),
                          child: const SizedBox(
                            width: _M.mapCalloutTile,
                            height: _M.mapCalloutTile,
                            child: Center(
                              child: AccountSourceArtwork(
                                SettingsAccountArtwork.mapCalloutLocation,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: _M.inviteLabelInset,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                style:
                                    SettingsProfileInstanceText.mapCalloutTitle(
                                      persian: persian,
                                    ).copyWith(color: roles.onSurfaceEmphasis),
                              ),
                              Text(
                                detail,
                                style: SettingsProfileInstanceText.mapDetail(
                                  persian: persian,
                                ).copyWith(color: roles.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            // The original SVG includes12px horizontal/8px top shadow overhang.
            // Keep its64x67 root geometry; do not squeeze it into the40x59 layout box.
            const AccountSourceArtwork(SettingsAccountArtwork.mapPin),
          ],
        ),
      ),
    );
  }
}

class AddressMapFooter extends StatelessWidget {
  const AddressMapFooter({
    super.key,
    required this.title,
    required this.address,
    required this.confirmLabel,
    required this.manualLabel,
    required this.onManual,
    this.onConfirm,
  });
  final String title, address, confirmLabel, manualLabel;
  final VoidCallback? onManual;
  final VoidCallback? onConfirm;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.address-map.footer',
      componentId: 'account.address-map-footer',
      sourceNode: '23168:227345',
      rawName: 'Sheet',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerBase,
          borderRadius: const BorderRadiusDirectional.vertical(
            top: Radius.circular(_M.mapFooterRadius),
          ),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            _M.mapInline,
            _M.mapFooterTop,
            _M.mapInline,
            MediaQuery.paddingOf(context).bottom
                .clamp(_M.mapFooterBottom, double.infinity),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _M.mapFooterGap,
            children: [
              const Center(
                child: AccountSourceArtwork(SettingsAccountArtwork.mapHandle),
              ),
              Text(
                title,
                style: SettingsProfileInstanceText.mapTitle(persian: persian)
                    .copyWith(color: roles.onSurfaceEmphasis),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: roles.surfaceContainerHigh,
                  borderRadius: BorderRadiusDirectional.circular(
                    _M.preferenceRadius,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: _M.mapSearchInline,
                    vertical: _M.bioGap,
                  ),
                  child: Row(
                    spacing: _M.bioGap,
                    children: [
                      const AccountSourceArtwork(
                        SettingsAccountArtwork.mapLocation,
                      ),
                      Expanded(
                        child: Text(
                          address,
                          style: SettingsProfileInstanceText.mapBody(
                            persian: persian,
                          ).copyWith(color: roles.onSurfaceBase),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AppButton(
                elementId: 'account.address-map.confirm',
                label: confirmLabel,
                onPressed: onConfirm,
                family: AppButtonFamily.fill,
                backgroundColor: SettingsAccountInstanceColors.primary,
                foregroundColor: SettingsAccountInstanceColors.onPrimary,
              ),
              AppButton(
                elementId: 'account.address-map.manual',
                label: manualLabel,
                onPressed: onManual,
                family: AppButtonFamily.fill,
                type: AppButtonType.text,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
