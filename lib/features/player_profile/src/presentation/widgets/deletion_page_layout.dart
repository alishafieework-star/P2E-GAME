import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'profile_back_bar.dart';

/// Same source page/chrome and keyboard-resized viewport for contact/code steps.
class DeletionPageLayout extends StatelessWidget {
  const DeletionPageLayout({
    super.key,
    required this.elementId,
    required this.barNode,
    required this.backLabel,
    required this.notificationsLabel,
    required this.hasUnread,
    required this.onBack,
    required this.top,
    required this.footer,
    this.actions = ProfileBackBarActions.backAndNotifications,
  });
  final String elementId, barNode, backLabel, notificationsLabel;
  final bool hasUnread;
  final VoidCallback? onBack;
  final Widget top, footer;
  final ProfileBackBarActions actions;
  @override
  Widget build(BuildContext context) => PageScaffold(
    elementId: '$elementId.page',
    layout: PageScaffoldLayout.viewport,
    appBar: ProfileBackBar(
      elementId: '$elementId.app-bar',
      sourceNode: barNode,
      backLabel: backLabel,
      notificationsLabel: notificationsLabel,
      hasUnread: hasUnread,
      actions: actions,
      onBack: onBack,
      onNotifications: null,
    ),
    child: SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, bounds) => Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AdaptiveTokens.contentMaxWidth,
            ),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: bounds.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    top,
                    Padding(
                      padding: const EdgeInsetsDirectional.all(
                        SettingsProfileInstanceMetrics.pageHeadingPaddingBlock,
                      ),
                      child: footer,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
