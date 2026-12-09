import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

/// Native link controls retain the source18px text layout. AccountMenuView
/// supplies reserved footer space and ButtonHitRegion for their48px targets.
class AccountMenuLegalLinks extends StatelessWidget {
  const AccountMenuLegalLinks({
    super.key,
    required this.elementId,
    required this.terms,
    required this.privacy,
    required this.separator,
    required this.onTerms,
    required this.onPrivacy,
  });
  final String elementId, terms, privacy, separator;
  final VoidCallback? onTerms, onPrivacy;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final style = SettingsAccountInstanceText.legal(
      persian: Directionality.of(context) == TextDirection.rtl,
    );
    Widget link(
      String suffix,
      String label,
      String node,
      VoidCallback? callback,
    ) => accountInstanceIdentity(
      context,
      elementId: '$elementId.$suffix',
      componentId: 'account.menu-legal-link',
      sourceNode: node,
      rawName: suffix == 'terms' ? 'Terms of Use' : 'Privacy',
      child: ButtonHitTarget(
        child: PressAction(
          onPressed: callback,
          style: const ButtonStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.zero),
            minimumSize: WidgetStatePropertyAll(Size.zero),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(label, style: style.copyWith(color: roles.onSurfaceBase)),
        ),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: SettingsAccountInstanceMetrics.legalGap,
      children: [
        link('terms', terms, '23168:224167', onTerms),
        ExcludeSemantics(
          child: Text(
            separator,
            style: style.copyWith(color: roles.onSurfaceVariant),
          ),
        ),
        link('privacy', privacy, '23168:224171', onPrivacy),
      ],
    );
  }
}
