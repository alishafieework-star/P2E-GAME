import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/list_row.dart';

/// Supported source usages, not inferred master variant axes.
enum AccountMenuItemKind {
  profile('23168:224146', 'Item · Your profile'),
  verification('23168:224148', 'Item · Identity verification'),
  addresses('23168:224150', 'Item · Addresses'),
  wallet('23168:224152', 'Item · Wallet'),
  inventory('23168:224154', 'Item · Inventory'),
  games('23168:224156', 'Item · My games'),
  invite('23168:224158', 'Item · Invite friends'),
  settings('23168:224160', 'Item · Settings'),
  help('23168:224162', 'Item · Help & FAQ'),
  signOut('23168:224164', 'Item · Sign out');

  const AccountMenuItemKind(this.sourceNode, this.rawName);
  final String sourceNode, rawName;
}

/// The v2 Account menu row. Re-based on the L2 [ListRow] Trailing=badge,
/// Master Menu Item `21058:74580` (D-430): the optional [badge] is the Large
/// primary `AppBadge`; Sign out uses the destructive tone.
class AccountMenuItem extends StatelessWidget {
  const AccountMenuItem({
    super.key,
    required this.elementId,
    required this.label,
    required this.leadingIcon,
    required this.onPressed,
    this.badge,
    this.kind = AccountMenuItemKind.profile,
  });

  final String elementId;
  final String label;
  final AppIcon leadingIcon;
  final VoidCallback? onPressed;

  /// Prepared badge text (count, balance, call to action).
  final String? badge;
  final AccountMenuItemKind kind;

  @override
  Widget build(BuildContext context) {
    assert(
      Theme.of(context).brightness == Brightness.dark,
      'New Settings Light awaits its source design (D-231).',
    );
    assert(
      badge == null ||
          const {
            AccountMenuItemKind.verification,
            AccountMenuItemKind.addresses,
            AccountMenuItemKind.wallet,
            AccountMenuItemKind.inventory,
          }.contains(kind),
      'The selected source Menu Item has no trailing badge.',
    );
    return ListRow(
      elementId: elementId,
      label: label,
      artwork: leadingIcon,
      trailing: ListRowTrailing.badge,
      value: badge,
      tone: kind == AccountMenuItemKind.signOut
          ? ListRowTone.destructive
          : ListRowTone.standard,
      onPressed: onPressed,
    );
  }
}
