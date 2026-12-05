import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_source_artwork.dart';
import 'account_instance_identity.dart';

class AddressSteps extends StatelessWidget {
  const AddressSteps({super.key, this.details = false});
  final bool details;
  @override
  Widget build(BuildContext context) => accountInstanceIdentity(
    context,
    elementId: 'account.address.steps',
    componentId: 'account.address-steps',
    sourceNode: details ? '23168:227361' : '23168:227393',
    rawName: 'Step Wizard',
    child: const SizedBox(
      height: SettingsProfileInstanceMetrics.sectionPadding,
      // The complete original export preserves round caps. Its17px SVG bounds
      // include a transparent tail; the source layout is16.01px high.
      child: FittedBox(
        alignment: AlignmentDirectional.topCenter,
        fit: BoxFit.fitWidth,
        child: AccountSourceArtwork(SettingsAccountArtwork.addressSteps),
      ),
    ),
  );
}
