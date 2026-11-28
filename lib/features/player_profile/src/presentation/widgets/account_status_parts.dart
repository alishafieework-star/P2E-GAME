import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

class AccountLimitOption extends StatelessWidget {
  const AccountLimitOption({
    super.key,
    required this.elementId,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String elementId, label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) => AppFilterChip(
    elementId: elementId,
    label: label,
    selected: selected,
    onSelected: onSelected,
  );
}

class AccountStatus extends StatelessWidget {
  const AccountStatus({
    super.key,
    required this.elementId,
    required this.label,
    required this.status,
  });

  final String elementId, label;
  final AppStatusType status;

  @override
  Widget build(BuildContext context) =>
      AppStatusChip(elementId: elementId, label: label, status: status);
}
