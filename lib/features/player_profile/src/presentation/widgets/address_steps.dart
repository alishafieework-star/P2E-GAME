import 'package:flutter/widgets.dart';
import 'package:mygame_p2e/shared/widgets/step_wizard.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// Address flow Master Step Wizard, Steps=2, Current=2 (D-438). [details] is
/// the second source frame; both show the same position.
class AddressSteps extends StatelessWidget {
  const AddressSteps({super.key, this.details = false});
  final bool details;
  @override
  Widget build(BuildContext context) => const SizedBox(
    height: SettingsProfileInstanceMetrics.sectionPadding,
    child: Align(
      alignment: AlignmentDirectional.topCenter,
      child: StepWizard(
        elementId: 'account.address.steps',
        steps: 2,
        current: 2,
      ),
    ),
  );
}
