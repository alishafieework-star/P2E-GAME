import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

enum AccountMenuGroupKind { accountLinks, appLinks }

class AccountMenuGroup extends StatelessWidget {
  const AccountMenuGroup({
    super.key,
    required this.elementId,
    required this.kind,
    required this.children,
  });
  final String elementId;
  final AccountMenuGroupKind kind;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    assert(
      Theme.of(context).brightness == Brightness.dark,
      'D-231: Settings Light awaits design.',
    );
    assert(children.isNotEmpty, 'Do not render an empty source group.');
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.menu-group',
      sourceNode: kind == AccountMenuGroupKind.accountLinks
          ? '23168:224145'
          : '23168:224159',
      rawName: kind == AccountMenuGroupKind.accountLinks
          ? 'Account Links'
          : 'App Links',
      variants: {'kind': kind.name},
      child: ClipRRect(
        borderRadius: const BorderRadiusDirectional.all(
          Radius.circular(SettingsAccountInstanceMetrics.groupRadius),
        ),
        child: ColoredBox(
          color: roles.surfaceContainerBase,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < children.length; index++) ...[
                if (index != 0)
                  SizedBox(
                    height: SettingsAccountInstanceMetrics.dividerExtent,
                    child: ColoredBox(color: roles.outlineVariant),
                  ),
                children[index],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
