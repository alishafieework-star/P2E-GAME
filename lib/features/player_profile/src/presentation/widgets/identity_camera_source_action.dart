import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_source_artwork.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _C = SettingsProfileInstanceColors;

class IdentityCameraSourceAction extends StatelessWidget {
  const IdentityCameraSourceAction({
    super.key,
    required this.id,
    required this.label,
    required this.artwork,
    required this.onPressed,
    this.shutter = false,
  });
  final String id, label;
  final SettingsAccountArtwork artwork;
  final VoidCallback? onPressed;
  final bool shutter;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    enabled: onPressed != null,
    child: PressAction(
      key: ValueKey('account.identity.$id'),
      onPressed: onPressed,
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size.zero),
        padding: WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: shutter
          ? AccountSourceArtwork(artwork)
          : Container(
              width: _M.kycCameraControlSize,
              height: _M.kycCameraControlSize,
              alignment: AlignmentDirectional.center,
              decoration: BoxDecoration(
                color: _C.kycCameraControl,
                borderRadius: BorderRadiusDirectional.circular(
                  _M.kycCameraControlRadius,
                ),
              ),
              child: AccountSourceArtwork(artwork),
            ),
    ),
  );
}
