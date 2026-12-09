import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

/// Source layout shell only. Its owner supplies localized/server presentations
/// and real actions; no account data, navigation or defaults live in this view.
class AccountMenuView extends StatelessWidget {
  const AccountMenuView({
    super.key,
    required this.close,
    required this.identity,
    required this.statistics,
    required this.manageAccount,
    required this.plus,
    required this.accountLinks,
    required this.appLinks,
    required this.legal,
    this.controller,
  });
  final Widget close,
      identity,
      statistics,
      manageAccount,
      plus,
      accountLinks,
      appLinks,
      legal;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    assert(
      Theme.of(context).brightness == Brightness.dark,
      'D-231: Settings Light awaits design.',
    );
    return accountInstanceIdentity(
      context,
      elementId: 'account.menu.view',
      componentId: 'account.menu-view',
      sourceNode: '23168:224050',
      rawName: 'Account Menu',
      child: PageScaffold(
        elementId: 'account.menu.page',
        layout: PageScaffoldLayout.viewport,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: SizeClass.of(context) == SizeClass.compact
                    ? double.infinity
                    : AdaptiveTokens.contentMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ButtonHitRegion(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal:
                            SettingsAccountInstanceMetrics.topBarPaddingInline,
                        vertical:
                            SettingsAccountInstanceMetrics.topBarPaddingBlock,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        heightFactor: 1,
                        child: close,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      key: const ValueKey('account.menu.scroll'),
                      controller: controller,
                      padding: const EdgeInsetsDirectional.only(
                        start: SettingsAccountInstanceMetrics.bodyPaddingInline,
                        end: SettingsAccountInstanceMetrics.bodyPaddingInline,
                      ),
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            identity,
                            const SizedBox(
                              height: SettingsAccountInstanceMetrics.accountGap,
                            ),
                            statistics,
                            const SizedBox(
                              height: SettingsAccountInstanceMetrics.accountGap,
                            ),
                            manageAccount,
                            const SizedBox(
                              height: SettingsAccountInstanceMetrics.accountGap,
                            ),
                            plus,
                          ],
                        ),
                        const SizedBox(
                          height: SettingsAccountInstanceMetrics.groupGap,
                        ),
                        accountLinks,
                        const SizedBox(
                          height: SettingsAccountInstanceMetrics.groupGap,
                        ),
                        appLinks,
                        ButtonHitRegion(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              top:
                                  SettingsAccountInstanceMetrics.groupGap +
                                  SettingsAccountInstanceMetrics
                                      .legalPaddingTop,
                              bottom: SettingsAccountInstanceMetrics
                                  .bodyPaddingBottom,
                            ),
                            child: legal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
