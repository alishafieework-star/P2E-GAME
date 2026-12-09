import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/list_row.dart';

enum ProfilePreferenceKind { leaderboard, discoverability }

/// Edit Profile preference toggle. Re-based on the L2 [ListRow]
/// Trailing=Toggle (Master Settings Row `20686:198749`, D-429); the whole row
/// toggles and the switch itself stays tappable.
class ProfilePreferenceRow extends StatelessWidget {
  const ProfilePreferenceRow({
    super.key,
    required this.elementId,
    required this.kind,
    required this.label,
    required this.value,
    required this.onChanged,
    this.leadingIcon,
  });

  final String elementId, label;
  final ProfilePreferenceKind kind;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final AppIcon? leadingIcon;

  @override
  Widget build(BuildContext context) => ListRow(
    elementId: elementId,
    label: label,
    artwork: leadingIcon,
    reserveIcon: true,
    trailing: ListRowTrailing.toggle,
    toggled: value,
    onPressed: onChanged == null ? null : () => onChanged!(!value),
    onToggle: onChanged,
  );
}
