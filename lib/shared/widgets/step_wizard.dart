import 'package:flutter/widgets.dart';
import 'package:mygame_p2e/shared/tokens/step_wizard_tokens.dart';
import 'package:p2e_design_system/design_system.dart';

/// Master Step Wizard (`20632:203392`): progress for multi-step flows
/// (identity verification, address, delivery). Composes the L1 Tour Step Dot
/// bars (`AppPageIndicator.stepWizard`) with the Master 24 side padding.
///
/// Presentational (L2, D-438): used by player_profile (KYC, address) and shop
/// (delivery). [current] is 1-based, as in the Master `Current` axis. The host
/// places the bar vertically inside its own wizard slot.
class StepWizard extends StatelessWidget {
  const StepWizard({
    super.key,
    required this.elementId,
    required this.steps,
    required this.current,
  }) : assert(steps >= 2 && steps <= 6, 'Master Step Wizard: Steps=2..6'),
       assert(current >= 1 && current <= steps);

  final String elementId;
  final int steps, current;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: StepWizardTokens.inline,
    ),
    child: SizedBox(
      height: StepWizardTokens.bar,
      child: AppPageIndicator(
        elementId: elementId,
        count: steps,
        index: current - 1,
        style: AppPageIndicatorStyle.stepWizard,
      ),
    ),
  );
}
