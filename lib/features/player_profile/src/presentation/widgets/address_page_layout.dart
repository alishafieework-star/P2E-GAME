import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

class AddressPageLayout extends StatelessWidget {
  const AddressPageLayout({
    super.key,
    required this.elementId,
    required this.appBar,
    required this.body,
    required this.footer,
    this.steps,
  });
  final String elementId;
  final PreferredSizeWidget appBar;
  final Widget body, footer;
  final Widget? steps;
  @override
  Widget build(BuildContext context) => PageScaffold(
    elementId: elementId,
    layout: PageScaffoldLayout.viewport,
    appBar: appBar,
    child: SafeArea(
      top: false,
      child: Align(
        alignment: AlignmentDirectional.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: SizeClass.of(context) == SizeClass.compact
                ? double.infinity
                : AdaptiveTokens.contentMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?steps,
              Expanded(child: SingleChildScrollView(child: body)),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: SettingsProfileInstanceMetrics.sectionPadding,
                  vertical: SettingsProfileInstanceMetrics.bioGap,
                ),
                child: ButtonHitRegion(child: footer),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
